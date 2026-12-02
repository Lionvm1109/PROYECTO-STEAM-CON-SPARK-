# 🎮 Steam Recommender System con PySpark (Filtrado Colaborativo)

Sistema de recomendación de videojuegos basado en comportamiento real de usuarios (horas jugadas), implementado mediante procesamiento distribuido en **Apache Spark (PySpark)** utilizando **Filtrado Colaborativo Basado en Ítems (Item-Based Collaborative Filtering)** y **Similitud del Coseno**.

---

## 📋 Contexto del Proyecto (Para Colaboradores )

Este proyecto fue desarrollado para la materia de **Manejo Masivo de Datos** replicando una arquitectura ETL y analítica distribuida en Google Colab. 

### Flujo de Datos y Esquemas (Data Pipeline)
1. **Ingesta Cruda (`steam-200k.csv`):**
   * **Origen:** Dataset público de Kaggle (`tamber/steam-video-games` vía `kagglehub`).
   * **Volumen:** 200,000 registros sin cabecera.
   * **Esquema crudo:** `user_id` (String), `game_title` (String), `behavior` (`purchase` | `play`), `value` (Float: horas jugadas), `unused` (Int).
2. **Transformación y Limpieza (`DATOS/steam_clean.parquet`):**
   * Filtrado exclusivo de interacciones reales (`behavior == 'play'` y `value > 0.5` horas).
   * **Control de calidad:** 6 pares (usuario, juego) aparecen dos veces en el CSV; se consolidan sumando horas (59,227 → 59,221) antes del filtro de popularidad.
   * Normalización logarítmica de horas jugadas (`score = log1p(hours)`) para evitar sesgos por *outliers* (jugadores con miles de horas).
   * Poda de ruido: solo se conservan títulos con `>= 15` jugadores activos.
   * **Volumen limpio:** 50,257 interacciones únicas (una fila por usuario y juego) de 670 juegos.
   * **Esquema Parquet:** `game_title` (String), `user_id` (String), `hours` (Double), `score` (Double).
3. **Modelo Matemático (`DATOS/steam_similarity.parquet`):**
   * **Técnica:** *Self-Join* por `user_id` filtrando `game_a < game_b` para eliminar duplicados espejados (`A-B` / `B-A`) y auto-pares (`A-A`).
   * **Métrica:** Similitud del Coseno $\cos(\theta) = \frac{\sum (A \times B)}{\sqrt{\sum A^2} \times \sqrt{\sum B^2}}$ calculada sobre la columna `score` para pares con `>= 10` jugadores en común.
   * **Norma completa:** el numerador sale del *self-join* (solo usuarios que jugaron ambos), pero $\sqrt{\sum A^2}$ y $\sqrt{\sum B^2}$ se calculan con **todos** los jugadores de cada juego. Restringirlas a los usuarios en común hace que casi todo par valga 0.7–0.95 y empeora el modelo (ver evaluación).
   * **Verificación:** el notebook 02 comprueba que no haya pares (usuario, juego) repetidos antes del self-join.
   * **Volumen:** 811,042 co-ocurrencias → 160,055 pares → **19,232 pares** con ≥ 10 jugadores en común (643 de 670 juegos con al menos un vecino).
   * **Esquema Parquet:** `game_a`, `game_b`, `comunes`, `producto_punto`, `similitud`, `cos_comunes`.
4. **Capa de Consumo (`spark.sql` & Visualización):**
   * Vistas temporales SQL para consultas de recomendación en tiempo real y gráficas exploratorias en Pandas/Matplotlib.
   * Vistas: `interacciones`, `similitud` y `vecinos` (el modelo desdoblado en ambos sentidos con `UNION ALL`).
   * `recomendar(juego, n)` y `recomendar_usuario(user_id, n)` con consultas parametrizadas (`:juego`, `:uid`, `:n`).

---

## 📊 Resultados

| Si te gustó… | Top-3 recomendado |
|---|---|
| The Elder Scrolls V Skyrim | Fallout New Vegas · Borderlands 2 · Dishonored |
| Portal 2 | Portal · Left 4 Dead 2 · Half-Life 2 |
| Sid Meier's Civilization V | Civilization Beyond Earth · Skyrim · XCOM Enemy Unknown |
| Counter-Strike Global Offensive | Garry's Mod · PAYDAY 2 · Team Fortress 2 |

**Evaluación *hold-out*** (a 2,027 usuarios con ≥ 5 juegos se les oculta uno y se recalcula el modelo sin él):

| Recomendador | Hit@5 | Hit@10 |
|---|---|---|
| Popularidad (línea base) | 17.5 % | 24.2 % |
| Coseno solo usuarios en común | 13.8 % | 20.6 % |
| **Coseno norma completa (modelo)** | **23.7 %** | **31.4 %** |

---

## ▶️ Cómo ejecutar

**Google Colab:** abrir cada notebook y ejecutar todo. Cada uno es autosuficiente: si no encuentra los Parquet del paso anterior (Colab usa una máquina distinta por notebook), los regenera con las mismas reglas.

**Local (Linux):**
```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
# Requiere un JDK 17; ajustar JAVA_HOME en env.sh si está en otra ruta
./ejecutar.sh   # ejecuta 01, 02 y 03 en orden y guarda las salidas en los notebooks
```

---

## 📂 Estructura del Repositorio

```text
PROYECTO-STEAM-CON-SPARK-/
├── data/                         # Documentación de origen de datos (archivos pesados ignorados en Git)
├── notebooks/
│   ├── 01_etl_steam.ipynb        # [COMPLETADO] Descarga vía kagglehub, limpieza, log1p y salida a Parquet
│   ├── 02_modelo_similitud.ipynb # [COMPLETADO] Lectura de Parquet, Self-Join y Similitud del Coseno
│   └── 03_consultas_y_demo.ipynb # [COMPLETADO] Consultas spark.sql(), recomendaciones Top-N y gráficas
├── requirements.txt              # Dependencias para ejecución local
├── env.sh / ejecutar.sh          # JDK + venv y ejecución de los notebooks 01, 02 y 03
└── README.md                     # Documentación técnica y contexto del proyecto
```
