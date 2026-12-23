"""Figura 1 del paper: TFP del modelo con las crisis en sus fechas historicas y TFP observada.

Toma la trayectoria media que imprime trayectoria_v3.m y la TFP de la Penn World Table.
Uso:  python figuras/figura_trayectoria_paper.py [carpeta_con_salida_trayectoria_v3.txt]
Por defecto lee resultados/originales. Requiere numpy, pandas, openpyxl y matplotlib.
"""
import re
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

RAIZ = Path(__file__).resolve().parents[1]
origen = Path(sys.argv[1]) if len(sys.argv) > 1 else RAIZ / "resultados" / "originales"

# Trayectoria del modelo: anio, media, p5 y p95 de 100*log(TFP/TFP sin crisis)
modelo = {}
for linea in (origen / "salida_trayectoria_v3.txt").read_text(encoding="utf-8").splitlines():
    if linea.startswith("1997-2003"):
        break
    m = re.match(r"\s*(\d{4})\s+(-?[\d.]+)\s+(-?[\d.]+)\s+(-?[\d.]+)\s*$", linea)
    if m:
        modelo[int(m[1])] = float(m[2])
modelo = pd.Series(modelo).loc[1970:2023]

# TFP observada (rtfpna): desvio de 100*log respecto de su tendencia de Hodrick-Prescott (100)
pwt = pd.read_excel(RAIZ / "datos" / "originales" / "pwt" / "pwt110.xlsx", sheet_name="Data")
pwt = pwt[(pwt.countrycode == "ARG") & pwt.year.between(1970, 2023)].set_index("year")
y = 100 * np.log(pwt.rtfpna.astype(float).values)
D = np.diff(np.eye(len(y)), 2, axis=0)
ciclo = y - np.linalg.solve(np.eye(len(y)) + 100 * D.T @ D, y)
print("Correlacion en niveles   %.3f" % np.corrcoef(modelo.values, ciclo)[0, 1])
print("Correlacion en variaciones %.3f" % np.corrcoef(np.diff(modelo.values), np.diff(y))[0, 1])

plt.rcParams.update({"font.family": "serif", "font.size": 9, "pdf.fonttype": 42,
                     "font.serif": ["Palatino", "TeX Gyre Pagella", "P052", "DejaVu Serif"]})
fig, ax = plt.subplots(figsize=(6.3, 2.3))
for i, j in [(1975, 1975), (1980, 1982), (1987, 1991), (1995, 1995), (2001, 2003), (2013, 2015), (2018, 2020), (2022, 2023)]:
    ax.axvspan(i - .5, j + .5, color="0.88", lw=0)
ax.axhline(0, color="0.5", lw=.6)
ax.plot(modelo.index, modelo.values, color="k", lw=1.7, label="Modelo, respecto del estado estacionario sin crisis")
ax.plot(pwt.index, ciclo, color=(.84, .37, 0), lw=1.4, ls=(0, (4, 2)), label="PWT 11.0, desvío respecto de la tendencia")
ax.set_xlim(1970, 2023.5)
ax.set_ylim(-15, 8)
ax.set_yticks([-15, -10, -5, 0, 5])
ax.set_ylabel("Diferencia logarítmica × 100")
for k in ("top", "right"):
    ax.spines[k].set_visible(False)
ax.legend(loc="lower center", bbox_to_anchor=(.5, 1.0), ncol=2, frameon=False, fontsize=8.5, handlelength=2.6)
fig.tight_layout(pad=.3)
fig.savefig(RAIZ / "figuras" / "trayectoria_paper.pdf")
