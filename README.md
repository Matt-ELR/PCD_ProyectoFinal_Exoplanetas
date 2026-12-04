# Relación masa-radio de exoplanetas confirmados

Proyecto final de la unidad de aprendizaje **Programación para Ciencia de Datos**, desarrollado en R y RStudio.

## 1. Descripción del proyecto

El proyecto analiza la relación empírica entre la masa y el radio de los exoplanetas confirmados registrados en el NASA Exoplanet Archive.

La pregunta principal de investigación es:

**¿Qué modelo describe mejor la relación masa-radio y existen grupos naturales de planetas?**

El objetivo es ajustar y comparar modelos de regresión para describir la relación entre ambas variables, evaluar su desempeño predictivo y explorar posibles agrupamientos de exoplanetas mediante el algoritmo K-means.

Se consideran las transformaciones logarítmicas de masa y radio, modelos de regresión lineal y polinómica, validación cruzada, análisis de incertidumbres y agrupamiento no supervisado.

## 2. Fuente y descripción de los datos

### Fuente de información

Los datos se obtuvieron del **NASA Exoplanet Archive**, un servicio administrado por el California Institute of Technology (Caltech), bajo contrato con la NASA.

- Institución: NASA Exoplanet Archive.
- Tabla utilizada: `PSCompPars` (Planetary Systems Composite Parameters).
- Servicio de consulta: Table Access Protocol (TAP).
- URL del archivo: https://exoplanetarchive.ipac.caltech.edu/
- URL del servicio TAP: https://exoplanetarchive.ipac.caltech.edu/TAP/sync
- Documentación de columnas: https://exoplanetarchive.ipac.caltech.edu/docs/API_PS_columns.html
- Fecha de consulta: 4 de diciembre de 2026.

La tabla `PSCompPars` contiene un registro por planeta y reúne parámetros planetarios y de sus sistemas anfitriones para facilitar el análisis estadístico de la población de exoplanetas.

### Obtención de los datos

La descarga se realiza automáticamente mediante una consulta ADQL al servicio TAP. No es necesario descargar manualmente el conjunto de datos.

Se seleccionaron 17 variables relacionadas con la identificación de los planetas, sus características orbitales, masa, radio, densidad e incertidumbres de las mediciones.

Las variables principales utilizadas son:

| Variable | Descripción | Unidad |
|---|---|---|
| `pl_name` | Nombre del exoplaneta | — |
| `hostname` | Nombre de la estrella anfitriona | — |
| `pl_bmasse` | Masa del planeta | Masas terrestres |
| `pl_rade` | Radio del planeta | Radios terrestres |
| `pl_bmasseerr1` | Incertidumbre positiva de la masa | Masas terrestres |
| `pl_bmasseerr2` | Incertidumbre negativa de la masa | Masas terrestres |
| `pl_radeerr1` | Incertidumbre positiva del radio | Radios terrestres |
| `pl_radeerr2` | Incertidumbre negativa del radio | Radios terrestres |
| `pl_bmasselim` | Indicador del tipo de medición de masa | — |
| `pl_radelim` | Indicador del tipo de medición de radio | — |
| `pl_orbper` | Periodo orbital | Días |
| `pl_orbsmax` | Semieje mayor de la órbita | UA |
| `pl_radj` | Radio del planeta | Radios de Júpiter |
| `pl_bmassj` | Masa del planeta | Masas de Júpiter |
| `pl_bmassprov` | Procedencia del valor de masa | — |
| `pl_dens` | Densidad del planeta | g/cm³ |
| `pl_orbeccen` | Excentricidad orbital | — |

La unidad de observación es un exoplaneta registrado en la tabla `PSCompPars`.

### Tamaño del conjunto de datos

En la ejecución documentada del proyecto se obtuvieron:

- Registros originales: 6,476.
- Variables descargadas: 17.
- Registros válidos después de la limpieza: 6,402.

El archivo original se guarda en `resultados/exoplanetas_original.csv`.

## 3. Estructura del proyecto

