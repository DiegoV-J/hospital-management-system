import sys
import os
from sqlalchemy import inspect
from database import engine

try:
    inspector = inspect(engine)
    schemas = inspector.get_schema_names()
    print("Schemas:", schemas)
    if 'gob' in schemas:
        tables = inspector.get_table_names(schema='gob')
        print("Tables in 'gob':", tables)
    else:
        print("Schema 'gob' not found.")
except Exception as e:
    print("Error:", e)
