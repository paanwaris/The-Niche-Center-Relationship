# --- 3D Ellipsoid Generation Function ---
# This function calculates the 3D coordinates of an ellipsoid surface
# based on a centroid (mean) and a covariance matrix.
generate_ellipsoid <- function(center,
                               covariance,
                               confidence_level = 0.95,
                               n_points = 1000) {
  
  df <- length(center) # Degrees of freedom (2 for 2D, 3 for 3D)
  
  if (df < 2 || df > 3) {
    stop("This function only supports 2D or 3D ellipsoids (length of center must be 2 or 3).")
  }
  
  if (!all(dim(covariance) == c(df, df))) {
    stop("Dimensions of 'covariance' matrix must match the length of 'center'.")
  }
  
  # Chi-squared quantile defines the radius/size of the ellipsoid
  chi_sq_quantile <- qchisq(confidence_level, df)
  
  # Eigen decomposition finds the orientation and length of the ellipsoid axes
  eig <- eigen(covariance)
  eigenvalues <- eig$values
  eigenvectors <- eig$vectors
  
  # Scale a unit sphere/circle to the shape of the ellipsoid
  scaling_factors <- sqrt(chi_sq_quantile * eigenvalues)
  
  # --- Point Generation ---
  if (df == 2) {
    # 2D (Circle)
    n_seg <- n_points
    u <- seq(0, 2 * pi, length.out = n_seg)
    unit_points <- cbind(cos(u), sin(u))
    colnames(unit_points) <- c("x", "y")
    
  } else if (df == 3) {
    # 3D (Sphere) - Use outer() for efficient grid generation
    n_seg <- round(sqrt(n_points))
    u <- seq(0, 2 * pi, length.out = n_seg)
    v <- seq(0, pi, length.out = n_seg)
    
    # Create 3D points using matrix operations
    # %o% is the outer product operator
    x <- cos(u) %o% sin(v)
    y <- sin(u) %o% sin(v)
    z <- rep(1, n_seg) %o% cos(v) # z only depends on v
    
    # Combine into an (n_seg^2) x 3 matrix
    unit_points <- cbind(as.vector(x), as.vector(y), as.vector(z))
    colnames(unit_points) <- c("x", "y", "z")
  }
  
  # --- Transformation ---
  # Apply scaling, rotation, and translation
  ellipsoid_points <- unit_points %*% diag(scaling_factors) %*% t(eigenvectors)
  
  # Use sweep() to add the center vector to each row
  ellipsoid_points <- sweep(ellipsoid_points, 2, center, "+")
  
  return(as.data.frame(ellipsoid_points))
}


# --- 3D Euclidean Distance Function ---
euc_dist <- function(p1, p2) {
  sqrt(sum((p1 - p2)^2))
}