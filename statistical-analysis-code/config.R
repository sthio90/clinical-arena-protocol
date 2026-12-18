# Clinical AI Arena: paths for all analysis files.
# Everything runs from the project folder (open clinical-ai-arena.Rproj), so
# output_dir and html_dir are relative to it and work on any machine. Only
# data_path is a full path; change it to the data file on your machine.
data_path  <- "path/to/1_analysis-dataset_with-covariates.csv"  # set to the data file on your machine
output_dir <- "output"         # CSVs, model log, session info
html_dir   <- "results_html"   # rendered reports

# Testing on simulated data (from the project folder, in a terminal):
#   Rscript code/run_all.R simulated/simulated_analysis_dataset.csv simulated
# reads that data file and writes to simulated/output and simulated/results_html.
command_args <- commandArgs(trailingOnly = TRUE)
if (length(command_args) >= 1) data_path <- command_args[1]
if (length(command_args) >= 2) {
  output_dir <- file.path(command_args[2], "output")
  html_dir   <- file.path(command_args[2], "results_html")
}

if (!file.exists(data_path)) stop("Data file not found: ", data_path)
