# =============================================================================
#  De ondertitelstudie: gesimuleerde data voor de cursus Statistiek B
#
#  Gebaseerd op: Frumuselu, A. D., De Maeyer, S., Donche, V., &
#  Gutiérrez Colon Plana, M. (2015). Television series inside the EFL
#  classroom: Bridging the gap between teaching and learning informal
#  language through subtitles. Linguistics and Education, 32, 107-117.
#
#  Alle data zijn gesimuleerd. Ze geven geen echte personen weer.
#
#  Dit script maakt drie datasets:
#  1. Ondertitels_kern: de oorspronkelijke studie (36 studenten,
#     3 condities, 3 metingen), lang formaat. Overgenomen uit de reeds
#     gesimuleerde dataset Subtitles (cursus BAR, Edubron 2026).
#     Ondertitels_kern_breed: dezelfde data in breed formaat.
#  2. Ondertitels: een (fictief) vervolgonderzoek op grotere schaal
#     (240 studenten) met extra variabelen, breed formaat.
# =============================================================================

library(tidyverse)
library(here)

set.seed(2015)

# -----------------------------------------------------------------------------
# 1. Kernstudie
# -----------------------------------------------------------------------------

load(here("data-raw", "Subtitles_origineel.RData"))

Ondertitels_kern <- Subtitles |>
  mutate(
    student = as.integer(student),
    conditie = factor(
      condition,
      levels = c("FL", "MT", "NoSub"),
      labels = c("Engels", "Spaans", "Geen")
    ),
    meting = factor(
      occasion,
      levels = c("Occ1", "Occ2", "Occ3"),
      labels = c("begin", "midden", "einde")
    )
  ) |>
  select(
    student,
    conditie,
    meting,
    fluency
  ) |>
  as_tibble()

# Dezelfde kernstudie in breed formaat: één rij per student,
# met elke meting in een eigen kolom.
Ondertitels_kern_breed <- Ondertitels_kern |>
  pivot_wider(
    names_from = meting,
    values_from = fluency,
    names_prefix = "fluency_"
  )

# -----------------------------------------------------------------------------
# 2. Vervolgonderzoek
#    240 studenten: 80 per conditie, binnen elke conditie 40 met lage en
#    40 met hoge voorkennis Engels.
# -----------------------------------------------------------------------------

n_per_cel <- 40

Ondertitels <- expand_grid(
  conditie = c("Engels", "Spaans", "Geen"),
  voorkennis = c("laag", "hoog"),
  nummer = 1:n_per_cel
) |>
  mutate(
    student = 100L + row_number(),
    conditie = factor(conditie, levels = c("Engels", "Spaans", "Geen")),
    voorkennis = factor(voorkennis, levels = c("laag", "hoog")),
    geslacht = factor(
      sample(c("vrouw", "man"), n(), replace = TRUE, prob = c(0.6, 0.4)),
      levels = c("vrouw", "man")
    ),

    # Uren per week Engelstalige media thuis: rechtsscheef, hoger bij hoge voorkennis
    media_uren = round(rgamma(n(), shape = 2, rate = 0.5) + 2 * (voorkennis == "hoog"), 1),

    # Motivatie (schaalscore 1-5), hangt samen met media_uren
    motivatie = 2.6 + 0.12 * media_uren + 0.15 * (geslacht == "vrouw") + rnorm(n(), 0, 0.55),
    motivatie = round(pmin(pmax(motivatie, 1), 5), 1),

    # Fluency bij de start
    fluency_begin = 98 + 9 * (voorkennis == "hoog") + 0.5 * media_uren + rnorm(n(), 0, 6),

    # Vooruitgang over 26 weken, met een interactie conditie x voorkennis:
    # Spaanse ondertitels helpen vooral beginners, Engelse vooral gevorderden.
    winst_verwacht = case_when(
      conditie == "Geen" ~ 3,
      conditie == "Spaans" & voorkennis == "laag" ~ 10,
      conditie == "Spaans" & voorkennis == "hoog" ~ 5,
      conditie == "Engels" & voorkennis == "laag" ~ 8,
      conditie == "Engels" & voorkennis == "hoog" ~ 17
    ),
    winst = winst_verwacht +
      1.5 * (motivatie - 3.2) +
      0.25 * (media_uren - 4) +
      rnorm(n(), 0, if_else(conditie == "Engels", 7, 4.5)),

    fluency_einde = fluency_begin + winst,
    fluency_midden = fluency_begin + 0.45 * winst + rnorm(n(), 0, 3),

    # Niveau B2 bereikt op het einde?
    niveau_B2 = factor(
      if_else(fluency_einde >= 118, "ja", "nee"),
      levels = c("nee", "ja")
    )
  )

# Realistische 'rommel': twee uitschieters in media_uren, ontbrekende waarden
uitschieters <- sample(Ondertitels$student, 2)
Ondertitels <- Ondertitels |>
  mutate(
    media_uren = if_else(student %in% uitschieters, c(32, 38)[match(student, uitschieters)], media_uren),
    motivatie = if_else(student %in% sample(student, 6), NA_real_, motivatie),
    fluency_midden = if_else(student %in% sample(student, 8), NA_real_, fluency_midden),
    across(starts_with("fluency"), \(x) round(x, 1))
  ) |>
  select(
    student,
    conditie,
    voorkennis,
    geslacht,
    media_uren,
    motivatie,
    fluency_begin,
    fluency_midden,
    fluency_einde,
    niveau_B2
  )

# -----------------------------------------------------------------------------
# 3. Bewaren
# -----------------------------------------------------------------------------

save(Ondertitels_kern, file = here("data", "Ondertitels_kern.RData"))
save(Ondertitels_kern_breed, file = here("data", "Ondertitels_kern_breed.RData"))
save(Ondertitels, file = here("data", "Ondertitels.RData"))
write_csv(Ondertitels_kern, here("data", "Ondertitels_kern.csv"))
write_csv(Ondertitels_kern_breed, here("data", "Ondertitels_kern_breed.csv"))
write_csv(Ondertitels, here("data", "Ondertitels.csv"))
