% Function to calculate histogram of the image
function hist_array = ImageHistogram(I)
    hist_array = zeros(1, 256);  % Initialize histogram array with 256 bins

    for index = 1:numel(I)
        % Intensity values range from 0 to 255; adjust for MATLAB indexing
        bin = I(index) + 1;  
        hist_array(bin) = hist_array(bin) + 1;  % Increment the corresponding bin
    end
end

% Function to perform Adaptive Histogram Equalization
function enhanced_img = AdaptiveHistogramEqualization(I, block_size)
    [img_height, img_width] = size(I);  % Get image dimensions

    % Calculate padding based on block size
    pad_half = (block_size - 1) / 2;

    % Loop over each pixel in the image
    for row = 1:img_height
        for col = 1:img_width
            % Define the local block around the current pixel
            row_start = max(1, row - pad_half);
            row_end = min(row + pad_half, img_height);

            col_start = max(1, col - pad_half);
            col_end = min(col + pad_half, img_width);

            % Compute histogram of the local block
            local_hist = ImageHistogram(I(row_start:row_end, col_start:col_end));

            % Compute cumulative distribution function (CDF) for equalization
            cdf = cumsum(local_hist) / (block_size * block_size);

            % Adjust the current pixel using the CDF
            I(row, col) = round(255 * cdf(I(row, col) + 1));
        end
    end

    % Crop the image to remove padding
    enhanced_img = I(pad_half:img_height-pad_half-1, pad_half:img_width-pad_half-1);
end

% Read input images
LC1 = imread("../images/LC1.png");
LC2 = imread("../images/LC2.jpg");

% Apply Global Histogram Equalization
global_eq_LC1 = histeq(LC1, 256);
global_eq_LC2 = histeq(LC2, 256);

% Save the globally equalized images
imwrite(global_eq_LC1, "global_histogram_LC1.jpg");
imwrite(global_eq_LC2, "global_histogram_LC2.jpg");

% Convert images to double for processing
LC1 = double(LC1);
LC2 = double(LC2);

% Apply AHE with small block size
small_block = 7;
padded_LC1_smol = padarray(LC1, [3 3], "symmetric", "both");
padded_LC2_smol = padarray(LC2, [3 3], "symmetric", "both");

% Perform AHE on padded images
smol_enhanced_LC1 = AdaptiveHistogramEqualization(padded_LC1_smol, small_block);
smol_enhanced_LC2 = AdaptiveHistogramEqualization(padded_LC2_smol, small_block);

% Save enhanced images with small block size
imwrite(uint8(smol_enhanced_LC1), "smol_enhanced_LC1.png");
imwrite(uint8(smol_enhanced_LC2), "smol_enhanced_LC2.png");

% Apply AHE with medium block size
medium_block = 31;
padded_LC1_medium = padarray(LC1, [15 15], "symmetric", "both");
padded_LC2_medium = padarray(LC2, [15 15], "symmetric", "both");

% Perform AHE on padded images
medium_enhanced_LC1 = AdaptiveHistogramEqualization(padded_LC1_medium, medium_block);
medium_enhanced_LC2 = AdaptiveHistogramEqualization(padded_LC2_medium, medium_block);

% Save enhanced images with medium block size
imwrite(uint8(medium_enhanced_LC1), "medium_enhanced_LC1.png");
imwrite(uint8(medium_enhanced_LC2), "medium_enhanced_LC2.png");

% Apply AHE with large block size
large_block = 51;
padded_LC1_large = padarray(LC1, [25 25], "symmetric", "both");
padded_LC2_large = padarray(LC2, [25 25], "symmetric", "both");

% Perform AHE on padded images
large_enhanced_LC1 = AdaptiveHistogramEqualization(padded_LC1_large, large_block);
large_enhanced_LC2 = AdaptiveHistogramEqualization(padded_LC2_large, large_block);

% Save enhanced images with large block size
imwrite(uint8(large_enhanced_LC1), "big_enhanced_LC1.png");
imwrite(uint8(large_enhanced_LC2), "big_enhanced_LC2.png");

% Apply AHE with extra-large block size
extra_large_block = 71;
padded_LC1_extra_large = padarray(LC1, [35 35], "symmetric", "both");
padded_LC2_extra_large = padarray(LC2, [35 35], "symmetric", "both");

% Perform AHE on padded images
extra_large_enhanced_LC1 = AdaptiveHistogramEqualization(padded_LC1_extra_large, extra_large_block);
extra_large_enhanced_LC2 = AdaptiveHistogramEqualization(padded_LC2_extra_large, extra_large_block);

% Save enhanced images with extra-large block size
imwrite(uint8(extra_large_enhanced_LC1), "chonky_enhanced_LC1.png");
imwrite(uint8(extra_large_enhanced_LC2), "chonky_enhanced_LC2.png");
