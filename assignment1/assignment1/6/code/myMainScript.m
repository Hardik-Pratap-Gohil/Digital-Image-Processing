% Read the images
im1 = double(imread('goi1.jpg'));
im2 = double(imread('goi2_downsampled.jpg'));

% Display the images and select 12 corresponding feature points
n = 12;
x1 = zeros(1, n);
y1 = zeros(1, n);
x2 = zeros(1, n);
y2 = zeros(1, n);

for i = 1:n
    figure(1); imshow(im1 / 255);
    [x1(i), y1(i)] = ginput(1);
    figure(2); imshow(im2 / 255);
    [x2(i), y2(i)] = ginput(1);
end

% Create the matrix A and vector B for the affine transformation
A = [];
B = [];

for i = 1:n
    A = [A; x1(i), y1(i), 1, 0, 0, 0];
    A = [A; 0, 0, 0, x1(i), y1(i), 1];
    B = [B; x2(i); y2(i)];
end

% Solve for the affine transformation matrix parameters
X = A \ B;

% Reshape X into the affine transformation matrix
affine_transform = [X(1), X(2), X(3); X(4), X(5), X(6); 0, 0, 1];

% Nearest neighbor interpolation function
function warped_image = nearest_neighbor_interpolation(im, affine_transform)
    [rows, cols] = size(im);
    warped_image = zeros(rows, cols);

    % Inverse transform
    inv_affine_transform = inv(affine_transform);

    for x2 = 1:cols
        for y2 = 1:rows
            % Apply inverse affine transform to find corresponding (x1, y1)
            source_coords = inv_affine_transform * [x2; y2; 1];
            x1 = round(source_coords(1));
            y1 = round(source_coords(2));

            % Check if (x1, y1) is within bounds
            if x1 >= 1 && x1 <= cols && y1 >= 1 && y1 <= rows
                warped_image(y2, x2) = im(y1, x1);
            end
        end
    end
end

% Apply the nearest neighbor interpolation
warped_image_nn = nearest_neighbor_interpolation(im1, affine_transform);

% Display the images individually
figure;
imshow(im1 / 255);
title('Original Image 1');

figure;
imshow(im2 / 255);
title('Original Image 2');

figure;
imshow(warped_image_nn / 255);
title('Warped Image (Nearest Neighbor)');

% Bilinear interpolation function
function warped_image = bilinear_interpolation(im, affine_transform)
    [rows, cols] = size(im);
    warped_image = zeros(rows, cols);

    % Inverse transform
    inv_affine_transform = inv(affine_transform);

    for x2 = 1:cols
        for y2 = 1:rows
            % Apply inverse affine transform to find corresponding (x1, y1)
            source_coords = inv_affine_transform * [x2; y2; 1];
            x1 = source_coords(1);
            y1 = source_coords(2);

            % Get surrounding pixel indices
            x1_floor = floor(x1);
            y1_floor = floor(y1);
            x1_ceil = ceil(x1);
            y1_ceil = ceil(y1);

            % Check if these points are within bounds
            if x1_floor >= 1 && x1_ceil <= cols && y1_floor >= 1 && y1_ceil <= rows
                % Bilinear interpolation
                Ia = im(y1_floor, x1_floor);
                Ib = im(y1_floor, x1_ceil);
                Ic = im(y1_ceil, x1_floor);
                Id = im(y1_ceil, x1_ceil);

                wa = (x1_ceil - x1) * (y1_ceil - y1);
                wb = (x1 - x1_floor) * (y1_ceil - y1);
                wc = (x1_ceil - x1) * (y1 - y1_floor);
                wd = (x1 - x1_floor) * (y1 - y1_floor);

                warped_image(y2, x2) = wa * Ia + wb * Ib + wc * Ic + wd * Id;
            end
        end
    end
end

% Apply the bilinear interpolation
warped_image_bilinear = bilinear_interpolation(im1, affine_transform);

% Display the images individually
figure;
imshow(im1 / 255);
title('Original Image 1');

figure;
imshow(im2 / 255);
title('Original Image 2');

figure;
imshow(warped_image_bilinear / 255);
title('Warped Image (Bilinear)');
