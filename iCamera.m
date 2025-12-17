function [photo] = iCamera( ...
    scene, ...
    cameraType, ...
    x_center, ...
    y_center ...
)


%% Generate Rays

switch cameraType
    case "wide"
        sensor_width = 0.0049;
        focal_length = 0.0057;
        R_aperture   = 5.9e-4;
        Npix         = 1080;
    case "ultrawide"
        sensor_width = 0.0085;
        focal_length = 0.0057/2;
        R_aperture   = 3.6e-3;
        Npix         = 2190;
    case "telephoto"
        sensor_width = 0.0049;
        focal_length = 0.0057*2;
        R_aperture   = 13.8e-3;
        Npix         = 1095;
end

lens_x = [x_center - R_aperture, x_center + R_aperture];
lens_y = [y_center - R_aperture, y_center + R_aperture];

switch scene

    case "teacups"
        %% Load Images
        img_white   = imread("./Scene/Teacups/white.png");
        img_texture = imread("./Scene/Teacups/texture.png");
        img_green   = imread("./Scene/Teacups/green.png");
        img_golden  = imread("./Scene/Teacups/golden.png");
        img_ceramic = imread("./Scene/Teacups/ceramic.png");
        img_blue    = imread("./Scene/Teacups/blue.png");

        z_white   = 2;
        z_texture = 1.9;
        z_green   = 1.8;
        z_golden  = 1.7;
        z_ceramic = 1.6;
        z_blue    = 1.5;
        p = 10;

        m = 40; % rays per pixel
        
        x_range_white   = [ 0.075  0.175] + 0.2;      
        x_range_texture = [ 0.025  0.125] + 0.13;
        x_range_green   = [-0.025  0.075] + 0.06;
        x_range_golden  = [-0.075  0.025] - 0.00;
        x_range_ceramic = [-0.125 -0.025] - 0.05;
        x_range_blue    = [-0.175 -0.075] - 0.09;

        y_range_white   = [-0.05 0.05];
        y_range_texture = [-0.05 0.0336];
        y_range_green   = [-0.065 0.035];
        y_range_golden  = [-0.05 0.0338];
        y_range_ceramic = [-0.08 0.03];
        y_range_blue    = [-0.0324 0.03];
        
        [raysx, thetax, raysy, thetay, white_R_intensity,...
            white_G_intensity, white_B_intensity] = img2raysv3( ...
            img_white, x_range_white, y_range_white, ...
            z_white, m, lens_x, lens_y ...
        );
        white_rays = [raysx; thetax; raysy; thetay];
        
        
        [raysx, thetax, raysy, thetay, texture_R_intensity,...
            texture_G_intensity, texture_B_intensity] = img2raysv3( ...
            img_texture, x_range_texture, y_range_texture, ...
            z_texture, m, lens_x, lens_y ...
        );
        texture_rays = [raysx; thetax; raysy; thetay];
        
        
        [raysx, thetax, raysy, thetay, green_R_intensity,...
            green_G_intensity, green_B_intensity] = img2raysv3( ...
            img_green, x_range_green, y_range_green, ...
            z_green, m, lens_x, lens_y ...
        );
        green_rays = [raysx; thetax; raysy; thetay];


        [raysx, thetax, raysy, thetay, golden_R_intensity,...
            golden_G_intensity, golden_B_intensity] = img2raysv3( ...
            img_golden, x_range_golden, y_range_golden, ...
            z_golden, m, lens_x, lens_y ...
        );
        golden_rays = [raysx; thetax; raysy; thetay];


        [raysx, thetax, raysy, thetay, ceramic_R_intensity,...
            ceramic_G_intensity, ceramic_B_intensity] = img2raysv3( ...
            img_ceramic, x_range_ceramic, y_range_ceramic, ...
            z_ceramic, m, lens_x, lens_y ...
        );
        ceramic_rays = [raysx; thetax; raysy; thetay];
        

        [raysx, thetax, raysy, thetay, blue_R_intensity,...
            blue_G_intensity, blue_B_intensity] = img2raysv3( ...
            img_blue, x_range_blue, y_range_blue, ...
            z_blue, m, lens_x, lens_y ...
        );
        blue_rays = [raysx; thetax; raysy; thetay];
        
        rays = cat(2, white_rays, texture_rays, green_rays, ...
                      golden_rays, ceramic_rays, blue_rays);
        
        R_I = cat(2, white_R_intensity, texture_R_intensity, green_R_intensity, ...
                     golden_R_intensity, ceramic_R_intensity, blue_R_intensity);
        G_I = cat(2, white_G_intensity, texture_G_intensity, green_G_intensity, ...
                     golden_G_intensity, ceramic_G_intensity, blue_G_intensity);
        B_I = cat(2, white_B_intensity, texture_B_intensity, green_B_intensity, ...
                     golden_B_intensity, ceramic_B_intensity, blue_B_intensity);
end


%% Take Photo
f = focal_length;

q_sensor = 1/(1/f - 1/p);
Mf   = [1 0; -1/f 1];
Md2  = [1 q_sensor; 0 1];
A    = Md2 * Mf;
Msys = single(blkdiag(A,A));

% Before lens transformation
rays_local_x = rays(1,:) - x_center;
rays_local_y = rays(3,:) - y_center;

rays_local = [rays_local_x; rays(2,:); rays_local_y; rays(4,:)];

% Apply optics
new_rays_local = Msys * rays_local;

% Shift back to world coordinates
new_rays_x = new_rays_local(1,:) + x_center;
new_rays_y = new_rays_local(3,:) + y_center;

photo = rays2imgv3(new_rays_x, new_rays_y, ...
    R_I, G_I, B_I, sensor_width / 2, Npix, x_center, y_center);

photo = rot90(photo, 2);

end