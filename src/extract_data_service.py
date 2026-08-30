from sqlalchemy.orm import Session
from database import SessionLocal, TablaGobernada, Dominio, TerminoGobernado, registrar_log
from ometa_client import OMetaSyncClient
from settings import FILTRO_OMD

def obtener_texto_limpio(campo):
    if campo is None:
        return ""
    if hasattr(campo, "root"):
        return str(campo.root)
    if hasattr(campo, "__root__"):
        return str(campo.__root__)
    return str(campo)

def pull_dominios(db: Session, om_client: OMetaSyncClient):
    print("Iniciando PULL de Dominios desde OpenMetadata...")
    dominios_omd = om_client.iterar_todos_los_dominios()
    nuevos = 0
    for dom in dominios_omd:
        name = dom.get("name")
        dom_id = dom.get("id")
        
        existe = db.query(Dominio).filter(Dominio.domain_code == name).first()
        if not existe:
            nuevo = Dominio(
                nombre=dom.get("displayName") or name,
                domain_code=name,
                ometa_domain_id=dom_id,
                estado_sync="PENDIENTE",
                descripcion=dom.get("description")
            )
            db.add(nuevo)
            db.commit()
            registrar_log(db, name, "PULL_DOMINIO", "OK", f"Dominio descubierto: {name}")
            nuevos += 1
    print(f"PULL Dominios finalizado. Nuevos: {nuevos}.")

def pull_terminos(db: Session, om_client: OMetaSyncClient):
    print("Iniciando PULL de Términos de Glosario desde OpenMetadata...")
    terminos_omd = om_client.iterar_todos_los_terminos()
    nuevos = 0
    for term in terminos_omd:
        fqn = term.get("fullyQualifiedName")
        term_id = term.get("id")
        
        if FILTRO_OMD and str(FILTRO_OMD).lower() not in fqn.lower():
            continue
            
        existe = db.query(TerminoGobernado).filter(TerminoGobernado.termino_fqn == fqn).first()
        if not existe:
            nuevo = TerminoGobernado(
                termino_fqn=fqn,
                ometa_term_id=term_id,
                estado_sync="PENDIENTE"
            )
            db.add(nuevo)
            db.commit()
            registrar_log(db, fqn, "PULL_TERMINO", "OK", f"Término descubierto: {fqn}")
            nuevos += 1
    print(f"PULL Términos finalizado. Nuevos: {nuevos}.")

def pull_tablas(db: Session, om_client: OMetaSyncClient):
    print("Iniciando PULL de Tablas desde OpenMetadata...")
    todas_las_tablas = om_client.iterar_todas_las_tablas()
    tablas_procesadas = 0
    tablas_nuevas = 0
    tablas_ignoradas = 0

    for tabla in todas_las_tablas:
        fqn = obtener_texto_limpio(tabla.fullyQualifiedName)
        nombre_tabla = obtener_texto_limpio(tabla.name)
        id_tabla = obtener_texto_limpio(tabla.id)

        if FILTRO_OMD and str(FILTRO_OMD).lower() not in fqn.lower():
            tablas_ignoradas += 1
            continue

        tablas_procesadas += 1

        existe = db.query(TablaGobernada).filter(
            TablaGobernada.tabla_fqn == fqn
        ).first()

        if not existe:
            nueva_tabla = TablaGobernada(
                tabla_fqn=fqn,
                nombre_tabla=nombre_tabla[:150],
                ometa_table_id=id_tabla,
                estado_sync="PENDIENTE",
            )
            db.add(nueva_tabla)
            db.commit()

            registrar_log(db, fqn, "PULL_OMD", "OK", f"Tabla descubierta: {nombre_tabla}")
            tablas_nuevas += 1

    print(
        f"PULL Tablas finalizado. Procesadas: {tablas_procesadas} | "
        f"Nuevas: {tablas_nuevas} | Ignoradas por filtro: {tablas_ignoradas}."
    )

def sincronizar_desde_omd():
    print("Iniciando PULL global desde OpenMetadata...")
    db: Session = SessionLocal()
    om_client = OMetaSyncClient()

    try:
        pull_dominios(db, om_client)
        pull_terminos(db, om_client)
        pull_tablas(db, om_client)
    except Exception as e:
        print(f"Error crítico en PULL global: {e}")
        db.rollback()
    finally:
        db.close()