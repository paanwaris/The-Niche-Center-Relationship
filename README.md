
# Supplementary Code for: The Niche Center Relationship in Ecological Niche Modeling

## Prerequisites

This analysis requires R and the packages listed in the `renv.lock`
file. All necessary packages and their versions can be installed by
running:

``` r
# 1. Install renv (if you don't have it)
# install.packages("renv")

# 2. Restore the project environment
renv::restore()
```

## How to Run the Full Analysis

The code is organized into several scripts in the `analysis/` folder.
You can run the entire workflow from start to finish by executing the
code chunk below. This will:

1.  Load all libraries.
2.  Load and prepare occurrence data.
3.  Download environmental data and run the PCA.
4.  Calculate all niche ellipsoids.
5.  Run the occupancy-center analysis.
6.  Generate and save all figures to the `outputs/` folder.

``` r
# Run the entire analysis pipeline
source("analysis/01_load_libraries.R")
source("analysis/02_prep_data.R")
#> Loading and processing occurrence data...
#> Occurrence data processed and saved.
source("analysis/03_run_pca.R")
#> Defining study area and running PCA...
#> PCA complete. Rasters and extracted data saved.
source("analysis/04_calc_ellipsoids.R")
#> Calculating niche ellipsoids...
#> Skipping species 'Peromyscus crinitus' (<= 6 points).
#> Skipping species 'Peromyscus caniceps' (<= 6 points).
#> Skipping species 'Peromyscus polius' (<= 6 points).
#> Skipping species 'Peromyscus gymnotis' (<= 6 points).
#> Skipping species 'Peromyscus ochraventer' (<= 6 points).
#> Skipping species 'Peromyscus nasutus' (<= 6 points).
#> Skipping species 'Peromyscus interparietalis' (<= 6 points).
#> Skipping species 'Peromyscus melanurus' (<= 6 points).
#> Skipping species 'Peromyscus stephani' (<= 6 points).
#> Skipping species 'Peromyscus winkelmanni' (<= 6 points).
#> Skipping species 'Peromyscus hooperi' (<= 6 points).
#> Skipping species 'Peromyscus sejugis' (<= 6 points).
#> Skipping species 'Peromyscus pseudocrinitus' (<= 6 points).
#> Skipping species 'Peromyscus slevini' (<= 6 points).
#> Ellipsoids calculated and saved.
source("analysis/05_analyze_occupancy.R")
#> Analyzing occupancy-center relationships...
#> Occupancy analysis complete.
source("analysis/06_generate_plots.R")
#> Generating all plots...
#> Saved C:/Users/paanw/Documents/GitHub/The-Niche-Center-Relationship/outputs/figures/OFI_3D_300dpi.png
#> All plots generated and saved successfully.
```

## Generated Figures

The code above generates all figures and saves them to the
`outputs/figures/` directory. Below are the primary results.

### *Peromyscus* genus occurence points with the accessible buffer.

<img src="outputs/figures/peromyscus_map.png" width="100%" />

### PCA of Environmental Variables

<img src="outputs/figures/pca_map.png" width="100%" />

### Occupancy Frequency Map

<img src="outputs/figures/occupancy_map.png" width="100%" />

### 3-dimensional ordination of Environmental-space for the genus *Peromyscus*

<img src="outputs/figures/OFI_3D_300dpi.png" width="100%" />

### Niche-Occupancy Relationships (Genus)

<img src="outputs/figures/occupancy_genus.png" width="100%" />

### Niche-Occupancy Relationships (Species)

<img src="outputs/figures/faceted_species.png" width="100%" />
