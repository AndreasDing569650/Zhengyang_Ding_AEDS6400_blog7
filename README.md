# Urbanization and Real GDP per Capita: World Bank Data Visualization
## Project Overview

This project examines the relationship between urban population share and real GDP per capita across countries from 2000 to 2024 using World Bank indicators. The analysis is designed to show how countries move through the urbanization–income space over time and how that relationship changes across regions.

The repository follows a simple reproducible workflow:
1. Download world development data from the World Bank API.
2. Clean the raw indicators and remove non-country aggregate entities.
3. Add continent labels and prepare the country-year dataset.
4. Explore the relationship with summary statistics and visual diagnostics.
5. Build an interactive Plotly visualization to animate the country-level relationship over time.

This project is implemented in R and is structured as a small data analysis pipeline for exploratory data visualization.
## Data

The raw World Bank series are pulled from the World Bank API in `data/raw_data/`:

- `world_bank_gdp_urban_2000_2024.csv`

This file contains combined country-year records for the original World Bank indicators:

- `country_code` (country ISO code)
- `country` (country name)
- `year` (calendar year)
- `real_gdp_per_capita` (derived from World Bank series `NY.GDP.PCAP.KD`)
- `urban_population` (derived from World Bank series `SP.URB.TOTL.IN.ZS`)
The original World Bank variable names used in the download and merge step are:

- `NY.GDP.PCAP.KD` — Real GDP per capita (constant 2015 US$)
- `SP.URB.TOTL.IN.ZS` — Urban population (% of total population)

The cleaned country-level dataset is stored in `data/cleaned_data/`:

- `world_bank_gdp_urban_country_2000_2024.csv`
This cleaned dataset adds a `continent` field and removes aggregate world-region entries (for example, World Bank regional and income-group totals), so the analysis focuses on actual countries and territories.
## Repository Structure

```text
Zhengyang_Ding_AEDS6400_blog7/
├── .gitignore
├── README.md
├── Zhengyang_Ding_AEDS6400_blog7.Rproj
├── code/
│   ├── data_clean.R
│   ├── data_plot.R
│   └── data_scrape.R
├── data/
│   ├── cleaned_data/
│   │   └── world_bank_gdp_urban_country_2000_2024.csv
│   └── raw_data/
│       └── world_bank_gdp_urban_2000_2024.csv
└── figure/
    └── gdp_urban_interactive.html
```

## Workflow Summary
### 1) Data acquisition — `code/data_scrape.R`

This script downloads two World Bank indicators from the API:

- `NY.GDP.PCAP.KD`: real GDP per capita (constant 2015 US$)
- `SP.URB.TOTL.IN.ZS`: urban population as a percentage of total population

The script:
- requests the 2000-2024 time window,
- extracts the relevant columns from the JSON response,
- merges the GDP and urbanization series by country and year,
- filters incomplete observations,
- saves the raw merged dataset as `data/raw_data/world_bank_gdp_urban_2000_2024.csv`.

This stage is the foundation of the project because it assembles a long-form country-year panel for later exploration.
### 2) Data cleaning and country filtering — `code/data_clean.R`

This script prepares the analysis-ready dataset. It:

- reads the raw merged World Bank file,
- removes aggregate and non-country entities using World Bank country codes,
- checks the remaining country list for consistency,
- assigns each country to a continent using a manually defined code map,
- saves the cleaned data as `data/cleaned_data/world_bank_gdp_urban_country_2000_2024.csv`.
This step reduces noise from aggregate regional series and ensures the subsequent visualization is based on actual country observations.
### 3) Exploratory analysis and interactive visualization — `code/data_plot.R`

This script builds the core analysis and visual output. It:
- loads the cleaned data,
- computes summary statistics by continent and year,
- generates a log-transformed GDP series for more interpretable scatter patterns,
- creates a static exploratory scatterplot,
- evaluates the Pearson correlation between GDP per capita and urbanization over time,
- produces an animated Plotly scatterplot where each frame represents a year,
- saves the final interactive chart to `figure/gdp_urban_interactive.html`.
The final visualization is the main deliverable: a dynamic view showing how countries move through the urbanization-income space over time.
## Reproduction Instructions

The following steps reproduce the project from a fresh copy of the GitHub repository.

### 1. Clone the repository

```bash
git clone https://github.com/AndreasDing569650/Zhengyang_Ding_AEDS6400_blog7.git
```

### 2. Open the R project

Open `Zhengyang_Ding_AEDS6400_blog7.Rproj` in RStudio. This makes the repository the RStudio Project and sets the project root as the working directory.

The R scripts locate the repository root by searching for the `.Rproj` file. They do not rely on a computer-specific absolute path or require the working directory to be set to the `code/` folder.

### 3. Run the scripts in order

Run the following commands in the RStudio Console from the project:

```r
source("code/data_scrape.R")
source("code/data_clean.R")
source("code/data_plot.R")
```

`data_scrape.R` downloads the World Bank indicators and requires an internet connection. The raw and cleaned CSV files are also included in the repository. `data_clean.R` and `data_plot.R` first use the corresponding local CSV file and fall back to the GitHub raw file if that local file is unavailable.

### 4. View the output

- raw dataset: `data/raw_data/world_bank_gdp_urban_2000_2024.csv`
- cleaned dataset: `data/cleaned_data/world_bank_gdp_urban_country_2000_2024.csv`
- interactive figure: `figure/gdp_urban_interactive.html`

Open the HTML file in a browser to explore the animated relationship between GDP per capita and urban population over time.
## Expected Interpretation

The project is designed to examine whether countries with higher real GDP per capita also tend to have larger urban populations. A positive relationship would suggest that economic development and urbanization are closely linked across the global country panel.

By comparing countries within and across continents, the project provides a concise but informative macro-level view of how economic development and urbanization evolve together.
