# Volver a empezar: crisis recurrentes, crédito escaso y mala asignación del capital en la Argentina

Paquete de replicación. Martín A. Fradkin, trabajo final de Macroeconomía del Desarrollo (prof. Danilo Trupkin), Maestría en Economía, Universidad de San Andrés, 2026.

- **Paper:** [PDF](paper/trabajo_final.pdf) y [fuente LaTeX](paper/trabajo_final.tex)
- **Apéndice técnico:** [PDF](apendice_tecnico/apendice_tecnico.pdf) y [fuente LaTeX](apendice_tecnico/apendice_tecnico.tex)

## Pregunta y resultados

El trabajo estudia cuánta productividad total de los factores (TFP) le cuestan a la Argentina las crisis recurrentes cuando el crédito a las empresas es escaso. En el modelo de Moll (2014), los empresarios productivos compensan la falta de crédito ahorrando. Se agrega un proceso de crisis, construido con nueve episodios argentinos de 1975 a 2022, en el que cada golpe redistribuye riqueza entre empresarios sin relación con su productividad y obliga a los más productivos a volver a acumular.

En la especificación definitiva (v3, φ = 0,419499), las crisis reducen la TFP de largo plazo 2,99% y el producto 5,42% respecto de la misma economía sin crisis. Con φ recalibrado, la pérdida de TFP va de 2,27% a 3,63% para una persistencia de la productividad entre 0,75 y 0,97, y llega a 8,65% con el proceso de Buera, Kaboski y Shin (BKS). Son resultados de un modelo calibrado. Que las crisis argentinas hayan alejado la riqueza de los empresarios productivos es un supuesto, y φ se eligió para reproducir la caída de 2001–03, de modo que ese ajuste no lo prueba.

## Cómo reproducir

1. Descargar el repositorio (**Code → Download ZIP**, o `git clone`) y descomprimirlo en cualquier carpeta.
2. Abrir MATLAB en esa carpeta y ejecutar una de las dos modalidades:

```matlab
run_all('rapida')      % parte de los parámetros y las robusteces ya calibrados
run_all('completa')    % rehace todo desde los datos, sin archivos intermedios
```

| | Rápida | Completa |
|---|---|---|
| Toma de `resultados/originales/` | φ, la quema y las robusteces recalibradas (`resultados_robustez_sigma_v2.mat`, `resultados_bks_estacionario.mat`) y las seis partes de la grilla de ρ | Nada; los originales solo se usan para comparar al final |
| Vuelve a calcular | Estado estacionario, resultado principal, trayectoria, columnas con φ fijo de σ y BKS, consolidación de ρ, tablas y figuras | Además, la calibración externa, los episodios de crisis, φ y las robusteces |
| Duración en una notebook | 40 segundos | Unos 35 minutos (estimada; ver nota) |

Nota: las dos modalidades se verificaron desde una carpeta limpia y coinciden con las corridas definitivas. El registro de la completa, en `resultados/verificacion/completa/registro_corrida.txt`, marca más de 13 horas porque la computadora entró en suspensión durante una de las simulaciones. Los 35 minutos descuentan esa pausa.

Los resultados quedan en `resultados/reproduccion/<modalidad>/`, que se vacía al empezar. El último paso escribe `verificacion.txt`, que compara cada resultado con la corrida definitiva y con las cifras del paper. No hace falta correr ningún script a mano.

**Requisitos.** MATLAB; se usó y se verificó con R2021a, sin toolboxes. La Figura 1 en el formato del paper se dibuja con Python 3 (`numpy`, `pandas`, `openpyxl`, `matplotlib`) y es opcional, porque `trayectoria_v3.m` grafica las mismas series. El paper y el Apéndice se compilan con `pdflatex` (tres pasadas). El modelo también corre en Octave, pero su generador de números aleatorios es otro y los resultados con crisis difieren en los decimales.

## Correspondencia con el paper

Los scripts están en `codigo/`. La columna de salidas indica el archivo que genera `run_all`; la corrida definitiva de cada uno está en `resultados/originales/`.

