library(jsonlite)
library(dplyr)

# ============================================================
# Locate the GitHub repository root
# ============================================================

find_repo_root <- function() {
  project_file <- "Zhengyang_Ding_AEDS6400_blog7.Rproj"

  # Start with the current working directory.
  search_starts <- getwd()

  # Also check the script path when the file is run with Rscript.
  script_arg <- grep(
    "^--file=",
    commandArgs(trailingOnly = FALSE),
    value = TRUE
  )

  if (length(script_arg) > 0) {
    script_file <- sub("^--file=", "", script_arg[[1]])

    if (file.exists(script_file)) {
      search_starts <- c(search_starts, dirname(script_file))
    }
  }

  # Also check the script path when the file is sourced in R/RStudio.
  source_files <- vapply(
    sys.frames(),
    function(frame) {
      source_file <- tryCatch(
        get("ofile", envir = frame, inherits = FALSE),
        error = function(e) ""
      )

      if (length(source_file) == 0 || is.null(source_file)) {
        ""
      } else {
        as.character(source_file[[1]])
      }
    },
    character(1)
  )

  source_files <- source_files[nzchar(source_files)]

  if (length(source_files) > 0) {
    source_file <- tail(source_files, 1)

    if (file.exists(source_file)) {
      search_starts <- c(search_starts, dirname(source_file))
    }
  }

  # Search upward from each available starting directory.
  for (start_dir in unique(search_starts)) {
    current_dir <- normalizePath(
      start_dir,
      winslash = "/",
      mustWork = TRUE
    )

    repeat {
      if (file.exists(file.path(current_dir, project_file))) {
        return(current_dir)
      }

      parent_dir <- dirname(current_dir)

      if (identical(parent_dir, current_dir)) {
        break
      }

      current_dir <- parent_dir
    }
  }

  stop(
    "Cannot locate the project root. ",
    "Open Zhengyang_Ding_AEDS6400_blog7.Rproj in RStudio, ",
    "or run/source this script from its location inside the repository."
  )
}

repo_root <- find_repo_root()

raw_data_dir <- file.path(repo_root, "data", "raw_data")
dir.create(raw_data_dir, recursive = TRUE, showWarnings = FALSE)
# ============================================================
# 1. Download Real GDP per Capita
# ============================================================

gdp_url <- paste0(
  "https://api.worldbank.org/v2/country/all/indicator/",
  "NY.GDP.PCAP.KD",
  "?date=2000:2024",
  "&format=json",
  "&per_page=20000"
)

gdp_raw <- fromJSON(
  gdp_url,
  flatten = TRUE
)

# Check whether the API returned data
str(gdp_raw)

# Extract observations
gdp_data <- gdp_raw[[2]]
# Keep relevant variables
gdp <- gdp_data |>
  transmute(
    country_code = countryiso3code,
    country = country.value,
    year = as.integer(date),
    real_gdp_per_capita = as.numeric(value)
  )
# ============================================================
# 2. Download Urban Population
# ============================================================

urban_url <- paste0(
  "https://api.worldbank.org/v2/country/all/indicator/",
  "SP.URB.TOTL.IN.ZS",
  "?date=2000:2024",
  "&format=json",
  "&per_page=20000"
)

urban_raw <- fromJSON(
  urban_url,
  flatten = TRUE
)

# Check whether the API returned data
str(urban_raw)

# Extract observations
urban_data <- urban_raw[[2]]
# Keep relevant variables
urban <- urban_data |>
  transmute(
    country_code = countryiso3code,
    country = country.value,
    year = as.integer(date),
    urban_population = as.numeric(value)
  )
# ============================================================
# 3. Merge the Two Datasets
# ============================================================

world_data <- gdp |>
  inner_join(
    urban,
    by = c("country_code", "country", "year")
  ) |>
  filter(
    !is.na(real_gdp_per_capita),
    !is.na(urban_population)
  ) |>
  arrange(country, year)
# ============================================================
# 4. Check the Final Dataset
# ============================================================

head(world_data)

str(world_data)

summary(world_data)
# ============================================================
# 5. Save the Cleaned Dataset to the repo data/raw_data folder
# ============================================================

output_path <- file.path(raw_data_dir, "world_bank_gdp_urban_2000_2024.csv")

write.csv(
  world_data,
  output_path,
  row.names = FALSE
)
