# --- 2. Load and Prepare Occurrence Data ---
# Loads Peromyscus occurrence records, removes duplicates, and
# converts to a spatial vector object.

cat("Loading and processing occurrence data...\n")

# Read the occurrence data from a CSV file
# The 'distinct' function removes duplicate rows based on longitude and latitude
peromyscus_occ <- read_csv(here("data", "Peromyscus_occurrence.csv")) %>%
  distinct(decimalLongitude, decimalLatitude, .keep_all = TRUE)

# Convert the data frame into a SpatVector object (from the 'terra' package)
peromyscus_vec <- vect(peromyscus_occ,
                       geom = c("decimalLongitude", "decimalLatitude"),
                       crs = "epsg:4326", # Set the CRS to WGS84
                       keepgeom = FALSE)

# Create output directory if it doesn't exist
dir.create(here("outputs", "derived_data"), showWarnings = FALSE, recursive = TRUE)

# Save the processed spatial vector for later use
saveRDS(peromyscus_vec, here("outputs", "derived_data", "peromyscus_vec.rds"))

cat("Occurrence data processed and saved.\n")