| Elemento del paper | Script | Salida |
|---|---|---|
| **Tabla 1.** Parámetros | α, δ, K/Y, λ: `calibracion/calib_perimetro.m`, `calib_delta.m`, `calib_lambda.m`. Valores cargados: `modelo/cfg_principal.m`. Control contra los datos: `calibracion/comparar_calibracion.m`. φ: `simulaciones/previas/robustez_sigma_v2.m` (tercer caso) | `tablas_paper.txt`, `salida_comparar_calibracion.txt`, `salida_robustez_sigma_v2.txt` |
| **Tabla 2.** Episodios | Fechas: `calibracion/crisis_extendidas.m`, `crisis_ventana4.m`. Pérdidas y tamaños: los mismos y `comparar_calibracion.m`. Intensidades f: `simulaciones/tablas_paper.m` | `salida_comparar_calibracion.txt`, `tablas_paper.txt` |
| **Tabla 3.** Principal | `simulaciones/main_v3.m` | `tablas_paper.txt`, `salida_main_v3.txt` |
| **Tabla 3.** Persistencia ρ | `simulaciones/sens_rho_grilla.m` (corre `sens_rho_v3.m` en seis partes) y `juntar_rho_v3.m` | `tablas_paper.txt`, `salida_sens_rho_v3.txt` |
| **Apéndice.** Robustez a la dispersión σ | φ recalibrado: `simulaciones/previas/robustez_sigma_v2.m`. φ fijo: `simulaciones/robustez_sigma_v3.m` | `tablas_paper.txt`, `salida_robustez_sigma_v3.txt` |
| **Tabla 3.** Proceso de BKS | φ recalibrado: `simulaciones/previas/bks_estacionario.m`. φ fijo: `simulaciones/bks_v3.m` | `tablas_paper.txt`, `salida_bks_v3.txt` |
| **Figura 1.** Trayectoria histórica | `simulaciones/trayectoria_v3.m`; formato del paper: `figuras/figura_trayectoria_paper.py` | `salida_trayectoria_v3.txt`, `trayectoria_v3.png` |

| Cifras en el texto | Script | Salida |
|---|---|---|
| Sección 3.3: convergencia desde cinco condiciones iniciales, test de acoplamiento, quema de 150 años | `simulaciones/main_v3.m` | `salida_main_v3.txt` |
| Sección 4.1: 2,99% y 5,42%, error estándar, percentiles 5 y 95, semilla independiente (2,98%) | `simulaciones/main_v3.m` | `salida_main_v3.txt` |
| Sección 4.1: TFP de 55,5%, 53,8% y 37,1% de la eficiente | `simulaciones/calculos_complementarios.m`, inciso (a) | `salida_calculos_complementarios.txt` |
| Sección 4.2: episodio de 2001–03 desde el estado estacionario | `simulaciones/main_v3.m`, bloque (5) | `salida_main_v3.txt` |
| Sección 4.3: caída de 6,7% entre 1997 y 2002, correlaciones 0,570 y 0,370 | `simulaciones/trayectoria_v3.m` | `salida_trayectoria_v3.txt` |
| Apéndice: tasa real; cociente entre la productividad marginal y la media (0,07 y 0,32) | `main_v3.m`; `calculos_complementarios.m`, inciso (c) | `salida_main_v3.txt`, `salida_calculos_complementarios.txt` |
| Sección 5: deuda de 12,6% del capital; entre 12% y 13% de los productores deja de producir cada año | `calculos_complementarios.m`, incisos (d) y (b) | `salida_calculos_complementarios.txt` |

## Orden de ejecución

`run_all.m` sigue este orden. Los pasos 1, 2, 3 y 5 solo corren en la modalidad completa.

