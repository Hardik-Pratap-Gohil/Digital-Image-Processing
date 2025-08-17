function output_image = mybilateralfilter(input_image, sigma)
    % Bilateral Filter Implementation
    % sigma_s: spatial domain standard deviation
    % sigma_r: range domain standard deviation
    sigma_s = sigma(1);
    sigma_r = sigma(2);
    [rows, cols] = size(input_image);
    output_image = zeros(rows, cols);
    spatial_threshold = ceil(3 * sigma_s); 
    filter_dim = 2 * spatial_threshold + 1;
    padded_image = padarray(input_image, [spatial_threshold, spatial_threshold]);
    [X, Y] = meshgrid(-spatial_threshold:spatial_threshold, -spatial_threshold:spatial_threshold);
    spatial_kernel = exp(-(X.^2 + Y.^2) ./ (2 * sigma_s^2));

    for row = 1:rows
        for col = 1:cols
            local_patch = padded_image(row:row + filter_dim - 1, col:col + filter_dim - 1);
            range_kernel = exp(-((local_patch - input_image(row, col)).^2) ./ (2 * sigma_r^2));
            bilateral_kernel = spatial_kernel .* range_kernel;
            bilateral_kernel = bilateral_kernel ./ sum(bilateral_kernel(:));
            bilateral_kernel = bilateral_kernel .* local_patch;
            output_image(row, col) = sum(bilateral_kernel(:));
        end
    end
end

% Define filter parameters for spatial and range components
spatial_sigmas = [2, 0.1, 3];
range_sigmas = [2, 0.1, 15];
sigma_combinations = [spatial_sigmas; range_sigmas];
noise_levels = [5, 10];

% Process the images with the defined parameters
apply_filter("barbara256", sigma_combinations, noise_levels);
apply_filter("kodak24", sigma_combinations, noise_levels);

function [] = apply_filter(image_name, sigma_combinations, noise_levels)
    % Read the image and convert it to double precision
    img = imread(image_name + ".png");
    img = double(img);
    
    % Apply the bilateral filter to the original image
    for sigma = sigma_combinations
        filtered_image = mybilateralfilter(img, sigma);
        filename = image_name + "_spatial_" + string(sigma(1)) + "_range_" + string(sigma(2)) + "_original.png";
        save_filtered_image(filtered_image, filename);
    end

    % Apply the bilateral filter on images with added Gaussian noise
    for noise = noise_levels
        rng(0); % Set random seed for reproducibility
        noisy_image = add_gaussian_noise(img, 0, noise);
        filename = image_name + "_noise_" + string(noise) + ".png";
        save_filtered_image(noisy_image, filename);
        for sigma = sigma_combinations
            filtered_image = mybilateralfilter(noisy_image, sigma);
            filename = image_name + "_noise_" + string(noise) + "_spatial_" + string(sigma(1)) + "_range_" + string(sigma(2)) + ".png";
            save_filtered_image(filtered_image, filename);
        end
    end 
end

function noisy_img = add_gaussian_noise(image, mean_val, stddev)
    % Adds Gaussian noise with specified mean and standard deviation
    noisy_img = image + normrnd(mean_val, stddev, size(image));
end

function img_uint8 = convert_to_uint8(img_double)
    % Ensures the image pixel values are within the valid range and converts to uint8
    img_double(img_double < 0) = 0;
    img_double(img_double > 255) = 255;
    img_uint8 = uint8(img_double);
end

function [] = save_filtered_image(img, filename)
    % Save the filtered image with adjusted name formatting
    img = convert_to_uint8(img);
    imwrite(img, filename);
end
