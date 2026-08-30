import os
from dotenv import load_dotenv

# Carga las variables del archivo .env automáticamente
load_dotenv()

OMETAHOST = os.environ.get('OMETAHOST', 'http://localhost:8585/api')
OMETAJWT = os.environ.get('OMETAJWT', '')

# Configuración del motor centralizado para SQL Server
DBGOBIERNO = {
    'host': os.environ.get('GOBHOST', '127.0.0.1'),
    'port': int(os.environ.get('GOBPORT', '1434')),
    'db': os.environ.get('GOBDB', 'gobernanza_datos_omd'),
    'username': os.environ.get('GOBUSER', 'sa'),
    'password': os.environ.get('GOBPASSWORD', ''),
}

PUSHINTERVALOSEGUNDOS = int(os.environ.get('PUSHINTERVALOSEGUNDOS', '60'))
PULLINTERVALOSEGUNDOS = int(os.environ.get('PULLINTERVALOSEGUNDOS', '300'))

# Variable global del filtro de base de datos
FILTRO_OMD = os.environ.get('FILTRO_OMD', '')