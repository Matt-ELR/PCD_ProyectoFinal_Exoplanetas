
# ============================================================
# PROYECTO FINAL: RELACION MASA-RADIO DE EXOPLANETAS
# Archivo: 01_obtencion.R
# Descripcion: Obtencion de datos desde NASA Exoplanet Archive
# Fuente: NASA Exoplanet Archive - PSCompPars
# ============================================================


# 1. CONFIGURACION DEL PROYECTO -------------------------------

directorio_proyecto <- "."
directorio_datos <- file.path(directorio_proyecto, "datos")
directorio_resultados <- file.path(directorio_proyecto, "resultados")

# Crear carpetas si no existen
if (!dir.exists(directorio_datos)) {
  dir.create(directorio_datos, recursive = TRUE)
}

if (!dir.exists(directorio_resultados)) {
  dir.create(directorio_resultados, recursive = TRUE)
}


# 2. CARGA DE LIBRERIAS ----------------------------------------

paquetes <- c("readr", "httr2")

for (paquete in paquetes) {
  if (!requireNamespace(paquete, quietly = TRUE)) {
    install.packages(paquete)
  }
}

library(readr)
library(httr2)


# 3. CONSULTA A NASA EXOPLANET ARCHIVE -------------------------

# Direccion del servicio TAP de NASA
url_nasa <- "https://exoplanetarchive.ipac.caltech.edu/TAP/sync"

# Consulta ADQL: seleccionar las variables del proyecto
consulta <- paste(
  "SELECT",
  "pl_name,",
  "hostname,",
  "pl_orbper,",
  "pl_orbsmax,",
  "pl_rade,",
  "pl_radj,",
  "pl_bmasse,",
  "pl_bmassj,",
  "pl_bmassprov,",
  "pl_dens,",
  "pl_orbeccen",
  "FROM pscomppars",
  "ORDER BY pl_name"
)

cat("\n========================================\n")
cat("CONSULTANDO NASA EXOPLANET ARCHIVE\n")
cat("========================================\n")

# Construir y ejecutar la solicitud
respuesta <- request(url_nasa) |>
  req_url_query(
    query = consulta,
    format = "csv"
  ) |>
  req_perform()

# Verificar respuesta del servidor
resp_check_status(respuesta)

# Extraer contenido CSV
contenido_csv <- resp_body_string(respuesta)

if (nchar(contenido_csv) == 0) {
  stop("ERROR: NASA devolvio una respuesta vacia.")
}


# 4. IMPORTACION DE LOS DATOS ---------------------------------

exoplanetas_original <- read_csv(
  I(contenido_csv),
  na = c("", "NA", "NaN", "null"),
  show_col_types = FALSE
)

# Verificar columnas esperadas
columnas_esperadas <- c(
  "pl_name",
  "hostname",
  "pl_orbper",
  "pl_orbsmax",
  "pl_rade",
  "pl_radj",
  "pl_bmasse",
  "pl_bmassj",
  "pl_bmassprov",
  "pl_dens",
  "pl_orbeccen"
)

columnas_faltantes <- setdiff(
  columnas_esperadas,
  names(exoplanetas_original)
)

if (length(columnas_faltantes) > 0) {
  stop(
    paste(
      "ERROR: NASA no devolvio las columnas:",
      paste(columnas_faltantes, collapse = ", ")
    )
  )
}

cat("\nIMPORTACION COMPLETADA CORRECTAMENTE\n")


# 5. INFORMACION GENERAL --------------------------------------

numero_registros <- nrow(exoplanetas_original)
numero_variables <- ncol(exoplanetas_original)

cat("\n========================================\n")
cat("INFORMACION GENERAL\n")
cat("========================================\n")

cat("Fuente: NASA Exoplanet Archive\n")
cat("Tabla: PSCompPars\n")
cat("Registros:", numero_registros, "\n")
cat("Variables:", numero_variables, "\n")


# 6. ESTRUCTURA DE LOS DATOS ----------------------------------

cat("\nESTRUCTURA DEL CONJUNTO DE DATOS\n")
str(exoplanetas_original)

cat("\nPRIMERAS 10 OBSERVACIONES\n")
print(head(exoplanetas_original, 10))

cat("\nRESUMEN ESTADISTICO\n")
print(summary(exoplanetas_original))


# 7. GUARDAR COPIA DE LOS DATOS -------------------------------

archivo_salida <- file.path(
  directorio_resultados,
  "exoplanetas_original.csv"
)

write_csv(
  exoplanetas_original,
  archivo_salida
)

cat("\n========================================\n")
cat("PROCESO FINALIZADO CORRECTAMENTE\n")
cat("Datos obtenidos directamente desde NASA.\n")
cat("Registros descargados:", numero_registros, "\n")
cat("Copia guardada en:", archivo_salida, "\n")
cat("========================================\n")
