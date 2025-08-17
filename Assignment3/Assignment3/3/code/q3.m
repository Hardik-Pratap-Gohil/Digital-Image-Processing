B = imread("barbara256.png");
K = imread("kodak24.png");

B_ = double(B);
K_ = double(K);

% add gaussian noise to both, mean = 0, std = 5 and 10
B_img_noise_5 = ADD_GAUSSIAN(B_,0,5);
K_img_noise_5 = ADD_GAUSSIAN(K_,0,5);

B_img_noise_10 = ADD_GAUSSIAN(B_,0,10);
K_img_noise_10 = ADD_GAUSSIAN(K_,0,10);

% apply mean shift
B_img_noise_5_filtered_1 = MEAN_SHIFT_SMOOTH(B_img_noise_5,2,2,5);
B_img_noise_10_filtered_1 = MEAN_SHIFT_SMOOTH(B_img_noise_10,2,2,5);

K_img_noise_5_filtered_1 = MEAN_SHIFT_SMOOTH(K_img_noise_5,2,2,5);
K_img_noise_10_filtered_1 = MEAN_SHIFT_SMOOTH(K_img_noise_10,2,2,5);


B_img_noise_5_filtered_2 = MEAN_SHIFT_SMOOTH(B_img_noise_5,15,3,5);
B_img_noise_10_filtered_2 = MEAN_SHIFT_SMOOTH(B_img_noise_10,15,3,5);

K_img_noise_5_filtered_2 = MEAN_SHIFT_SMOOTH(K_img_noise_5,15,3,5);
K_img_noise_10_filtered_2 = MEAN_SHIFT_SMOOTH(K_img_noise_10,15,3,5);


B_img_noise_5_filtered_3 = MEAN_SHIFT_SMOOTH(B_img_noise_5,3,15,5);
B_img_noise_10_filtered_3 = MEAN_SHIFT_SMOOTH(B_img_noise_10,3,15,5);

K_img_noise_5_filtered_3 = MEAN_SHIFT_SMOOTH(K_img_noise_5,3,15,5);
K_img_noise_10_filtered_3 = MEAN_SHIFT_SMOOTH(K_img_noise_10,3,15,5);


% plotting
figure;
imshow(B_img_noise_5_filtered_2);

% Save the images
imwrite(uint8(B_img_noise_5), 'B_img_noise_5.png');
imwrite(uint8(K_img_noise_5), 'K_img_noise_5.png');
imwrite(uint8(B_img_noise_10), 'B_img_noise_10.png');
imwrite(uint8(K_img_noise_10), 'K_img_noise_10.png');

imwrite(uint8(B_img_noise_5_filtered_1), 'B_img_noise_5_filtered_1.png');
imwrite(uint8(K_img_noise_5_filtered_1), 'K_img_noise_5_filtered_1.png');
imwrite(uint8(B_img_noise_10_filtered_1), 'B_img_noise_10_filtered_1.png');
imwrite(uint8(K_img_noise_10_filtered_1), 'K_img_noise_10_filtered_1.png');

imwrite(uint8(B_img_noise_5_filtered_2), 'B_img_noise_5_filtered_2.png');
imwrite(uint8(K_img_noise_5_filtered_2), 'K_img_noise_5_filtered_2.png');
imwrite(uint8(B_img_noise_10_filtered_2), 'B_img_noise_10_filtered_2.png');
imwrite(uint8(K_img_noise_10_filtered_2), 'K_img_noise_10_filtered_2.png');

imwrite(uint8(B_img_noise_5_filtered_3), 'B_img_noise_5_filtered_3.png');
imwrite(uint8(K_img_noise_5_filtered_3), 'K_img_noise_5_filtered_3.png');
imwrite(uint8(B_img_noise_10_filtered_3), 'B_img_noise_10_filtered_3.png');
imwrite(uint8(K_img_noise_10_filtered_3), 'K_img_noise_10_filtered_3.png');

function FILTERED_ = MEAN_SHIFT_SMOOTH(IMAGE_, sigma_s, sigma_r, max_iter)
    [rows, cols] = size(IMAGE_);
    FILTERED_ = IMAGE_;
    
    % Create meshgrid for calculating distance between pixels
    [X, Y] = meshgrid(1:cols, 1:rows);
    
    % Iterate for each pixel
    for iter = 1:max_iter
        for x = 1:rows
            for y = 1:cols
                % Spatial neighborhood
                xmin = max(1, x - sigma_s);
                xmax = min(rows, x + sigma_s);
                ymin = max(1, y - sigma_s);
                ymax = min(cols, y + sigma_s);
                
                % Extract the spatial region
                region = IMAGE_(xmin:xmax, ymin:ymax);
                X_region = X(xmin:xmax, ymin:ymax);
                Y_region = Y(xmin:xmax, ymin:ymax);
                
                % Compute intensity differences
                intensity_diff = abs(region - IMAGE_(x, y));
                
                % Gaussian range filter (intensity difference)
                intensity_weights = exp(-0.5 * (intensity_diff / sigma_r).^2);
                
                % Spatial Gaussian mask (optional improvement)
                spatial_dist = sqrt((X_region - y).^2 + (Y_region - x).^2);
                spatial_weights = exp(-0.5 * (spatial_dist / sigma_s).^2);
                
                % Combine spatial and intensity weights
                combined_weights = intensity_weights .* spatial_weights;
                
                % Calculate weighted mean
                FILTERED_(x, y) = sum(region(:) .* combined_weights(:)) / sum(combined_weights(:));
            end
        end
    end
end

function NOISY_ = ADD_GAUSSIAN(IMAGE_, MEAN_, STD_)
    A = IMAGE_ + STD_ * randn(size(IMAGE_)) + MEAN_; % add gaussian noise
    NOISY_ = (A - min(A(:))) / (max(A(:)) - min(A(:))); % normalize
end