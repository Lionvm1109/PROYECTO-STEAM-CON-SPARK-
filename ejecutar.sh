#!/usr/bin/env bash
# Ejecuta los tres notebooks en orden (01 ETL → 02 modelo → 03 consultas) en modo local,
# guardando las salidas dentro de cada notebook. Se borra DATOS/ para regenerar todo desde cero.
#
# Requisitos: python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
#             y un JDK 17 (ver env.sh)
set -euo pipefail
cd "$(dirname "$0")"
source env.sh

rm -rf notebooks/DATOS
for nb in notebooks/01_etl_steam.ipynb notebooks/02_modelo_similitud.ipynb notebooks/03_consultas_y_demo.ipynb; do
  [ -f "$nb" ] || continue
  echo ">> Ejecutando $nb"
  .venv/bin/python -m nbconvert --to notebook --execute --inplace \
    --ExecutePreprocessor.timeout=900 "$nb"
  # Quita los avisos de arranque de la JVM y barras de descarga (stderr)
  .venv/bin/python - "$nb" <<'PY'
import json, sys
ruta = sys.argv[1]
nb = json.load(open(ruta, encoding="utf-8"))
for celda in nb["cells"]:
    if celda["cell_type"] == "code":
        celda["outputs"] = [o for o in celda["outputs"] if o.get("name") != "stderr"]
json.dump(nb, open(ruta, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
PY
done
echo "Listo."
