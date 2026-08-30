import time
import os
import sys
from extract_data_service import sincronizar_desde_omd
from load_data_service import sincronizar_hacia_omd

# Lee el intervalo desde las variables de configuración
INTERVALO_CICLO = int(os.environ.get('PULLINTERVALOSEGUNDOS', '300'))

def run_engine():
    print("Iniciando Motor de Sincronización Bidireccional OMD-SQL...")
    
    while True:
        inicio = time.time()
        print("\n" + "="*50)
        print("=== NUEVO CICLO DE SINCRONIZACIÓN ===")
        print("="*50)
        
        try:
            # Ejecuta las fases secuenciales de sincronización
            sincronizar_desde_omd()
            sincronizar_hacia_omd()
            
        except KeyboardInterrupt:
            print("\nProceso detenido manualmente por el usuario.")
            sys.exit(0)
        except Exception as e:
            print(f"Error inesperado en el ciclo principal: {e}")
        
        tiempo_transcurrido = time.time() - inicio
        tiempo_espera = max(0, INTERVALO_CICLO - tiempo_transcurrido)
        
        print(f"Ciclo completado en {tiempo_transcurrido:.2f}s.")
        print(f"Esperando {tiempo_espera:.0f}s para el siguiente ciclo...")
        time.sleep(tiempo_espera)

if __name__ == '__main__':
    run_engine()