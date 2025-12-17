clear;
close all;


%% Capture Photos
N = 25;

interval = 0.005;
coords_x = (-12:12) * interval;
coords_y = zeros(size(coords_x)); % y always 0
coords = [coords_x(:), coords_y(:)];

disp("Start Taking Photos...");
photos = cell(N, 1);

tic
h = waitbar(0, 'Capturing photos...');

for i = 1:N
    % Capture photo
    photos{i} = iCamera("teacups", "wide", coords(i,1), coords(i,2));

    % Update progress bar
    waitbar(i/N, h, sprintf('Capturing photo %d of %d...', i, N));

    % Print status to command window
    fprintf("Photo %2d (x = %+0.3f, y = %+0.3f) done\n", ...
            i, coords(i,1), coords(i,2));
end
toc

close(h)


for i = 1:N
    imwrite(photos{i}, "./Results/Photo" + i + ".jpg");
end


