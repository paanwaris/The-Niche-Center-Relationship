# --- 4. Construct Environmental Niche Ellipsoids ---

cat("Calculating niche ellipsoids...\n")

# Load helper functions
source(here("R", "generate_ellipsoid.R"))

# Load data
full_data <- readRDS(here("outputs", "derived_data", "full_data_with_pcs.rds"))

# --- 4a: Genus-level "Fundamental Niche" Ellipsoid ---
genus_pcs <- full_data %>% dplyr::select(PC1, PC2, PC3)
genus_centroid <- colMeans(genus_pcs)
genus_cov <- cov(genus_pcs)
genus_ellipsoid <- generate_ellipsoid(genus_centroid, genus_cov)
colnames(genus_ellipsoid) <- c("PC1", "PC2", "PC3")

# --- 4b: Species-specific Ellipsoids ---
species_list <- unique(full_data$species)
ellipsoid_list <- list() # To store ellipsoid points
centroid_list <- list()   # To store species centroids

for (sp in species_list) {
  species_subset <- full_data %>%
    filter(species == sp) %>%
    dplyr::select(PC1, PC2, PC3)
  
  if (nrow(species_subset) > 6) {
    center <- colMeans(species_subset)
    covariance <- cov(species_subset)
    
    centroid_list[[sp]] <- as.data.frame(t(center)) %>%
      mutate(species = sp)
    
    ellipsoid_df <- generate_ellipsoid(center, covariance)
    colnames(ellipsoid_df) <- c("PC1", "PC2", "PC3")
    ellipsoid_list[[sp]] <- ellipsoid_df
  } else {
    cat(paste("Skipping species '", sp, "' (<= 6 points).\n", sep=""))
  }
}

# Combine the list of individual centroids into a single data frame
all_centroids <- bind_rows(centroid_list)

# --- 4c: Save Ellipsoid Data ---
ellipsoid_data <- list(
  genus_centroid = genus_centroid,
  genus_ellipsoid = genus_ellipsoid,
  all_centroids = all_centroids,
  ellipsoid_list = ellipsoid_list
)
saveRDS(ellipsoid_data, here("outputs", "derived_data", "ellipsoid_data.rds"))

cat("Ellipsoids calculated and saved.\n")