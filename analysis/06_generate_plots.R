# --- 7. Generate All Final Figures ---

cat("Generating all plots...\n")

# Create output directories
dir.create(here("outputs", "figures"), showWarnings = FALSE, recursive = TRUE)
dir.create(here("outputs", "html_plots"), showWarnings = FALSE, recursive = TRUE)

# --- 7a: Load All Processed Data for Plotting ---
full_data <- readRDS(here("outputs", "derived_data", "full_data_with_pcs.rds"))
ellipsoid_data <- readRDS(here("outputs", "derived_data", "ellipsoid_data.rds"))
occupancy_grid_pca <- readRDS(here("outputs", "derived_data", "occupancy_genus_with_dist.rds"))
analysis_df_filtered <- readRDS(here("outputs", "derived_data", "occupancy_species_with_dist.rds"))
monthly_occupancy_freq_grid <- readRDS(here("outputs", "derived_data", "monthly_occupancy_map_data.rds"))

# Unpack ellipsoid data
genus_centroid <- ellipsoid_data$genus_centroid
genus_ellipsoid <- ellipsoid_data$genus_ellipsoid
all_centroids <- ellipsoid_data$all_centroids
ellipsoid_list <- ellipsoid_data$ellipsoid_list

# --- 7b: Helper function for saving 3D plots ---
save_plotly_image <- function(p, file_name_base) {
  
  html_path <- here("outputs", "html_plots", paste0(file_name_base, ".html"))
  png_path <- here("outputs", "figures", paste0(file_name_base, ".png"))
  png_300_path <- here("outputs", "figures", paste0(file_name_base, "_300dpi.png"))
  
  # Save widget
  saveWidget(p, html_path)
  
  # Save webshot
  webshot2::webshot(
    html_path,
    png_path,
    vwidth = 2400, # High resolution
    vheight = 2000
  )
  
  # Set DPI
  img <- image_read(png_path)
  image_write(
    img,
    path = png_300_path,
    density = "300x300"
  )
  
  cat("Saved", png_300_path, "\n")
}

# --- 7c: Create Color Palette ---
get_palette <- colorRampPalette(brewer.pal(12, "Paired"))
num_species <- length(ellipsoid_list)
species_colors <- get_palette(num_species)
color_map <- setNames(species_colors, names(ellipsoid_list))

# --- 7d: Plot 3 - Occupancy Frequency Map ---
world_map <- map_data("world")
monthly_occupancy_map <- ggplot() +
  geom_polygon(data = world_map,
               aes(x = long, y = lat, group = group),
               fill = "gray90", color = "white") +
  geom_tile(data = monthly_occupancy_freq_grid,
            aes(x = grid_lon, y = grid_lat,
                fill = monthly_occupancy_frequency),
            width = 0.5, height = 0.5, alpha = 0.9) +
  scale_fill_viridis_c(name = "Monthly\nOccupancy\nFrequency",
                       option = "plasma", labels = scales::percent) +
  coord_fixed(xlim = range(monthly_occupancy_freq_grid$mean_lon) + c(-2, 2),
              ylim = range(monthly_occupancy_freq_grid$mean_lat) + c(-2, 2)) +
  labs(title = expression("Occupancy Frequency of"~italic("Peromyscus")~Genus), x = "Longitude", y = "Latitude") +
  theme_classic(base_family = "serif", base_size = 20)

ggsave(here("outputs", "figures", "occupancy_map.png"),
       plot = monthly_occupancy_map, dpi = 300, width = 10, height = 8, units = "in")

# --- 7e: Plot 4 - Genus Occupancy vs. Distance ---
# Use atop() for cleaner two-line equation labels
plot_occupancy_genus <- ggplot(occupancy_grid_pca,
                               aes(x = dist_to_genus_centroid,
                                   y = monthly_occupancy_frequency)) +
  geom_point(size = 2.5, alpha = 0.5) +
  stat_poly_line(formula = y ~ log(x), alpha = 0.2) +
  stat_poly_eq(aes(label = paste("atop(", after_stat(eq.label),
                                 ",", after_stat(p.value.label), ")")),
               formula = y ~ log(x), label.y = "top", label.x = "right",
               size = 5.5, parse = TRUE, family = "serif") +
  labs(
    x = "Distance to Genus Niche Centroid",
    y = "Occupancy Frequency Index"
  ) +
  theme_classic(base_family = "serif", base_size = 22)

ggsave(here("outputs", "figures", "occupancy_genus.png"),
       plot = plot_occupancy_genus, dpi = 300, width = 10, height = 6, units = "in")


