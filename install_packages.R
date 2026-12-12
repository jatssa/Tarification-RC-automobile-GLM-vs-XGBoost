# Packages nécessaires pour exécuter tarification_rc_auto_glm_xgboost.Rmd
# À lancer une seule fois avant le premier knit.

install.packages(c(
  "xts", "sp", "zoo",
  "dplyr", "tidyr", "ggplot2", "stringr", "rlang",
  "skimr", "evir", "AER", "Metrics", "pscl",
  "corrplot", "questionr", "xgboost", "rmarkdown"
))

# Jeu de données freMTPL (package CASdatasets, hors CRAN)
install.packages(
  "CASdatasets",
  repos = "https://dutangc.perso.math.cnrs.fr/RRepository/pub/",
  type = "source"
)
