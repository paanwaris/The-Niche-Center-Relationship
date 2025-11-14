# --- 1. Load Libraries ---
# This script loads all necessary R packages for the analysis.

# --- Core Data Manipulation & Spatial ---
library(tidyverse) # A suite of packages for data manipulation and visualization
library(tidyterra) # A terra visualization
library(terra)     # Modern package for handling raster and vector spatial data
library(sf)        # Modern package for handling vector spatial data (features)
library(here)      # For robust, project-aware file paths

# --- Niche & Species Distribution Modeling ---
library(usdm)      # Tools for uncertainty analysis in SDMs (e.g., VIF)

# --- Visualization ---
library(plotly)         # For creating interactive 3D plots
library(RColorBrewer)   # Provides color palettes for plotting
library(ggpmisc)        # Extends ggplot2 with tools for adding stats to plots
library(maps)           # Basic map datasets
library(rnaturalearth)  # Higher-quality map datasets
library(patchwork)      # For combining ggplot objects

# --- Utility & Other ---
library(geodata)   # For downloading climate and other geographic data
library(lubridate) # For easier handling of dates and times
library(webshot2)  # For saving interactive plots as static images
library(htmlwidgets)
library(magick)    # For image processing (e.g., setting DPI)