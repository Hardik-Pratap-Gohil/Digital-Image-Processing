% Define the image size
image_size = 201;

% Create a 201 x 201 image with all pixels black (0) except for the central column (column 101)
image = zeros(image_size, image_size);
image(:, 101) = 255; % Set the central column to 255

% Perform 2D Fourier Transform using fft2
F = fft2(image);

% Shift the zero-frequency component to the center of the spectrum
F_shifted = fftshift(F);

% Compute the magnitude of the Fourier Transform
F_magnitude = abs(F_shifted);

% Take the logarithm of the magnitude for better visualization
F_log_magnitude = log(1 + F_magnitude);

% Plot the result with colorbar
figure;
imagesc(F_log_magnitude); % Display the image
colormap(jet); % Use the jet colormap for better contrast
colorbar; % Add colorbar to show the intensity scale
title('Logarithm of the Fourier Magnitude');
axis off; % Hide the axes for better visualization
