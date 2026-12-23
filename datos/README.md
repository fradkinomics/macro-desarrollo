# Datos

Los archivos de `originales/` están tal como se descargaron de cada fuente entre el 11 y el 14 de diciembre de 2026. Los de `procesados/` se construyeron a partir de ellos.

## Incluidos

### Penn World Table 11.0: `originales/pwt/pwt110.xlsx`
- **Institución:** Groningen Growth and Development Centre, Universidad de Groningen. Licencia CC BY 4.0. Citar Feenstra, Inklaar y Timmer (2015), "The Next Generation of the Penn World Table", *American Economic Review* 105(10).
- **Enlace:** <https://www.rug.nl/ggdc/productivity/pwt/> ([archivo](https://dataverse.nl/api/access/datafile/554105))
- **Variables (Argentina):** `delta`, tasa media de depreciación; `rgdpna`, PIB real a precios nacionales constantes (millones de USD de 2021); `rtfpna`, TFP a precios nacionales constantes (2021 = 1).
- **Período:** 1950–2023. Se usa 2004–2023 para δ, desde 1950 para las tendencias del PIB y 1970–2023 para la TFP.
- **Transformaciones:** promedio de `delta`; brecha logarítmica del PIB respecto de la tendencia de los veinte años previos; desvío de 100·log de la TFP respecto de su tendencia de Hodrick-Prescott, con parámetro 100.
- **Scripts:** `calib_delta.m`, `crisis_extendidas.m`, `crisis_ventana4.m`, `trayectoria_v3.m`, `figura_trayectoria_paper.py`.

### Crédito, BIS: `originales/bis/`
- **Institución:** Banco de Pagos Internacionales, estadísticas de crédito al sector no financiero (WS_TC). FRED publica las mismas series.
- **Enlace:** <https://data.bis.org/topics/TOTAL_CREDIT>
- **Variables:** `Q.AR.N.A.M.770.A`, crédito total a empresas no financieras, trimestral desde 1994; `Q.AR.P.B.M.770.A`, crédito bancario al sector privado no financiero, trimestral desde 1984. Ambas en porcentaje del PIB.
- **Período usado:** 2016–2025.
- **Transformaciones:** promedio anual. La primera serie da el λ principal, y la segunda, el piso que discute el Apéndice.
- **Scripts:** `calib_lambda.m`, cuya salida usa `calib_perimetro.m`.

### Préstamos por tipo de titular, BCRA: `originales/bcra/perser_priv.xls`
- **Institución:** Banco Central de la República Argentina, Boletín Estadístico, cuadro XIX.
- **Enlace:** <https://www.bcra.gob.ar/archivos/Pdfs/PublicacionesEstadisticas/perser_priv.xls>
- **Variables:** saldos de préstamos al sector privado por tipo de titular, mensuales, en miles de pesos. Período usado: 2016–2025.
- **Transformaciones:** participación de las personas jurídicas no financieras en el total, para el piso de λ.
- **Script:** `calib_lambda.m`.

### Tipo de cambio, BCRA: `originales/bcra/com3500.xls`
- **Institución:** Banco Central de la República Argentina, tipo de cambio de referencia de la Comunicación "A" 3500, diario, en pesos por dólar.
- **Enlace:** <https://www.bcra.gob.ar/archivos/Pdfs/PublicacionesEstadisticas/com3500.xls>
- **Transformaciones:** valor de fin de año y promedio anual, para contrastar las devaluaciones de los años recientes.
- **Script:** `crisis_extendidas.m`.

### Tipo de cambio, FMI: `originales/fmi/`
- **Institución:** Fondo Monetario Internacional, *Exchange Rates* (IMF.STA:ER).
- **Enlace:** <https://data.imf.org/>. Consultas: `https://api.imf.org/external/sdmx/2.1/data/IMF.STA,ER/ARG.XDC_USD.EOP_RT.A` y la misma con `PA_RT`.
- **Variables:** moneda nacional por dólar, anual, de fin de período (`EOP_RT`) y promedio (`PA_RT`).
- **Transformaciones:** depreciación anual y su aceleración, para aplicar el criterio de crisis cambiaria de Laeven y Valencia desde 1970.
- **Scripts:** `crisis_extendidas.m`, `crisis_ventana4.m`.

