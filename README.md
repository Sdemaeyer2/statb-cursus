# Cursus Statistiek B – werkversie (Quarto-boek)

Werkversie van de nieuwe cursus voor Statistiek B, die het Open Leerpakket (OLP) "Bivariate en multivariate statistiek: een Open Leerpakket met R" vervangt.
Gemaakt op 28/11/2026 als voorzet. Uitgewerkt: "Aan de slag met R" en de hoofdstukken 1-9.
Hoofdstuk 9 uit het OLP (ANCOVA/ANOVA met meerdere factoren) is geschrapt; hoofdstuk 10 uit het OLP (lingua franca: centreren, dummy's, ANCOVA, interacties) is nu hoofdstuk 9.
Interacties worden getekend met een gevorkte pijl + directe pijlen (R/teken_model.R voegt die directe pijlen automatisch toe).

- Renderen: open deze map als RStudio-project (of in Positron) en voer `quarto render` uit.
  Dat maakt in `_book/` zowel de website (index.html) als de pdf.
- Data: `data/Ondertitels_kern` en `data/Ondertitels` (gesimuleerde ondertitelstudie, leidend voorbeeld; script in `data-raw/simuleer_ondertitels.R`)
  en `data/Pisa` (opgeschoond). Experiment/Experiment2 worden niet meer gebruikt. Originelen staan ongewijzigd in `../Files/`.
- Packages: tidyverse (incl. broom), car, psych, performance (allemaal op de pc's in de computerlokalen). `check_model()` heeft ook `see` nodig (staat in de boekcode op eval: false).
- Gedeelde hulpbestanden: `R/opmaak.R` (lange output afbreken in de pdf) en `R/teken_model.R` (onderzoeksmodellen tekenen).
- Griekse letters in lopende tekst staan als LaTeX ($\chi^2$, $\eta^2$...), anders verdwijnen ze in de pdf.
- Opbouw per hoofdstuk: doelstellingen → uitleg met "Lees de formule" en "Lees de code" → oefening met respons eronder
  (online ingeklapt, in de pdf uitgeschreven) → code lezen → werken met AI → uitdiepingen (met verwijzingen vanuit de tekst) → functies.

## Online zetten

Het boek staat online op <https://sdemaeyer2.github.io/statb-cursus/> (pdf: <https://sdemaeyer2.github.io/statb-cursus/Bivariate-en-multivariate-statistiek.pdf>).

Zo werk je het bij:

1. Render lokaal met `quarto render` (maakt `_book/` opnieuw, website + pdf).
2. Commit en push alles, ook de map `_book/`, naar de branch `main`.
3. GitHub zet `_book/` dan vanzelf online (zie het tabblad *Actions*; na een minuut of twee staat de nieuwe versie live).

Er wordt op GitHub niets gerenderd: wat je lokaal rendert, komt online.
