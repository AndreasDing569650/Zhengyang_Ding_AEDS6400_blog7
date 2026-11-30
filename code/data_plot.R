# ============================================================
# Blog 7 - Interactive Data Visualization with Plotly
# Real GDP per Capita and Urban Population
# ============================================================


# ============================================================
# 0. Load packages
# ============================================================

library(dplyr)
library(ggplot2)
library(plotly)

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

# ============================================================
# 1. Load cleaned data from the repo data folder
# ============================================================

input_path <- file.path(repo_root, "data", "cleaned_data", "world_bank_gdp_urban_country_2000_2024.csv")
raw_url <- "https://raw.githubusercontent.com/AndreasDing569650/Zhengyang_Ding_AEDS6400_blog7/main/data/cleaned_data/world_bank_gdp_urban_country_2000_2024.csv"

world_data <- if (file.exists(input_path)) {
  read.csv(input_path, stringsAsFactors = FALSE)
} else {
  read.csv(raw_url, stringsAsFactors = FALSE)
}

head(world_data)
str(world_data)
summary(world_data)
# ============================================================
# 2. Basic data checks
# ============================================================

# Number of observations
nrow(world_data)

# Number of countries/entities
world_data |>
  distinct(country_code, country) |>
  nrow()

# Year range
range(world_data$year)

# Number of countries by continent
world_data |>
  distinct(country_code, country, continent) |>
  count(continent)

# Check missing values
colSums(is.na(world_data))
# Check duplicated country-year observations
world_data |>
  count(country_code, year) |>
  filter(n > 1)
# ============================================================
# 3. Summary statistics by continent
# ============================================================

continent_summary <- world_data |>
  group_by(continent) |>
  summarise(
    n_countries = n_distinct(country_code),
    mean_gdp = mean(real_gdp_per_capita, na.rm = TRUE),
    mean_urban = mean(urban_population, na.rm = TRUE),
    .groups = "drop"
  )

continent_summary
# ============================================================
# 4. Summary statistics by year
# ============================================================

year_summary <- world_data |>
  group_by(year) |>
  summarise(
    mean_gdp = mean(real_gdp_per_capita, na.rm = TRUE),
    mean_urban = mean(urban_population, na.rm = TRUE),
    .groups = "drop"
  )

year_summary
# ============================================================
# 5. Create log GDP per capita
# ============================================================

world_data <- world_data |>
  mutate(
    log_gdp_per_capita = log10(real_gdp_per_capita)
  )

summary(world_data$log_gdp_per_capita)
# ============================================================
# 6. Static scatterplot for initial inspection
# ============================================================
ggplot(
  world_data |> filter(year == 2024),
  aes(
    x = log_gdp_per_capita,
    y = urban_population,
    color = continent
  )
) +
  geom_point(
    alpha = 0.7,
    size = 2.5
  ) +
  labs(
    title = "Urban Population and Real GDP per Capita, 2024",
    x = "Real GDP per Capita (log scale)",
    y = "Urban Population (%)",
    color = "Continent"
  ) +
  theme_minimal()
# ============================================================
# 7. Calculate correlation for each year
# ============================================================

year_correlation <- world_data |>
  group_by(year) |>
  summarise(
    correlation = cor(
      log_gdp_per_capita,
      urban_population,
      use = "complete.obs"
    ),
    .groups = "drop"
  )

year_correlation
# ============================================================
# 8. Correlation over time
# ============================================================

ggplot(
  year_correlation,
  aes(
    x = year,
    y = correlation
  )
) +
  geom_line(
    linewidth = 1
  ) +
  geom_point(
    size = 2
  ) +
  geom_hline(
    yintercept = 0,
    linetype = "dashed"
  ) +
  labs(
    title = "Correlation Between GDP per Capita and Urban Population",
    x = "Year",
    y = "Correlation"
  ) +
  theme_minimal()
# ============================================================
# 9. Prepare data for Plotly
# ============================================================

plot_data <- world_data |>
  filter(
    !is.na(log_gdp_per_capita),
    !is.na(urban_population),
    !is.na(continent)
  ) |>
  arrange(year, continent, country)
# ============================================================
# 10. Interactive Plotly scatterplot
# ============================================================

p <- plot_ly(
  data = plot_data,
  x = ~log_gdp_per_capita,
  y = ~urban_population,
  frame = ~year,
  color = ~continent,
  colors = "Set2",
  type = "scatter",
  mode = "markers",
  marker = list(
    size = 9,
    opacity = 0.75
  ),
  text = ~paste(
    "<b>", country, "</b>",
    "<br>Year: ", year,
    "<br>Real GDP per capita: $",
    format(round(real_gdp_per_capita, 0), big.mark = ","),
    "<br>Urban population: ",
    round(urban_population, 1), "%",
    "<br>Continent: ", continent
  ),
  hoverinfo = "text"
) |>
  layout(
    title = list(
      text = "Urban Population and Real GDP per Capita"
    ),
    xaxis = list(
      title = "Real GDP per Capita (log scale)"
    ),
    yaxis = list(
      title = "Urban Population (%)",
      range = c(0, 100)
    ),
    legend = list(
      title = list(
        text = "Continent"
      )
    )
  ) |>
  animation_opts(
    frame = 1000,
    transition = 500,
    redraw = FALSE
  ) |>
  animation_slider(
    currentvalue = list(
      prefix = "Year: "
    )
  ) |>
  animation_button(
    x = 1,
    xanchor = "right",
    y = 0,
    yanchor = "top"
  )
p
# ============================================================
# 11. Save interactive visualization inside the repo figure folder
# ============================================================

figure_dir <- file.path(repo_root, "figure")
dir.create(figure_dir, recursive = TRUE, showWarnings = FALSE)

htmlwidgets::saveWidget(
  p,
  file.path(figure_dir, "gdp_urban_interactive.html"),
  selfcontained = TRUE
)
