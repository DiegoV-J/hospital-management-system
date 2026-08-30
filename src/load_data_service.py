from sqlalchemy.orm import Session
from sqlalchemy.exc import SQLAlchemyError
from database import SessionLocal, TablaGobernada, Dominio, TerminoGobernado, GlossaryTermDict, Tag, TagCategory, GlossaryTermTag, registrar_log
from ometa_client import OMetaSyncClient

def obtener_texto_limpio(campo):
    if campo is None:
        return ""
    if hasattr(campo, "root"):
        return str(campo.root)
    if hasattr(campo, "__root__"):
        return str(campo.__root__)
    return str(campo)

def sincronizar_dominios(db: Session, om_client: OMetaSyncClient):
    print("Sincronizando Dominios...")
    pendientes = db.query(Dominio).filter(Dominio.estado_sync.in_(["PENDIENTE", "ERROR"])).all()
    for dom in pendientes:
        try:
            ref_owner = None
            if dom.owner:
                ref_owner = om_client.obtener_referencia_usuario_o_equipo(
                    dom.owner.nombre_usuario,
                    is_team=(obtener_texto_limpio(dom.owner.tipo_responsable).upper() == "TEAM")
                )
            
            ref_expert = None
            if dom.expert:
                ref_expert = om_client.obtener_referencia_usuario_o_equipo(
                    dom.expert.nombre_usuario,
                    is_team=(obtener_texto_limpio(dom.expert.tipo_responsable).upper() == "TEAM")
                )
            
            domain_id = om_client.actualizar_o_crear_dominio(
                name=dom.nombre,
                description=obtener_texto_limpio(dom.descripcion),
                domain_type=obtener_texto_limpio(dom.tipo_dominio) or "SourceAligned",
                owner_ref=ref_owner,
                expert_ref=ref_expert
            )
            
            dom.ometa_domain_id = domain_id
            dom.estado_sync = "SINCRONIZADO"
            registrar_log(db, dom.domain_code, "PUSH_DOMINIO", "OK", "Dominio sincronizado en OMD")
            db.commit()
            print(f"✓ Dominio {dom.nombre}")
        except Exception as e:
            db.rollback()
            dom.estado_sync = "ERROR"
            db.commit()
            registrar_log(db, dom.domain_code, "PUSH_DOMINIO", "ERROR", str(e))
            print(f"✗ Error Dominio {dom.nombre}: {e}")

def sincronizar_tablas(db: Session, om_client: OMetaSyncClient):
    print("Sincronizando Tablas...")
    pendientes = db.query(TablaGobernada).filter(TablaGobernada.estado_sync.in_(["PENDIENTE", "ERROR"])).all()
    for fila in pendientes:
        try:
            tabla_omd = om_client.obtener_tabla_por_fqn(fila.tabla_fqn)
            if not tabla_omd:
                raise ValueError("La tabla no existe en OpenMetadata.")

            ref_owner = None
            if fila.responsable:
                es_equipo = obtener_texto_limpio(fila.responsable.tipo_responsable).upper() == "TEAM"
                ref_owner = om_client.obtener_referencia_usuario_o_equipo(
                    fila.responsable.nombre_usuario, is_team=es_equipo,
                )

            ref_dominio = None
            if fila.dominio:
                ref_dominio = om_client.obtener_referencia_dominio(fila.dominio.nombre)

            tags_fqns = None
            
            hubo_cambios = om_client.actualizar_tabla(
                tabla_omd,
                nuevo_owner=ref_owner,
                nuevo_dominio=ref_dominio,
                tags_fqns=tags_fqns
            )

            fila.estado_sync = "SINCRONIZADO"
            if not fila.ometa_table_id:
                fila.ometa_table_id = obtener_texto_limpio(tabla_omd.id)

            mensaje_log = "Actualizada en OpenMetadata." if hubo_cambios else "Ya alineada."
            registrar_log(db, fila.tabla_fqn, "PUSH_TABLA", "OK", mensaje_log)
            db.commit()
            print(f"✓ Tabla {fila.tabla_fqn}")

        except Exception as e:
            db.rollback()
            fila.estado_sync = "ERROR"
            db.commit()
            registrar_log(db, fila.tabla_fqn, "PUSH_TABLA", "ERROR", str(e))
            print(f"✗ Error Tabla {fila.tabla_fqn}: {e}")

def sincronizar_terminos(db: Session, om_client: OMetaSyncClient):
    print("Sincronizando Términos de Glosario...")
    pendientes = db.query(TerminoGobernado).filter(TerminoGobernado.estado_sync.in_(["PENDIENTE", "ERROR"])).all()
    
    for term_gob in pendientes:
        try:
            dicc_def = db.query(GlossaryTermDict).filter(GlossaryTermDict.term_fqn == term_gob.termino_fqn).first()
            if not dicc_def:
                raise ValueError(f"Falta definición en diccionario maestro para {term_gob.termino_fqn}")
            
            ref_owner = None
            if term_gob.owner:
                ref_owner = om_client.obtener_referencia_usuario_o_equipo(
                    term_gob.owner.nombre_usuario,
                    is_team=(obtener_texto_limpio(term_gob.owner.tipo_responsable).upper() == "TEAM")
                )
            
            ref_reviewer = None
            if term_gob.reviewer:
                ref_reviewer = om_client.obtener_referencia_usuario_o_equipo(
                    term_gob.reviewer.nombre_usuario,
                    is_team=(obtener_texto_limpio(term_gob.reviewer.tipo_responsable).upper() == "TEAM")
                )
            
            tags_db = db.query(GlossaryTermTag).filter(GlossaryTermTag.term_id == dicc_def.term_id).all()
            tags_list = []
            for t_db in tags_db:
                # OMD uses CategoryName.TagName format usually
                tags_list.append(f"{t_db.tag.categoria.category_name}.{t_db.tag.tag_name}")

            term_id = om_client.actualizar_o_crear_termino(
                glossary_name=dicc_def.glossary_name,
                term_name=dicc_def.term_name,
                display_name=dicc_def.display_name or dicc_def.term_name,
                description=dicc_def.definition_text or "",
                owner_ref=ref_owner,
                reviewer_ref=ref_reviewer,
                tags=tags_list
            )
            
            term_gob.ometa_term_id = term_id
            term_gob.estado_sync = "SINCRONIZADO"
            registrar_log(db, term_gob.termino_fqn, "PUSH_TERMINO", "OK", "Término sincronizado en OMD")
            db.commit()
            print(f"✓ Término {term_gob.termino_fqn}")

        except Exception as e:
            db.rollback()
            term_gob.estado_sync = "ERROR"
            db.commit()
            registrar_log(db, term_gob.termino_fqn, "PUSH_TERMINO", "ERROR", str(e))
            print(f"✗ Error Término {term_gob.termino_fqn}: {e}")

def sincronizar_hacia_omd():
    print("Iniciando PUSH hacia OpenMetadata...")
    db: Session = SessionLocal()
    om_client = OMetaSyncClient()

    try:
        sincronizar_dominios(db, om_client)
        sincronizar_terminos(db, om_client)
        sincronizar_tablas(db, om_client)
    except SQLAlchemyError as se:
        print(f"Error de base de datos durante PUSH: {se}")
    finally:
        db.close()
        print("Ciclo PUSH finalizado.")