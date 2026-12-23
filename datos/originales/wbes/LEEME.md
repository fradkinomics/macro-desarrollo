# World Bank Enterprise Surveys, panel de la Argentina 2006, 2010 y 2017

Los microdatos no se redistribuyen. Para correr `codigo/calibracion/persistencia_wbes/estimar_rho.m`:

1. Registrarse en <https://www.enterprisesurveys.org/en/survey-datasets> y pedir acceso a los datos.
2. Descargar el panel de la Argentina 2006, 2010 y 2017 (formato Stata).
3. Exportarlo a CSV, con los nombres de las variables en la primera fila y los códigos numéricos en lugar de las etiquetas. Las columnas que usa el script son `panelid`, `year`, `a0`, `a4b`, `d1a2`, `d2`, `n2e`, `n7a`, `_2017_a20y` y `wmedian`.
4. Guardarlo en esta carpeta como `Argentina_2006_2010_2017.csv`.

La salida de la corrida original está en `resultados/originales/calibracion/salida_estimar_rho.txt`.
