function [rays_x, theta_x, rays_y, theta_y, intensity_R, intensity_G, intensity_B] = img2raysv3( ...
    img, x, y, delta_z, m, lens_x, lens_y ...
)

%% Basic geometry setup
img_R = img(:, :, 1);
img_G = img(:, :, 2);
img_B = img(:, :, 3);

[H, W] = size(img_R);
pixel_width  = (x(2) - x(1)) / W;
pixel_height = (y(2) - y(1)) / H;

% coordinates for pixel centers
[x_idx, y_idx] = meshgrid(1:W, 1:H);
x_center = x(1) + (x_idx - 0.5) * pixel_width;
y_center = y(1) + (y_idx - 0.5) * pixel_height;

% flatten and mask zero pixels
x_center = x_center(:);
y_center = y_center(:);

intensity_R_vals = img_R(:);
intensity_G_vals = img_G(:);
intensity_B_vals = img_B(:);

nonzero_mask = (intensity_R_vals > 0) | (intensity_G_vals > 0) | (intensity_B_vals > 0);
x_center = x_center(nonzero_mask);
y_center = y_center(nonzero_mask);
intensity_R_vals = intensity_R_vals(nonzero_mask);
intensity_G_vals = intensity_G_vals(nonzero_mask);
intensity_B_vals = intensity_B_vals(nonzero_mask);

n_pix = numel(x_center);

%% Sampled lens positions and object positions (vectorized)
% For each pixel, generate m random samples
sampled_L_x = lens_x(1) + (lens_x(2) - lens_x(1)) * rand(n_pix, m);
sampled_L_y = lens_y(1) + (lens_y(2) - lens_y(1)) * rand(n_pix, m);

% Random jitter within pixel area for object positions
sampled_Obj_x = x_center + (rand(n_pix, m) - 0.5) * pixel_width;
sampled_Obj_y = y_center + (rand(n_pix, m) - 0.5) * pixel_height;

%% Compute angles
theta_x = atan((sampled_L_x - sampled_Obj_x) / delta_z);
theta_y = atan((sampled_L_y - sampled_Obj_y) / delta_z);

%% Flatten everything into 1D arrays
rays_x = single(sampled_L_x(:).');
rays_y = single(sampled_L_y(:).');
theta_x = single(theta_x(:).');
theta_y = single(theta_y(:).');

intensity_R = repmat(intensity_R_vals(:), 1, m);
intensity_G = repmat(intensity_G_vals(:), 1, m);
intensity_B = repmat(intensity_B_vals(:), 1, m);

intensity_R = single(intensity_R(:).');
intensity_G = single(intensity_G(:).');
intensity_B = single(intensity_B(:).');

end