La organización de archivos utilizada es la siguiente:

```text
ProyectoFinal/
│
├── README.md
│
├── 01_obtencion.R
├── 02_limpieza.R
├── 03_analisis_exploratorio.R
├── 04_modelos_regresion.R
├── 04_comparacion_incertidumbre.R
├── 05_clustering.R
├── 06_evaluacion_modelos.R
│
└── resultados/
    ├── exoplanetas_original.csv
    ├── exoplanetas_limpios.csv
    ├── faltantes_datos.csv
    ├── comparacion_incertidumbre.csv
    ├── predicciones_incertidumbre.csv
    ├── modelo_pol_A.rds
    ├── modelo_pol_B.rds
    ├── resumen_diagnosticos.csv
    ├── diagnosticos_escenario_A.csv
    ├── diagnosticos_escenario_B.csv
    ├── comparacion_RMSE.png
    ├── graficas_diagnostico_escenario_A.pdf
    ├── graficas_diagnostico_escenario_B.pdf
    ├── residuos_escenario_A.png
    └── residuos_escenario_B.png
```

Los archivos de resultados se generan durante la ejecución de los scripts. Algunas salidas adicionales, como las gráficas exploratorias y los resultados del clustering, también se guardan en esta carpeta.

## 4. Requisitos de ejecución

Para ejecutar el proyecto se requiere:

- R.
- RStudio.
- Conexión a Internet para consultar el NASA Exoplanet Archive.
- Paquetes de R utilizados en los scripts.

Los paquetes principales empleados incluyen:

- `httr2`: conexión y consulta del servicio TAP.
- `dplyr`: manipulación y transformación de datos.
- `readr`: lectura y escritura de archivos CSV.
- `ggplot2`: elaboración de visualizaciones.
- `cluster`: evaluación de agrupamientos mediante silueta.
- `lmtest`: pruebas estadísticas de diagnóstico de regresión.

También se utilizan funciones de los paquetes base de R, como `stats`, `utils` y `graphics`.

### Instalación de paquetes

Si los paquetes no están instalados, ejecutar en la consola de R:

```r
install.packages(c(
  "httr2",
  "dplyr",
  "readr",
  "ggplot2",
  "cluster",
  "lmtest"
))
```

## 5. Instrucciones de ejecución

### Preparación

1. Descargar o clonar la carpeta del proyecto.
2. Abrir RStudio.
3. Establecer `ProyectoFinal` como directorio de trabajo.
4. Verificar que exista la carpeta `resultados`. Si no existe, crearla.
5. Comprobar que los paquetes requeridos estén instalados.
6. Contar con conexión a Internet para ejecutar la descarga.

Se recomienda ejecutar los scripts desde la carpeta principal del proyecto para que las rutas relativas funcionen correctamente.

### Orden de ejecución

Los scripts deben ejecutarse en el siguiente orden:

**1. `01_obtencion.R` — Obtención de datos**

Consulta el NASA Exoplanet Archive mediante TAP y descarga las 17 variables seleccionadas.

Genera:

- `resultados/exoplanetas_original.csv`

**2. `02_limpieza.R` — Limpieza y preparación**

Identifica valores faltantes, elimina duplicados y registros sin masa o radio positivos. Conserva las incertidumbres y los indicadores de límites de medición. Calcula las incertidumbres relativas y clasifica las observaciones según su disponibilidad y magnitud.

Genera:

- `resultados/exoplanetas_limpios.csv`
- `resultados/faltantes_datos.csv`

**3. `03_analisis_exploratorio.R` — Análisis exploratorio**

Calcula estadísticas descriptivas, analiza distribuciones, identifica valores atípicos y estudia la asociación entre masa y radio. Incluye transformaciones logarítmicas y visualizaciones.

**4. `04_modelos_regresion.R` — Modelos de regresión**

Ajusta y compara modelos lineales, log-log y polinómicos. Evalúa su desempeño mediante validación cruzada y analiza la relación por intervalos de masa.

