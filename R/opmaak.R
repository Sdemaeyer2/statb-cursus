# Lange outputregels afbreken, zodat ze in de pdf binnen de marge blijven.
local({
  hook_output <- knitr::knit_hooks$get("output")
  knitr::knit_hooks$set(output = function(x, options) {
    regels <- unlist(strsplit(x, "\n"))
    regels <- unlist(lapply(regels, function(r) if (nchar(r) > 78) strwrap(r, 78, exdent = 2) else r))
    hook_output(paste0(paste(regels, collapse = "\n"), "\n"), options)
  })
})
