import os
import json
import requests
from typing import Optional, Iterable

from metadata.ingestion.ometa.ometa_api import OpenMetadata
from metadata.generated.schema.entity.services.connections.metadata.openMetadataConnection import (
    OpenMetadataConnection,
    AuthProvider,
)
from metadata.generated.schema.security.client.openMetadataJWTClientConfig import (
    OpenMetadataJWTClientConfig,
)
from metadata.generated.schema.entity.data.table import Table
from metadata.generated.schema.entity.teams.user import User
from metadata.generated.schema.entity.teams.team import Team
from metadata.generated.schema.entity.domains.domain import Domain
from metadata.generated.schema.type.entityReference import EntityReference


def get_clean_string(field) -> str:
    if field is None:
        return ""
    if hasattr(field, "root"):
        return str(field.root)
    if hasattr(field, "__root__"):
        return str(field.__root__)
    return str(field)


def ref_list(value):
    if value is None:
        return []
    if hasattr(value, "root"):
        return value.root or []
    if hasattr(value, "__root__"):
        return value.__root__ or []
    if isinstance(value, list):
        return value
    return []


class OMetaSyncClient:
    def __init__(self):
        host_port = os.environ.get("OMETAHOST", "http://localhost:8585/api")
        jwt_token = os.environ.get("OMETAJWT", "")

        self.host_port = host_port.rstrip("/")
        self.jwt_token = jwt_token

        server_config = OpenMetadataConnection(
            hostPort=host_port,
            authProvider=AuthProvider.openmetadata,
            securityConfig=OpenMetadataJWTClientConfig(jwtToken=jwt_token),
        )
        self.ometa = OpenMetadata(server_config)

    def _headers(self):
        return {
            "Authorization": f"Bearer {self.jwt_token}",
            "Content-Type": "application/json",
        }

    def iterar_todas_las_tablas(self) -> Iterable[Table]:
        return self.ometa.list_all_entities(entity=Table, fields=["owners"])

    def obtener_tabla_por_fqn(self, fqn: str) -> Optional[Table]:
        try:
            return self.ometa.get_by_name(entity=Table, fqn=fqn, fields=["owners", "domains"])
        except Exception:
            return self.ometa.get_by_name(entity=Table, fqn=fqn, fields=["owners"])

    def obtener_referencia_usuario_o_equipo(
        self, name: str, is_team: bool = False
    ) -> Optional[EntityReference]:
        entity_class = Team if is_team else User
        entity_obj = self.ometa.get_by_name(entity=entity_class, fqn=name)

        if entity_obj:
            return EntityReference(
                id=entity_obj.id,
                type="team" if is_team else "user",
                name=get_clean_string(entity_obj.name),
            )
        return None

    def obtener_referencia_dominio(self, domain_name: str) -> Optional[EntityReference]:
        domain_obj = self.ometa.get_by_name(entity=Domain, fqn=domain_name)
        if domain_obj:
            return EntityReference(
                id=domain_obj.id,
                type="domain",
                name=get_clean_string(domain_obj.name),
            )
        return None

    def _owners_equals(self, tabla: Table, nuevo_owner: Optional[EntityReference]) -> bool:
        if nuevo_owner is None:
            return True

        owners_actuales = ref_list(getattr(tabla, "owners", None))
        if not owners_actuales:
            return False

        owner_actual = owners_actuales[0]
        return (
            get_clean_string(owner_actual.id) == get_clean_string(nuevo_owner.id)
            and get_clean_string(owner_actual.type).lower()
            == get_clean_string(nuevo_owner.type).lower()
        )

    def _domains_equals(self, tabla: Table, nuevo_dominio: Optional[EntityReference]) -> bool:
        if nuevo_dominio is None:
            return True

        domains_actuales = ref_list(getattr(tabla, "domains", None))
        if not domains_actuales:
            return False

        domain_actual = domains_actuales[0]
        return get_clean_string(domain_actual.id) == get_clean_string(nuevo_dominio.id)

    def actualizar_tabla(
        self,
        tabla_original: Table,
        nuevo_owner: Optional[EntityReference],
        nuevo_dominio: Optional[EntityReference],
        tags_fqns: list = None
    ) -> bool:
        """
        Solución definitiva para tu caso:
        - NO create_or_update(Table)
        - NO PATCH RFC-6902
        - SÍ PATCH parcial con JSON objeto a /v1/tables/{id}
        """
        payload = {}

        if nuevo_owner is not None and not self._owners_equals(tabla_original, nuevo_owner):
            payload["owners"] = [
                {
                    "id": get_clean_string(nuevo_owner.id),
                    "type": get_clean_string(nuevo_owner.type).lower(),
                }
            ]

        if nuevo_dominio is not None and not self._domains_equals(tabla_original, nuevo_dominio):
            payload["domains"] = [
                {
                    "id": get_clean_string(nuevo_dominio.id),
                    "type": "domain",
                }
            ]

        if tags_fqns is not None:
            payload["tags"] = [{"tagFQN": tag, "labelType": "Manual", "state": "Confirmed"} for tag in tags_fqns]

        if not payload:
            return False

        table_id = get_clean_string(tabla_original.id)
        url = f"{self.host_port}/v1/tables/{table_id}"

        response = requests.patch(
            url,
            headers=self._headers(),
            data=json.dumps(payload),
            timeout=30,
        )

        if not response.ok:
            raise RuntimeError(
                f"PATCH fallido → HTTP {response.status_code} | tabla: {table_id} | "
                f"detalle: {response.text[:800]}"
            )

        return True

    def obtener_termino_glosario(self, fqn: str) -> Optional[dict]:
        url = f"{self.host_port}/v1/glossaryTerms/name/{fqn}"
        res = requests.get(url, headers=self._headers())
        if res.ok:
            return res.json()
        return None

    def actualizar_o_crear_termino(self, glossary_name: str, term_name: str, display_name: str, description: str, owner_ref: Optional[EntityReference], reviewer_ref: Optional[EntityReference], tags: list) -> str:
        fqn = f"{glossary_name}.{term_name}"
        term = self.obtener_termino_glosario(fqn)
        
        url_glossary = f"{self.host_port}/v1/glossaries/name/{glossary_name}"
        res_gloss = requests.get(url_glossary, headers=self._headers())
        if not res_gloss.ok:
            requests.post(f"{self.host_port}/v1/glossaries", headers=self._headers(), json={
                "name": glossary_name,
                "displayName": glossary_name,
                "description": "Glosario sincronizado desde SQL"
            })
            
        payload = {
            "name": term_name,
            "displayName": display_name,
            "description": description,
            "glossary": glossary_name,
        }
        
        if owner_ref:
            payload["owners"] = [{"id": get_clean_string(owner_ref.id), "type": get_clean_string(owner_ref.type).lower()}]
        if reviewer_ref:
            payload["reviewers"] = [{"id": get_clean_string(reviewer_ref.id), "type": get_clean_string(reviewer_ref.type).lower()}]
        
        if tags:
            payload["tags"] = [{"tagFQN": tag, "labelType": "Manual", "state": "Confirmed"} for tag in tags]

        if term:
            term_id = term["id"]
            url_patch = f"{self.host_port}/v1/glossaryTerms/{term_id}"
            res = requests.patch(url_patch, headers=self._headers(), json=payload)
            if not res.ok:
                raise RuntimeError(f"Error actualizando Termino {fqn}: {res.text}")
            return term_id
        else:
            url_post = f"{self.host_port}/v1/glossaryTerms"
            res = requests.post(url_post, headers=self._headers(), json=payload)
            if not res.ok:
                raise RuntimeError(f"Error creando Termino {fqn}: {res.text}")
            return res.json().get("id")

    def actualizar_o_crear_dominio(self, name: str, description: str, domain_type: str, owner_ref: Optional[EntityReference], expert_ref: Optional[EntityReference]) -> str:
        url_get = f"{self.host_port}/v1/domains/name/{name}"
        res = requests.get(url_get, headers=self._headers())
        
        payload = {
            "name": name,
            "description": description,
            "domainType": domain_type,
        }
        if owner_ref:
            payload["owners"] = [{"id": get_clean_string(owner_ref.id), "type": get_clean_string(owner_ref.type).lower()}]
        if expert_ref:
            payload["experts"] = [get_clean_string(expert_ref.name)]
            
        if res.ok:
            domain_id = res.json()["id"]
            url_patch = f"{self.host_port}/v1/domains/{domain_id}"
            res_patch = requests.patch(url_patch, headers=self._headers(), json=payload)
            if not res_patch.ok:
                raise RuntimeError(f"Error actualizando Dominio {name}: {res_patch.text}")
            return domain_id
        else:
            url_post = f"{self.host_port}/v1/domains"
            res_post = requests.post(url_post, headers=self._headers(), json=payload)
            if not res_post.ok:
                raise RuntimeError(f"Error creando Dominio {name}: {res_post.text}")
            return res_post.json().get("id")

    def iterar_todos_los_dominios(self) -> Iterable[dict]:
        url = f"{self.host_port}/v1/domains?limit=100"
        res = requests.get(url, headers=self._headers())
        if res.ok:
            return res.json().get("data", [])
        return []

    def iterar_todos_los_terminos(self) -> Iterable[dict]:
        url = f"{self.host_port}/v1/glossaryTerms?limit=1000"
        res = requests.get(url, headers=self._headers())
        if res.ok:
            return res.json().get("data", [])
        return []