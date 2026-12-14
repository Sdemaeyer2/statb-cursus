# Hulpfunctie om onderzoeksmodellen te tekenen volgens de tekenconventie van de cursus (overgenomen uit het OLP):
# - kwantitatieve variabele: één rechthoek
# - kwalitatieve variabele met 2 categorieën: twee rechthoeken boven elkaar
# - kwalitatieve variabele met > 2 categorieën: drie rechthoeken boven elkaar
# - causaal verband: pijl in één richting; samenhang: pijl in twee richtingen
# - interactie: 'gevorkte pijl': een lijn uit elk van beide betrokken variabelen, die samenkomen
#   in één punt, met vandaar één pijl naar de afhankelijke variabele. De directe pijlen van
#   beide variabelen naar Y (de hoofdeffecten) worden altijd mee getekend.

library(ggplot2)

teken_model <- function(variabelen, pijlen = NULL, interacties = NULL) {
  b <- 1.15  # halve breedte van een vak
  h <- 0.32  # halve hoogte van een vak

  vakken <- do.call(rbind, lapply(seq_len(nrow(variabelen)), function(i) {
    v <- variabelen[i, ]
    k <- switch(v$type, kwant = 1, kwal2 = 2, kwal3 = 3)
    hoogte <- 2 * h / k
    data.frame(
      xmin = v$x - b, xmax = v$x + b,
      ymin = v$y - h + (seq_len(k) - 1) * hoogte + 0.02,
      ymax = v$y - h + seq_len(k) * hoogte - 0.02
    )
  }))

  rand <- function(van, naar) {
    # punt op de rand van vak 'van' richting vak 'naar'
    dx <- naar$x - van$x; dy <- naar$y - van$y
    s <- min(if (dx != 0) (b + 0.08) / abs(dx) else Inf, if (dy != 0) (h + 0.08) / abs(dy) else Inf)
    c(van$x + s * dx, van$y + s * dy)
  }
  zoek <- function(naam) variabelen[variabelen$naam == naam, ]

  p <- ggplot() +
    geom_rect(
      data = vakken,
      aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax),
      fill = "white", colour = "black", linewidth = 0.4
    ) +
    geom_text(
      data = variabelen,
      aes(x = x, y = y - h - 0.22, label = naam),
      size = 3.3
    )

  # conventie: bij een interactie altijd de directe pijlen van beide variabelen naar Y
  if (!is.null(interacties)) {
    extra <- data.frame(
      van = c(interacties$van, interacties$moderator),
      naar = rep(interacties$naar, 2),
      soort = "causaal"
    )
    pijlen <- unique(rbind(pijlen[, c("van", "naar", "soort")], extra))
  }
  middens <- list()
  if (!is.null(pijlen)) {
    for (i in seq_len(nrow(pijlen))) {
      a <- zoek(pijlen$van[i]); z <- zoek(pijlen$naar[i])
      begin <- rand(a, z); eind <- rand(z, a)
      dubbel <- pijlen$soort[i] == "samenhang"
      p <- p + annotate(
        "segment", x = begin[1], y = begin[2], xend = eind[1], yend = eind[2],
        arrow = arrow(length = unit(0.2, "cm"), type = "closed", ends = if (dubbel) "both" else "last"),
        linewidth = 0.5
      )
      middens[[paste(pijlen$van[i], pijlen$naar[i])]] <- (begin + eind) / 2
    }
  }
  if (!is.null(interacties)) {
    for (i in seq_len(nrow(interacties))) {
      a <- zoek(interacties$van[i]); m <- zoek(interacties$moderator[i]); z <- zoek(interacties$naar[i])
      # vertrekpunt van de vork: halfweg tussen beide variabelen, iets richting Y
      bx <- (a$x + m$x) / 2; by <- (a$y + m$y) / 2
      knoop <- data.frame(x = bx + 0.45 * (z$x - bx), y = by)
      for (v in list(a, m)) {
        # vertrek aan de rechterrand van het vak, iets naar de knoop toe (los van de directe pijl)
        begin <- c(v$x + b + 0.08, v$y + sign(knoop$y - v$y) * h * 0.6)
        p <- p + annotate("segment", x = begin[1], y = begin[2], xend = knoop$x, yend = knoop$y, linewidth = 0.5)
      }
      eind <- rand(z, knoop)
      p <- p + annotate(
        "segment", x = knoop$x, y = knoop$y, xend = eind[1], yend = eind[2],
        arrow = arrow(length = unit(0.2, "cm"), type = "closed"), linewidth = 0.5
      )
    }
  }
  rx <- range(variabelen$x) + c(-b - 0.3, b + 0.3)
  ry <- range(variabelen$y) + c(-h - 0.5, h + 0.2)
  p + coord_fixed(xlim = rx, ylim = ry) + theme_void()
}