**5. `05_clustering.R` — Agrupamiento de exoplanetas**

Aplica K-means utilizando el logaritmo de la masa y el radio, con variables estandarizadas. Evalúa diferentes cantidades de grupos mediante el coeficiente de silueta.

**6. `04_comparacion_incertidumbre.R` — Comparación de escenarios**

Compara el modelo polinómico utilizando todas las mediciones puntuales válidas frente a un subconjunto con incertidumbres completas y no altas. Utiliza las mismas observaciones de prueba para evaluar ambos modelos.

Genera:

- `resultados/comparacion_incertidumbre.csv`
- `resultados/predicciones_incertidumbre.csv`
- `resultados/modelo_pol_A.rds`
- `resultados/modelo_pol_B.rds`
- `resultados/comparacion_RMSE.png`

**7. `06_evaluacion_modelos.R` — Evaluación de supuestos**

Analiza los residuos de los modelos de ambos escenarios mediante pruebas de normalidad, homocedasticidad, distancia de Cook, leverage y gráficas de diagnóstico.

Genera:

- `resultados/resumen_diagnosticos.csv`
- `resultados/diagnosticos_escenario_A.csv`
- `resultados/diagnosticos_escenario_B.csv`
- Gráficas de diagnóstico en PDF y PNG.

Para reproducir el proyecto completo, ejecutar todos los scripts en el orden indicado. Los scripts que dependen de archivos generados en etapas anteriores requieren que dichas etapas se hayan completado correctamente.

## 6. Preparación y criterios de limpieza

La limpieza se realiza mediante código para mantener la reproducibilidad del análisis.

Se aplicaron los siguientes criterios:

1. Identificación de valores faltantes por variable.
2. Eliminación de registros duplicados, si existieran.
3. Exclusión de observaciones sin masa o radio disponibles.
4. Exclusión de valores de masa o radio no positivos, debido a la aplicación posterior de logaritmos.
5. Conservación de las incertidumbres positivas y negativas proporcionadas por NASA.
6. Cálculo de incertidumbre relativa mediante el mayor valor absoluto entre ambas incertidumbres, dividido entre la medición correspondiente.

Se estableció un umbral operativo del 50% para identificar mediciones con alta incertidumbre. Este umbral constituye una decisión metodológica del proyecto y no una clasificación oficial del NASA Exoplanet Archive.

Los indicadores de límites de medición también se conservaron. Para la comparación de regresión se utilizaron observaciones con mediciones puntuales tanto de masa como de radio.

## 7. Métodos de análisis

### Análisis exploratorio

Se calcularon medidas de tendencia central y dispersión, se estudiaron los valores atípicos y se analizaron las correlaciones de Pearson y Spearman.

### Regresión

Se compararon tres aproximaciones:

- Regresión lineal en escala original.
- Regresión log-log.
- Regresión polinómica en escala log-log.

El modelo polinómico considera el logaritmo de la masa y su término cuadrático como predictores del logaritmo del radio.

El desempeño predictivo se evaluó mediante validación cruzada de cinco particiones, utilizando RMSE y MAE en la escala original del radio.

### Comparación de incertidumbres

Se definieron dos escenarios:

- Escenario A: 6,204 observaciones con mediciones puntuales de masa y radio.
- Escenario B: 1,453 observaciones con mediciones puntuales e incertidumbres completas que no superan el umbral del 50%.

Ambos modelos se evaluaron sobre las mismas observaciones de prueba para facilitar una comparación directa.

### Agrupamiento

Se aplicó K-means sobre las variables logarítmicas de masa y radio, después de estandarizarlas. Se evaluaron valores de k entre 2 y 6 mediante el coeficiente de silueta.

### Diagnóstico de modelos

Se utilizaron las pruebas de Shapiro-Wilk y Breusch-Pagan, además de las gráficas de residuos, Q-Q, Scale-Location y Residuals vs Leverage.

## 8. Resultados principales

En el análisis exploratorio se obtuvo una correlación de Spearman de aproximadamente 0.930 entre masa y radio, lo que indica una asociación monótona positiva fuerte.

