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
   * Normalización logarítmica de horas jugadas (`score = log1p(hours)`) para evitar sesgos por *outliers* (jugadores con miles de horas).
   * Poda de ruido: solo se conservan títulos con `>= 15` jugadores activos.
   * **Volumen limpio:** ~50,263 interacciones válidas.
   * **Esquema Parquet:** `game_title` (String), `user_id` (String), `hours` (Double), `score` (Double).
3. **Modelo Matemático (`DATOS/steam_similarity.parquet`):**
   * **Técnica:** *Self-Join* por `user_id` filtrando `game_a < game_b` para eliminar duplicados espejados (`A-B` / `B-A`) y auto-pares (`A-A`).
   * **Métrica:** Similitud del Coseno $\cos(\theta) = \frac{\sum (A \times B)}{\sqrt{\sum A^2} \times \sqrt{\sum B^2}}$ calculada sobre la columna `score` para pares con `>= 10` jugadores en común.
4. **Capa de Consumo (`spark.sql` & Visualización):**
   * Vistas temporales SQL para consultas de recomendación en tiempo real y gráficas exploratorias en Pandas/Matplotlib.

---

## 📂 Estructura del Repositorio

```text
PROYECTO-STEAM-CON-SPARK-/
├── data/                         # Documentación de origen de datos (archivos pesados ignorados en Git)
├── notebooks/
│   ├── 01_etl_steam.ipynb        # [COMPLETADO] Descarga vía kagglehub, limpieza, log1p y salida a Parquet
│   ├── 02_modelo_similitud.ipynb # [PENDIENTE] Lectura de Parquet, Self-Join y Similitud del Coseno
│   └── 03_consultas_y_demo.ipynb # [PENDIENTE] Consultas spark.sql(), recomendaciones Top-N y gráficas
└── README.md                     # Documentación técnica y contexto del proyecto
