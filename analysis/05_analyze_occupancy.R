# --- 6. Calculate Temporal Occupancy and Analyze ---

cat("Analyzing occupancy-center relationships...\n")

# Load helper functions
source(here("R", "generate_ellipsoid.R"))

# Load data
pca_raster <- readRDS(here("outputs", "derived_data", "pca_raster.rds"))
ellipsoid_data <- readRDS(here("outputs", "derived_data", "ellipsoid_data.rds"))
genus_centroid <- ellipsoid_data$genus_centroid
all_centroids <- ellipsoid_data$all_centroids

# --- 6a: Calculate Temporal Occupancy Frequency (Genus Level) ---
occur_data <- read_csv(here("data", "Peromyscus_occurrence.csv"))

occur_data$datetime <- as.POSIXct(paste0(occur_data$day,'-',
                                         occur_data$month,'-',
                                         occur_data$year),
                                  format = '%d-%m-%Y')

locs <- occur_data %>%
  dplyr::select(species, decimalLongitude, decimalLatitude, datetime) %>%
  na.omit() %>%
  mutate(
    year = year(datetime),
    month = month(datetime)
  ) %>%
  filter(!is.na(year) & !is.na(month)) %>%
  unite("year_month", year, month, sep = "_", remove = FALSE)

min_date <- min(locs$datetime, na.rm = TRUE)
max_date <- max(locs$datetime, na.rm = TRUE)
total_survey_months <- interval(min_date, max_date) %/% months(1) + 1

grid_resolution <- res(pca_raster)[1]
locs_with_grid <- locs %>%
  mutate(
    grid_lon = floor(decimalLongitude / grid_resolution) * grid_resolution,
    grid_lat = floor(decimalLatitude / grid_resolution) * grid_resolution
  )

monthly_occupancy_freq_grid <- locs_with_grid %>%
  group_by(grid_lon, grid_lat) %>%
  summarise(
    n_unique_months = n_distinct(year_month, na.rm = TRUE),
    monthly_occupancy_frequency = n_unique_months / total_survey_months,
    mean_lon = mean(decimalLongitude),
    mean_lat = mean(decimalLatitude),
    .groups = 'drop'
  )

# --- 6b: Test Genus Niche-Occupancy ---
occupancy_grid_coords <- monthly_occupancy_freq_grid %>%
  dplyr::select(mean_lon, mean_lat)
occupancy_pca_values <- terra::extract(pca_raster, occupancy_grid_coords)[, -1]
occupancy_grid_pca <- cbind(monthly_occupancy_freq_grid, occupancy_pca_values) %>%
  na.omit()

occupancy_grid_pca$dist_to_genus_centroid <- apply(
  occupancy_grid_pca[, c("PC1", "PC2", "PC3")], 1,
  function(grid_coords) euc_dist(grid_coords, genus_centroid)
)

# Save for plotting
saveRDS(occupancy_grid_pca, here("outputs", "derived_data", "occupancy_genus_with_dist.rds"))

# --- 6c: Calculate Occupancy PER SPECIES ---
sp_occupancy_grid <- locs_with_grid %>%
  group_by(grid_lon, grid_lat, species) %>%
  summarise(
    n_unique_months = n_distinct(year_month, na.rm = TRUE),
    monthly_occupancy_frequency = n_unique_months / total_survey_months,
    .groups = 'drop'
  )

sp_occupancy_coords <- sp_occupancy_grid %>% dplyr::select(grid_lon, grid_lat)
sp_pca_values <- terra::extract(pca_raster, sp_occupancy_coords)[, -1]
sp_occupancy_with_pcs <- cbind(sp_occupancy_grid, sp_pca_values)

analysis_df <- sp_occupancy_with_pcs %>%
  left_join(all_centroids, by = "species", suffix = c("_grid", "_centroid")) %>%
  na.omit()

# --- 6d: Test Species Niche-Occupancy ---
analysis_df <- analysis_df %>%
  rowwise() %>%
  mutate(
    distance_to_species_centroid = euc_dist(
      p1 = c(PC1_grid, PC2_grid, PC3_grid),
      p2 = c(PC1_centroid, PC2_centroid, PC3_centroid)
    )
  ) %>%
  ungroup()

# Filter for species with enough data points
analysis_df_filtered <- analysis_df %>%
  group_by(species) %>%
  filter(n() >= 30) %>%
  ungroup()

# --- Step 10d: Create the Faceted Plot ---
plot_faceted_species <- ggplot(analysis_df_filtered, 
                               aes(x = distance_to_species_centroid, 
                                   y = monthly_occupancy_frequency)) +
  geom_point(size = 2, alpha = 0.4) +
  stat_poly_line(formula = y ~ log(x), 
                 se = TRUE, 
                 alpha = 0.2) +
  stat_poly_eq(aes(label = paste("atop(", after_stat(eq.label),
                                 ",", after_stat(p.value.label), ")")), 
               formula = y ~ log(x),
               label.y = "top",
               label.x = "right",
               size = 6, 
               parse = TRUE,
               family = "serif") +
  # Create one plot panel for each species
  facet_wrap(~ species, scales = "free", ncol = 3) +
  labs(
    x = "Distance to Niche Centroid",
    y = "Occupancy Frequency Index"
  )  +
  theme_classic(base_family = "serif", base_size = 28) +
  theme(
    plot.title = element_text(face = "bold", hjust = 0.5),
    axis.title = element_text(),
    strip.text = element_text(face = "italic", size = 26))

ggsave(here("outputs", "figures", "faceted_species.png"), 
       plot = plot_faceted_species, 
       dpi = 300, width = 17, height = 26, units = "in")

# Save for plotting
saveRDS(analysis_df_filtered, here("outputs", "derived_data", "occupancy_species_with_dist.rds"))
saveRDS(monthly_occupancy_freq_grid, here("outputs", "derived_data", "monthly_occupancy_map_data.rds"))


cat("Occupancy analysis complete.\n")