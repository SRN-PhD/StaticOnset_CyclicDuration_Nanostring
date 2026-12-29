# -----------------------------------------------------------------------------
# renv_setup.R
# Samuel Nightheart | 12/28/2026
# Version-pinned environment setup for the Static Onset and Cyclic Duration
# NanoString Pipeline.
#
# Time it takes to render the .qmd pipeline:
#       ~8 minutes (12/28/2026); 2GB RAM used
#
# Run this setup script ONCE before rendering the qmd file to complete package
# download/initialization. This provides the individual device's environment for 
# scripting in RStudio for reproducibility.

# The single most important package in this project to version-match is BiocManager:
# the R version BioConductor was built for in the pipeline is R 4.5.2.
#
# 'renv' here pins both the Bioconductor release and every package's exact version
# inside the project library (renv/library/) and can help prevent breaks in package
# versions as updates continue.
# -----------------------------------------------------------------------------

# Outside R: install Quarto (https://quarto.org/docs/get-started/) and make sure
#   the Arial font is available to the system (Windows and macOS include it; on
#   Linux install the Microsoft core fonts, e.g. ttf-mscorefonts-installer), since
#   every figure is drawn in Arial.

# 0. Confirm Bioconductor release actually matches your R version.

#   As of this pipeline's last local render: R 4.5.2 ->
#   Bioconductor 3.22
#
#   Confirm against the current matrix at:
#     https://bioconductor.org/about/release-announcements/
#
bioc_version <- "3.22"   # <- update this to match R version

# 1. Create a new project and set the working directory of Rstudio to the repository's
#   scripts/ folder, where the .qmd file is and where quarto rendering runs. 
#   scripts/ is the renv project folder, so the lockfile generated should be located
#   in scripts/renv.lock. The pipeline's "../data" and "../output" paths resolve
#   to the repository root.
#     In RStudio, create a New Project for the renv to lock in the scripts folder:
#       File > New Project > Existing Directory > <repository>/scripts
#     or, in a console: setwd("<repository>/scripts")

# 2. Install renv itself
if (!requireNamespace("renv", quietly = TRUE)) install.packages("renv")

# 3. Initialize the R environment for a project-local library pinned to the matched
#   Bioconductor release. 
renv::init(bioconductor = bioc_version, bare = TRUE)

# 4. Install every package this pipeline actually uses
#   See the `init-environment` chunk near the top of the .qmd pipeline document for the
#   complete list.
#   CRAN packages install first so the Bioconductor packages find their CRAN
#   dependencies already in place.
cran_pkgs <- c(
  # CRAN: data preprocessing, plotting, reporting, clustering, gene sets
  "readr", "dplyr", "tidyr", "stringr", "tibble", "purrr", "rlang",
  "ggplot2", "ggrepel", "patchwork", "gtable", "scales", "png",
  "knitr", "rmarkdown", "pheatmap", "cluster", "dendextend", "systemfonts",
  "msigdbr", "digest", "BiocManager"
)
bioc_pkgs <- c(
  # Bioconductor: linear models, annotation and orthology, PLSDA
  "limma", "org.Mm.eg.db", "org.Rn.eg.db", "AnnotationDbi", "Orthology.eg.db", "mixOmics"
)
# Run each line next, one at a time.
renv::install(cran_pkgs)
renv::install(paste0("bioc::", bioc_pkgs))

# 5. Lock the package versions after installed into the renv.lock file for pipeline rendering.
renv::snapshot(type = "all")

# 6. Sanity check prints the pinned Bioconductor version and should be TRUE for every package.
cat("Bioconductor version:", as.character(BiocManager::version()), "\n")
print(vapply(c(cran_pkgs, bioc_pkgs), requireNamespace, logical(1), quietly = TRUE))

# If a package fails this check (reports FALSE) use:
# remove.packages("[package name]")
# renv::install("[package name]")

# 7. Confirm the NanoString exports are in place (they ship with the private
#   repository; on a fresh machine without them, copy them into these folders):
#     "../data/nSolver 4.0 Normalized/nSolver_PosNegNorm_Mastersheet.csv",
#     "../data/nSolver 4.0 Normalized/nSolver_PosNeg-HKNorm_Mastersheet.csv",
#     "../data/Nanostring Probe and Panel Annotations/221006_Rat_Mouse_CVD-Pathophysiology_Xhyb.csv",
#     "../data/Nanostring Probe and Panel Annotations/ProbeAnnotations_NS_Mm_CVD_v1.0-PLS_Nightheart_1_C11733.csv"
#   Then render from scripts/ in a terminal:
#     quarto render <pipeline file name>.qmd
#   The first render needs internet access once: msigdbr downloads the MSigDB
#   Reactome sets and the pipeline downloads ReactomePathwaysRelation.txt; both
#   are cached under ../output/enrichment/ for later renders.

# -----------------------------------------------------------------------------
# What a fresh clone (or a different machine) does from here on
#
#   # open scripts/ as the RStudio project (or setwd() into scripts/)
#   # renv auto-bootstraps via scripts/.Rprofile
#   renv::restore()   # installs the exact pinned versions from renv.lock
#
# Commit scripts/renv.lock, scripts/.Rprofile, and scripts/renv/activate.R to
# GitHub.
# -----------------------------------------------------------------------------
