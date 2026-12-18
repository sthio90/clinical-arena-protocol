# Clinical AI Arena: runs the whole analysis and renders the reports.
# Run from the project folder: open clinical-ai-arena.Rproj, then
#   source("code/run_all.R")
# Use this, not the Knit button: Knit writes the report next to the .Rmd, in
# code/. Here the reports go to html_dir (config.R) and the knitting leftovers
# to a temporary folder, so nothing but code is ever in code/.
# Testing on simulated data, from the project folder in a terminal:
#   Rscript code/00_simulate_data.R simulated/simulated_analysis_dataset.csv 154
#   Rscript code/run_all.R simulated/simulated_analysis_dataset.csv simulated
# (config.R reads the two arguments and sends everything to simulated/.)

if (!file.exists("code/config.R"))
  stop("Run from the project folder: open clinical-ai-arena.Rproj first.")
source("code/config.R")
dir.create(html_dir, showWarnings = FALSE, recursive = TRUE)
project_dir <- getwd()

# Outside RStudio (Rscript in a terminal) pandoc may not be found; use the
# copy that comes with RStudio if there is one.
rstudio_pandoc <- "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/tools/aarch64"
if (!rmarkdown::pandoc_available() && dir.exists(rstudio_pandoc))
  Sys.setenv(RSTUDIO_PANDOC = rstudio_pandoc)

render_report <- function(rmd_file) {
  rmarkdown::render(rmd_file, output_dir = normalizePath(html_dir),
                    intermediates_dir = tempdir(), knit_root_dir = project_dir,
                    envir = new.env(), quiet = TRUE)
}

render_report("code/01_data_checks.Rmd")
source("code/02_flow_chart.R", local = new.env())
source("code/03_analysis.R", local = new.env())
render_report("code/04_results_tables.Rmd")
message("Done. Outputs in ", output_dir, "/, reports in ", html_dir, "/.")
