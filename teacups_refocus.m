clear;
close all;

N = 25;

interval = 0.005;
coords_x = (-12:12) * interval; 
coords_y = zeros(size(coords_x)); % y always 0

coords = [coords_x(:), coords_y(:)];

p_set = 5;
f = 0.0057;
q = 1 / (1/f - 1/p_set);
sensor_width = 0.0049/2;


%% Read photos

photos = cell(N, 1);
for i = 1:N
    photos{i} = imread("./Results/Photo" + (i) + ".jpg");
end


%% Retrieve rays
m = 30;
counter = 1;
[H, W, ~] = size(photos{1});
num_pix = H * W;

rays = zeros(4, num_pix * N * m, 'single');
R_I  = zeros(1, num_pix * N * m, 'single');
G_I  = zeros(1, num_pix * N * m, 'single');
B_I  = zeros(1, num_pix * N * m, 'single');

for i = 1:N
    x_range = [coords(i, 1)-sensor_width/2 coords(i, 1)+sensor_width/2];
    y_range = [coords(i, 2)-sensor_width/2 coords(i, 2)+sensor_width/2];
    lens_x = [coords(i, 1) coords(i, 1)];
    lens_y = [coords(i, 2) coords(i, 2)];

    [ray_x, theta_x, ray_y, theta_y, R_I_i, G_I_i, B_I_i] = img2raysv3( ...
        photos{i}, x_range, y_range, -q, m, lens_x, lens_y ...
    );

    n_rays = numel(ray_x);  % actual rays
    rays(:, counter:counter+n_rays-1) = [ray_x; theta_x; ray_y; theta_y];
    R_I(:, counter:counter+n_rays-1)  = R_I_i;
    G_I(:, counter:counter+n_rays-1)  = G_I_i;
    B_I(:, counter:counter+n_rays-1)  = B_I_i;
    counter = counter + n_rays;
end

rays = rays(:, 1:counter-1);
R_I  = R_I(:, 1:counter-1);
G_I  = G_I(:, 1:counter-1);
B_I  = B_I(:, 1:counter-1);


%% Refocus on Frame
p_ref = 2;

Md2 = [1 p_ref; 0 1];
M = single(blkdiag(Md2, Md2));

new_rays = M * rays;

scaling_factor = p_ref / q;
img = rays2imgv3(new_rays(1, :), new_rays(3, :), ...
                 R_I, G_I, B_I, sensor_width * scaling_factor, 720, 0, 0);



figure, imshow(img)

outputVideo = VideoWriter('Refocus_Sweep_teapot.mp4', 'MPEG-4');
outputVideo.FrameRate = 10; % frames per second
open(outputVideo);

% Define the range of focus distances
p_refs = linspace(1.5, 2.1, 100); 
fprintf("Generating refocus video...\n");
wb = waitbar(0, 'Rendering frames...');

figure;
for k = 1:length(p_refs)
    p_ref = p_refs(k);

    % Propagation matrix
    Md2 = [1 p_ref; 0 1];
    M = single(blkdiag(Md2, Md2));

    new_rays = M * rays;

    scaling_factor = p_ref / q;
    img = rays2imgv3(new_rays(1, :), new_rays(3, :), ...
                     R_I, G_I, B_I, sensor_width * scaling_factor, 1080, 0, 0);

    writeVideo(outputVideo, im2uint8(img));

    if mod(k, 5) == 0 || k == length(p_refs)
        waitbar(k / length(p_refs), wb, ...
        sprintf('Rendering frame %d of %d...', k, length(p_refs)));
    end
end

close(wb);

close(outputVideo);