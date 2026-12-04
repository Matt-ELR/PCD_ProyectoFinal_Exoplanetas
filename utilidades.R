
datos <- read.csv(
  "./resultados/exoplanetas_limpios.csv"
)

cat("Indicadores de limite de masa:\n")
print(dput(table(datos$pl_bmasselim, useNA = "ifany")))

cat("\nIndicadores de limite de radio:\n")
print(dput(table(datos$pl_radelim, useNA = "ifany")))

cat("\nCombinaciones de ambos indicadores:\n")
print(table(
  masa = datos$pl_bmasselim,
  radio = datos$pl_radelim,
  useNA = "ifany"
))