### Cuenta de generación del ingreso, INDEC: `originales/indec/serie_cgi_10_26.xls`
- **Institución:** Instituto Nacional de Estadística y Censos, cuentas nacionales.
- **Enlace:** <https://www.indec.gob.ar/ftp/cuadros/economia/serie_cgi_10_26.xls>
- **Variables:** valor agregado bruto a precios básicos, remuneración al trabajo asalariado, ingreso mixto y excedente de explotación, por sector, en pesos corrientes. Trimestral con promedio anual, 2016–2025.
- **Transformaciones:** α es el excedente sobre excedente más remuneración, sin actividades inmobiliarias. El valor agregado es el denominador de K/Y.
- **Scripts:** `calib_alpha.m`, `calib_lambda.m`, `calib_perimetro.m`.

### Oferta y demanda globales, INDEC: `originales/indec/sh_oferta_demanda_09_26.xls`
- **Institución:** Instituto Nacional de Estadística y Censos, cuentas nacionales.
- **Enlace:** <https://www.indec.gob.ar/ftp/cuadros/economia/sh_oferta_demanda_09_26.xls>
- **Variables:** PIB a precios de 2004, desde 2004, con datos provisorios para los últimos años.
- **Transformaciones:** su crecimiento extiende la serie de la PWT después de 2023 para medir la pérdida de los episodios recientes.
- **Scripts:** `crisis_extendidas.m`, `crisis_ventana4.m`.

### Stock de capital por activo, INDEC: `procesados/stock_capital_por_activo.csv`
- **Institución:** Instituto Nacional de Estadística y Censos, *Documento de Trabajo* 52, cuadros 10 (precios de 2004) y 11 (precios corrientes).
- **Enlace:** <https://www.indec.gob.ar/ftp/cuadros/economia/productividad_stock_capital_10_26.pdf>
- **Variables:** stock neto de activos fijos por tipo, en millones de pesos, 2004–2025 (2024 provisorio, 2025 preliminar). Se usan los precios corrientes de 2016–2025.
- **Transformaciones:** los cuadros se extrajeron del texto del PDF y se controló que las partes sumen los totales, con diferencias de hasta un millón por redondeo. El capital empresarial es el total menos viviendas e infraestructura del gobierno.
- **Scripts:** `calib_lambda.m`, `calib_perimetro.m`.

### PIB real argentino: `procesados/PWT11_ARG_rgdpna.csv`
- Columna `rgdpna` de la PWT 11.0 para la Argentina, 1950–2023, sin otra transformación.
- **Script:** `tamanio_crisis.m`.

## No incluidos

### World Bank Enterprise Surveys, Argentina 2006, 2010 y 2017
- **Por qué no está:** hay que registrarse para acceder a los microdatos, y sus condiciones de acceso no autorizan a redistribuirlos.
- **Qué depende de él:** solo `codigo/calibracion/persistencia_wbes/estimar_rho.m`, el intento de estimar ρ que describe el Apéndice. No interviene en ninguna tabla ni figura.
- **Cómo obtenerlo y dónde colocarlo:** ver [`originales/wbes/LEEME.md`](originales/wbes/LEEME.md).

### Laeven y Valencia (2020), *Systemic Banking Crises Database II*
- **Por qué no está:** es material complementario de un artículo con derechos de la editorial.
- **Qué depende de él:** solo la comparación informativa de las secciones 4b y 4c de `crisis_extendidas.m`, que se omite si falta el archivo. Las fechas que el trabajo toma de esa base están escritas en el código.
- **Cómo obtenerlo y dónde colocarlo:** ver [`originales/laeven_valencia/LEEME.md`](originales/laeven_valencia/LEEME.md).

### Cifras tomadas de publicaciones
La caída de 5,73% es de Sandleris y Wright (2014), Tabla 3 de la versión NBER (WP 17552). La persistencia y la dispersión de la productividad son de Asker, Collard-Wexler y De Loecker (2012), Tabla 8. Las referencias completas están en el paper.
