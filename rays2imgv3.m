function [img] = rays2imgv3(rays_x, rays_y, ...
    R_I, G_I, B_I, width, Npixels, x_center, y_center)

    % Parameters and bounds
    x_min = x_center - width/2;
    x_max = x_center + width/2;
    y_min = y_center - width/2;
    y_max = y_center + width/2;

    % Filter rays within the sensor
    onScreen = (rays_x >= x_min) & (rays_x <= x_max) & ...
               (rays_y >= y_min) & (rays_y <= y_max);

    rays_x = rays_x(onScreen);
    rays_y = rays_y(onScreen);

    R_I = R_I(onScreen);
    G_I = G_I(onScreen);
    B_I = B_I(onScreen);

    % Compute bin indices
    dx = (x_max - x_min) / Npixels;
    dy = (y_max - y_min) / Npixels;

    xbin = single(floor((rays_x - x_min) / dx) + 1);
    ybin = single(floor((rays_y - y_min) / dy) + 1);

    valid = (xbin > 0) & (xbin <= Npixels) & ...
            (ybin > 0) & (ybin <= Npixels);

    xbin = xbin(valid);
    ybin = ybin(valid);
    R_I = R_I(valid);
    G_I = G_I(valid);
    B_I = B_I(valid);

    % Accumulate intensities into pixels
    imgR = accumarray([ybin(:), xbin(:)], R_I(:), single([Npixels, Npixels]), @sum, single(0));
    imgG = accumarray([ybin(:), xbin(:)], G_I(:), single([Npixels, Npixels]), @sum, single(0));
    imgB = accumarray([ybin(:), xbin(:)], B_I(:), single([Npixels, Npixels]), @sum, single(0));

    img = cat(3, imgR, imgG, imgB);
    img = im2uint8(img / (max(img(:)))); 

end
