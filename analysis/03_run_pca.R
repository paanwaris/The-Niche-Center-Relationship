# --- 3. Define Study Area and Prepare Environmental Data (PCA) ---

cat("Defining study area and running PCA...\n")

# Load the processed occurrence data
peromyscus_vec <- readRDS(here("outputs", "derived_data", "peromyscus_vec.rds"))

# --- 3a: Define the Study Area ---
peromyscus_buffer <- buffer(peromyscus_vec, width = 200000)
peromyscus_buffer <- aggregate(peromyscus_buffer)

peromyscus_map <- ggplot() +
  geom_spatvector(data = peromyscus_vec, size = 1) +
  geom_spatvector(data = peromyscus_buffer, fill = NA, color = "red") +
  theme_classic(base_family = "serif", base_size = 18)

ggsave(here("outputs", "figures", "peromyscus_map.png"), 
       plot = peromyscus_map, 
       dpi = 300, width = 6, height = 5, units = "in")

# --- 3b: Download and Process Bioclimatic Data ---
# bioclim_full <- worldclim_global(path = tempdir(), res = 0.5, var = "bio")
# bioclim_full <- bioclim_full[[c(1:7, 10:17)]] # Select desired layers

# Crop and mask the global raster layers
# bioclim_cropped <- terra::crop(bioclim_full, peromyscus_buffer, mask = TRUE)

# --- 3c: Perform Principal Component Analysis (PCA) ---
# OPTION 1: Run the PCA (can be slow)
# pca <- prcomp(bioclim_cropped, scale. = TRUE, center = TRUE)
# pca_raster <- predict(bioclim_cropped, pca, index = 1:3)

# OPTION 2: Download the pre-computed PCA raster (faster)
# This ensures 100% reproducibility of the exact raster used in the analysis
download.file("https://zenodo.org/records/17595578/files/PCA.tiff?download=1",
              destfile = here("outputs", "derived_data", "PCA.tif"), mode = "wb")
pca_raster <- rast(here("outputs", "derived_data", "PCA.tif"))

# Standardize names and save
names(pca_raster) <- paste0("PC", 1:3)
pca_map <- ggplot() +
  geom_spatraster(data = pca_raster) +
  facet_wrap(~lyr) +
  scale_fill_viridis_c(na.value = "transparent") +
  theme_classic(base_family = "serif", base_size = 20)

ggsave(here("outputs", "figures", "pca_map.png"), 
       plot = pca_map, 
       dpi = 300, width = 14, height = 10, units = "in")

# --- 3d: Extract PC Values for Occurrence Points ---
bioclim_values <- terra::extract(pca_raster, peromyscus_vec)[, -1] # Drop the ID column

# Combine the original occurrence data with the extracted PC values
full_data <- cbind(as.data.frame(peromyscus_vec), bioclim_values) %>%
  na.omit()

# Save the key outputs
saveRDS(pca_raster, here("outputs", "derived_data", "pca_raster.rds"))
saveRDS(full_data, here("outputs", "derived_data", "full_data_with_pcs.rds"))

cat("PCA complete. Rasters and extracted data saved.\n")