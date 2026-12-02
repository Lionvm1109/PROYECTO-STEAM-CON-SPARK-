# Origen de los datos

Los archivos de datos **no se suben a Git**: cada notebook los descarga o los regenera
en una carpeta `DATOS/` junto al notebook (en Colab: `/content/DATOS/`).

## Dataset crudo: `steam-200k.csv`

| Campo | Valor |
|---|---|
| Fuente | Kaggle — [`tamber/steam-video-games`](https://www.kaggle.com/datasets/tamber/steam-video-games) |
| Descarga | `kagglehub.dataset_download("tamber/steam-video-games")` (público, sin token) |
| Tamaño | 8.54 MB · 200,000 filas · **sin cabecera** |
| Usuarios / juegos | 12,393 usuarios · 5,155 títulos |

| Columna | Tipo | Descripción |
|---|---|---|
| `user_id` | int → string | Identificador anónimo del usuario de Steam |
| `game_title` | string | Nombre del juego |
| `behavior` | string | `purchase` (129,511 filas) o `play` (70,489 filas) |
| `value` | double | `1.0` si es compra; **horas jugadas** si es `play` |
| `unused` | int | Siempre `0` (se descarta) |

## Archivos derivados (Parquet)

| Archivo | Lo genera | Filas | Esquema |
|---|---|---|---|
| `DATOS/steam_clean.parquet` | `01_etl_steam.ipynb` | 50,263 | `game_title`, `user_id`, `hours`, `score = log1p(hours)` |
| `DATOS/steam_similarity.parquet` | `02_modelo_similitud.ipynb` | 19,232 pares | `game_a`, `game_b`, `comunes`, `producto_punto`, `similitud`, `cos_comunes` |

> Nota de calidad: `steam_clean.parquet` trae 6 pares (usuario, juego) repetidos; el notebook 02
> los consolida sumando horas antes del self-join (50,257 interacciones únicas).