# --- 7f: Plot 5 - 3D Niche with Occupancy ---
fig_occ <- plot_ly() %>%
  add_trace( # Layer 1: All occurrences
    data = full_data, x = ~PC1, y = ~PC2, z = ~PC3,
    type = 'scatter3d', mode = 'markers',
    marker = list(size = 2, color = 'grey'), opacity = 0.8,
    name = 'All Occurrences'
  ) %>%
  add_trace( # Layer 2: Genus ellipsoid
    data = genus_ellipsoid, x = ~PC1, y = ~PC2, z = ~PC3,
    type = 'scatter3d', mode = 'lines',
    line = list(width = 5, color = "darkblue", shape = "spline"),
    connectgaps = TRUE, opacity = 0.3, name = 'Genus Niche (<i>Peromyscus</i>)'
  )

for (sp in names(ellipsoid_list)) { # Layer 3: Species ellipsoids
  fig_occ <- fig_occ %>% add_trace(
    data = ellipsoid_list[[sp]], x = ~PC1, y = ~PC2, z = ~PC3,
    type = 'scatter3d', mode = 'lines',
    line = list(size = 1, color = color_map[[sp]], shape = "spline"),
    opacity = 0.3, name = paste("<i>", sp, "</i>"), showlegend = TRUE
  )
}

fig_occ <- fig_occ %>%
  add_trace( # Layer 4: Species centroids
    data = all_centroids, x = ~PC1, y = ~PC2, z = ~PC3,
    type = 'scatter3d', mode = 'markers',
    marker = list(size = 5, color = ~color_map, line = list(color = 'black', width = 5)),
    name = 'Species Centroids', showlegend = TRUE
  ) %>%
  add_trace( # Layer 5: Genus centroid
    x = ~genus_centroid[1], y = ~genus_centroid[2], z = ~genus_centroid[3],
    type = 'scatter3d', mode = 'markers',
    marker = list(size = 10, color = 'black', symbol = 'diamond'),
    name = 'Genus Centroid', showlegend = TRUE
  ) %>%
  add_trace( # Layer 6: Temporal Occupancy
    data = occupancy_grid_pca, x = ~PC1, y = ~PC2, z = ~PC3,
    type = 'scatter3d', mode = 'markers',
    marker = list(size = ~monthly_occupancy_frequency*800, # Scale size
                  color = 'red', opacity = 0.8),
    name = 'Occupancy Frequency Index', showlegend = TRUE
  ) %>%
  layout( # Customize layout
    scene = list(
      xaxis = list(title = list(text = "PC1", font = list(size = 26))),
      yaxis = list(title = list(text = "PC2", font = list(size = 26))),
      zaxis = list(title = list(text = "PC3", font = list(size = 26)))
    ),
    legend = list(title = list(text = '<b>Legend</b>'), font = list(size = 36),
                  itemsizing = 'constant', itemwidth = 50),
    font = list(family = "Times New Roman", size = 20)
  )

# Save the occupancy plot
save_plotly_image(fig_occ, "OFI_3D")


# --- 7g: Plot 6 - Species Occupancy Grid ---
# This section creates the 2x2 grid (A, B, C, D)

# Define the target species and genus plot
target_species_list <- c("Peromyscus leucopus", "Peromyscus keeni")
letters <- c("(A)", "(B)")

# Helper function to create a single species plot
fn_create_species_plot <- function(sp_name, letter) {
  plot_data <- analysis_df_filtered %>%
    filter(species == sp_name)
  
  p <- ggplot(plot_data,
              aes(x = distance_to_species_centroid,
                  y = monthly_occupancy_frequency)) +
    geom_point(size = 2, alpha = 0.4) +
    stat_poly_line(formula = y ~ log(x), se = TRUE, alpha = 0.2) +
    stat_poly_eq(aes(label = paste("atop(", after_stat(eq.label),
                                   ",", after_stat(p.value.label), ")")),
                 formula = y ~ log(x), label.y = "top", label.x = "right",
                 size = 5.5, parse = TRUE, family = "serif") +
    ggtitle(bquote(.(letter) ~ italic(.(sp_name)))) +
    theme_classic(base_family = "serif", base_size = 22) +
    theme(
      axis.title.x = element_blank(),
      axis.title.y = element_blank(),
      plot.title = element_text(size = 24)
    )
  return(p)
}

# Use mapply to create the list of species plots
list_of_species_plots <- mapply(
  FUN = fn_create_species_plot,
  sp_name = target_species_list,
  letter = letters,
  SIMPLIFY = FALSE
)

# Modify the genus plot to fit the grid
plot_genus_for_grid <- plot_occupancy_genus +
  ggtitle(expression("(C)"~italic("Peromyscus") ~ Genus)) +
  theme_classic(base_family = "serif", base_size = 22) +
  theme(
    axis.title.x = element_blank(),
    axis.title.y = element_blank(),
    plot.title = element_text(size = 24)
  )

# Combine plots into a 2x2 grid
all_3_plots <- c(list_of_species_plots, list(plot_genus_for_grid))
grid_of_plots <- wrap_plots(all_3_plots, ncol = 3)

# Save the final grid
ggsave(here("outputs", "figures", "Niche_center_relationship.grid.png"),
       plot = grid_of_plots,
       width = 16, height = 8, dpi = 300)

cat("All plots generated and saved successfully.\n")