1. **Calibración externa:** `calib_alpha`, `calib_delta`, `calib_lambda`, `calib_perimetro`, `tamanio_crisis`, `crisis_extendidas`, `crisis_ventana4`, `comparar_calibracion`.
2. **`previas/main_estacionario`:** especificación anterior (σ = 0,40). Da el valor inicial de φ para la calibración siguiente.
3. **`previas/robustez_sigma_v2` y `previas/bks_estacionario`:** calibran φ para σ = 0,40, 0,56 y 0,877 (el principal) y para BKS.
4. **`main_v3`, `trayectoria_v3`, `robustez_sigma_v3`, `bks_v3`.**
5. **`sens_rho_grilla`:** las seis partes de la grilla de ρ.
6. **`juntar_rho_v3`, `esquinas_v3`, `calculos_complementarios`, `tablas_paper`** y la verificación.

## Estructura

```
├── run_all.m                  reproduce todo en orden
├── paper/                     trabajo final (PDF, LaTeX y gráficos)
├── apendice_tecnico/          registro extendido (PDF, LaTeX y gráficos)
├── codigo/
│   ├── calibracion/           de los datos a los parámetros y a los episodios
│   │   └── persistencia_wbes/ intento de estimar ρ, documentado en el Apéndice
│   ├── modelo/                funciones auxiliares y parámetros (cfg_principal.m)
│   ├── simulaciones/          scripts principales de la v3
│   │   └── previas/           scripts de la especificación anterior que la v3 necesita
│   └── verificacion/          comparación con los resultados definitivos
├── datos/                     originales y procesados; ver datos/README.md
├── resultados/
│   ├── originales/            corridas definitivas en MATLAB y sus registros
│   ├── verificacion/          corridas hechas al verificar este paquete
│   └── reproduccion/          lo que genera run_all (no se versiona)
└── figuras/                   figuras definitivas y script de la Figura 1
```

## Datos

Los datos provienen del Banco de Pagos Internacionales, el INDEC, el BCRA, el FMI y la Penn World Table 11.0. [`datos/README.md`](datos/README.md) detalla, para cada archivo, la fuente, las variables, el período, las unidades, las transformaciones y el script que lo usa.

## Limitaciones del paquete

- **Datos no incluidos.** Los microdatos de la World Bank Enterprise Survey y la planilla de Laeven y Valencia (2020) no se redistribuyen. Los primeros solo intervienen en `estimar_rho.m`, cuyo resultado no se usó en la calibración y que `run_all` no ejecuta. La segunda solo sirve para comparar las pérdidas de producto calculadas aquí con las publicadas. Ninguna tabla ni figura del paper depende de ellos, y `datos/README.md` explica cómo obtenerlos.
- **Valores tomados de otros trabajos.** ρ, σ y la caída de 5,73% de Sandleris y Wright (2014) son cifras publicadas y están escritas en el código con su fuente. También lo están las fechas de crisis bancarias y de deuda de Laeven y Valencia.
- **Stock de capital del INDEC.** `stock_capital_por_activo.csv` se extrajo de los cuadros de un PDF. El script de esa extracción no se conservó, y el archivo se puede cotejar con los cuadros 10 y 11 del documento original.
- **Parámetros redondeados.** El modelo usa los valores redondeados de `cfg_principal.m`. `comparar_calibracion.m` controla que correspondan a los datos.
- **Redondeos de la Tabla 3.** Cuatro cifras del paper difieren en una centésima de `tablas_paper.txt`, porque se redondearon dos veces. Los valores sin redondear son 8,6547 (TFP con BKS y φ recalibrado; el paper dice 8,66), 2,7048 (producto con ρ = 0,75 y φ fijo; 2,71), 8,0946 (producto con ρ = 0,97 y φ fijo; 8,10) y 6,5649 (producto con ρ = 0,97 y φ recalibrado; 6,57). El Apéndice también dice 8,66.
- **Conteo de inicios en el Apéndice.** La observación sobre 2023 da 9/35 = 0,257 como conteo estricto. El correcto es 9/37 = 0,243, porque solo uno de los doce años de continuación, 2023, queda fuera de la ventana. El modelo usa q = 9/36 = 0,25.
- **Igualdad numérica.** Con otra versión de MATLAB los resultados pueden diferir en los últimos decimales.

El repositorio no otorga una licencia de reutilización del código ni de los textos. Los datos conservan las condiciones de cada fuente.