La comparación inicial de regresión mostró que el modelo polinómico log-log obtuvo el menor RMSE entre los modelos evaluados.

En el análisis de agrupamiento, el valor de k = 2 obtuvo el mayor coeficiente de silueta entre las alternativas probadas, con un valor aproximado de 0.710.

En la comparación de incertidumbres se obtuvieron los siguientes resultados:

| Métrica | Escenario A | Escenario B |
|---|---:|---:|
| Observaciones de entrenamiento final | 6,204 | 1,453 |
| Observaciones de prueba | 1,453 | 1,453 |
| RMSE | 4.02 | 3.70 |
| MAE | 2.30 | 2.04 |
| R² ajustado | 0.9219 | 0.8555 |

El escenario B obtuvo menores errores de predicción sobre el conjunto de prueba compartido, aunque utiliza una cantidad considerablemente menor de observaciones.

Los diagnósticos mostraron desviaciones respecto a los supuestos de normalidad y homocedasticidad en ambos escenarios. El escenario B presentó un comportamiento más favorable, pero no eliminó completamente estas limitaciones.

## 9. Limitaciones

El análisis presenta las siguientes limitaciones:

- La disponibilidad de incertidumbres es desigual entre los registros.
- La exclusión de observaciones sin incertidumbres completas reduce considerablemente el tamaño de la muestra.
- El umbral del 50% es una decisión operativa y puede modificar la composición del conjunto analizado.
- La tabla `PSCompPars` proporciona parámetros compuestos que facilitan el análisis poblacional, pero no necesariamente constituyen un conjunto de parámetros completamente autoconsistente para cada planeta.
- Los resultados pueden estar afectados por sesgos de detección y por la disponibilidad desigual de mediciones de masa y radio.
- Los residuos presentan desviaciones de normalidad y heterocedasticidad.
- La independencia de las observaciones no se verificó; distintos planetas pueden pertenecer a un mismo sistema anfitrión.
- Los agrupamientos obtenidos mediante K-means son estructuras estadísticas y no demuestran por sí mismos la existencia de categorías físicas discretas de planetas.

Por lo tanto, los modelos describen asociaciones empíricas y no permiten establecer relaciones causales ni determinar directamente la composición física de cada planeta.

## 10. Reproducibilidad y versiones

Los scripts utilizan semillas aleatorias en los procedimientos que dependen de la generación de números aleatorios, para favorecer la reproducibilidad de los resultados.

Para registrar las versiones del entorno de ejecución, ejecutar:

```r
sessionInfo()
```

Se recomienda conservar la salida de este comando junto con los archivos del proyecto o utilizar `renv` para registrar las versiones específicas de los paquetes.

La descarga de datos se realiza nuevamente desde NASA cuando se ejecuta `01_obtencion.R`. Debido a que el archivo se actualiza, una consulta realizada en otra fecha puede devolver diferentes registros o valores.

Para reproducir exactamente los resultados presentados, se debe conservar también el archivo `exoplanetas_original.csv` utilizado en la ejecución documentada.

## 11. Referencias y reconocimiento de la fuente

NASA Exoplanet Archive. *Planetary Systems Composite Parameters Table*. California Institute of Technology. Disponible en: https://exoplanetarchive.ipac.caltech.edu/

NASA Exoplanet Archive. *Table Access Protocol (TAP) Documentation*. Disponible en: https://exoplanetarchive.ipac.caltech.edu/docs/TAP/usingTAP.html

Christiansen, J. L., et al. (2025). *The NASA Exoplanet Archive and Exoplanet Follow-up Observing Program: Data, Tools, and Usage*. The Planetary Science Journal, 6, 186. https://doi.org/10.3847/PSJ/ade3c2

Reconocimiento solicitado por NASA:

"This research has made use of the NASA Exoplanet Archive, which is operated by the California Institute of Technology, under contract with the National Aeronautics and Space Administration under the Exoplanet Exploration Program."

