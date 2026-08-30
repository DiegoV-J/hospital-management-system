from sqlalchemy import create_engine, Column, Integer, String, DateTime, ForeignKey, Text
from sqlalchemy.orm import declarative_base, sessionmaker, relationship
from sqlalchemy.sql import func
from settings import DBGOBIERNO

DATABASE_URL = (
    f"mssql+pyodbc://{DBGOBIERNO['username']}:{DBGOBIERNO['password']}"
    f"@{DBGOBIERNO['host']}:{DBGOBIERNO['port']}/{DBGOBIERNO['db']}"
    f"?driver=ODBC+Driver+17+for+SQL+Server"
)

engine = create_engine(DATABASE_URL, echo=False)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

class Responsable(Base):
    __tablename__ = "responsables"
    __table_args__ = {"schema": "gob"}

    id_responsable = Column(Integer, primary_key=True, index=True)
    nombre_usuario = Column(String(150), nullable=False)
    tipo_responsable = Column(String(50))

class Dominio(Base):
    __tablename__ = "dominios"
    __table_args__ = {"schema": "gob"}

    id_dominio = Column(Integer, primary_key=True, index=True)
    nombre = Column(String(150), nullable=False)
    domain_code = Column(String(100), unique=True)
    estado_sync = Column(String(20), default="SINCRONIZADO")
    descripcion = Column(String(2000))
    tipo_dominio = Column(String(50), default="SourceAligned")
    id_owner = Column(Integer, ForeignKey("gob.responsables.id_responsable"))
    id_expert = Column(Integer, ForeignKey("gob.responsables.id_responsable"))
    ometa_domain_id = Column(String(36))
    fechaultimosync = Column(DateTime)
    
    owner = relationship("Responsable", foreign_keys=[id_owner])
    expert = relationship("Responsable", foreign_keys=[id_expert])

class TablaGobernada(Base):
    __tablename__ = "tablas_gobernadas"
    __table_args__ = {"schema": "gob"}

    id_tabla = Column(Integer, primary_key=True, index=True)
    tabla_fqn = Column(String(700), unique=True, nullable=False)
    nombre_tabla = Column(String(150))
    estado_sync = Column(String(20), default="PENDIENTE")
    ometa_table_id = Column(String(36))

    id_dominio = Column(Integer, ForeignKey("gob.dominios.id_dominio"), nullable=True)
    id_responsable = Column(Integer, ForeignKey("gob.responsables.id_responsable"), nullable=True)

    dominio = relationship("Dominio")
    responsable = relationship("Responsable")

class TagCategory(Base):
    __tablename__ = "gob_tag_category"
    __table_args__ = {"schema": "dbo"}
    
    tag_category_id = Column(Integer, primary_key=True, index=True)
    category_code = Column(String(100), unique=True, nullable=False)
    category_name = Column(String(150), nullable=False)

class Tag(Base):
    __tablename__ = "gob_tag"
    __table_args__ = {"schema": "dbo"}
    
    tag_id = Column(Integer, primary_key=True, index=True)
    tag_category_id = Column(Integer, ForeignKey("dbo.gob_tag_category.tag_category_id"))
    tag_code = Column(String(100), nullable=False)
    tag_name = Column(String(150), nullable=False)
    
    categoria = relationship("TagCategory")

class GlossaryTermDict(Base):
    __tablename__ = "gob_glossary_term"
    __table_args__ = {"schema": "dbo"}

    term_id = Column(Integer, primary_key=True, index=True)
    term_fqn = Column(String(600), unique=True, nullable=False)
    glossary_name = Column(String(150), nullable=False)
    term_name = Column(String(150), nullable=False)
    display_name = Column(String(200))
    definition_text = Column(String(2000))

class GlossaryTermTag(Base):
    __tablename__ = "gob_glossary_term_tag"
    __table_args__ = {"schema": "dbo"}

    term_tag_id = Column(Integer, primary_key=True, index=True)
    term_id = Column(Integer, ForeignKey("dbo.gob_glossary_term.term_id"), nullable=False)
    tag_id = Column(Integer, ForeignKey("dbo.gob_tag.tag_id"), nullable=False)
    
    tag = relationship("Tag")

class TerminoGobernado(Base):
    __tablename__ = "terminos_gobernados"
    __table_args__ = {"schema": "gob"}

    id_termino = Column(Integer, primary_key=True, index=True)
    termino_fqn = Column(String(700), unique=True, nullable=False)
    estado_sync = Column(String(20), default="PENDIENTE")
    ometa_term_id = Column(String(36))
    
    id_dominio = Column(Integer, ForeignKey("gob.dominios.id_dominio"))
    id_owner = Column(Integer, ForeignKey("gob.responsables.id_responsable"))
    id_reviewer = Column(Integer, ForeignKey("gob.responsables.id_responsable"))
    
    fechamod = Column(DateTime, server_default=func.now())
    fechaultimosync = Column(DateTime)
    
    dominio = relationship("Dominio")
    owner = relationship("Responsable", foreign_keys=[id_owner])
    reviewer = relationship("Responsable", foreign_keys=[id_reviewer])

class LogSincronizacion(Base):
    __tablename__ = "log_sincronizacion"
    __table_args__ = {"schema": "gob"}

    id_log = Column(Integer, primary_key=True, index=True)
    objeto_fqn = Column(String(700))
    tipo_evento = Column(String(50))
    estado_accion = Column(String(20))
    mensaje = Column(String(2000))
    fecha_creacion = Column(DateTime(timezone=True), server_default=func.now())

def get_db_session():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

def registrar_log(db_session, fqn: str, tipo: str, estado: str, mensaje: str):
    nuevo_log = LogSincronizacion(
        objeto_fqn=fqn,
        tipo_evento=tipo,
        estado_accion=estado,
        mensaje=mensaje[:2000],
    )
    db_session.add(nuevo_log)
    db_session.commit()