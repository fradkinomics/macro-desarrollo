# Resultados

- `originales/`: corridas definitivas hechas en MATLAB R2021a, que son las que cita el paper. Incluye los `.mat`, las salidas de texto, la calibración externa (`calibracion/`) y los registros de ejecución (`logs/`). Los archivos `*_estacionario` y `*_v2` provienen de los scripts de la especificación anterior (`codigo/simulaciones/previas/`). De ellos salen el φ definitivo y las filas recalibradas de σ y BKS.
- `verificacion/`: corridas hechas al verificar este paquete desde una carpeta limpia. Guarda las salidas de texto, la comparación con los originales (`verificacion.txt`) y los tiempos (`registro_corrida.txt`).
- `reproduccion/`: carpeta donde escribe `run_all`. No se versiona.
