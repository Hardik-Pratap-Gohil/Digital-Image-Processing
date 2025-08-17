% Step 1: Read the image and preprocess
I = imread('barbara256.png'); % Load the image
I = double(I); % Convert to double for processing
[M, N] = size(I); % Get image size

% Zero-padding for better frequency domain filtering
P = 2*M;
Q = 2*N;
I_padded = padarray(I, [M N], 'post');

% Compute Fourier transform of the original image
I_fft = fftshift(fft2(I_padded));

% Log absolute Fourier transform of the original image
I_fft_log = log(1 + abs(I_fft));

% Step 2: Implement Ideal Low-Pass Filter
D0_40 = 40; % Cutoff frequency 40
D0_80 = 80; % Cutoff frequency 80

% Create meshgrid for the frequency domain
[u, v] = meshgrid(1:Q, 1:P);
u = u - Q/2;
v = v - P/2;
D = sqrt(u.^2 + v.^2);

% Ideal low-pass filter for D = 40 and D = 80
H_ideal_40 = double(D <= D0_40);
H_ideal_80 = double(D <= D0_80);

% Apply Ideal Low-Pass Filter (D = 40)
I_fft_ideal_40 = I_fft .* H_ideal_40;
I_filtered_ideal_40 = ifft2(ifftshift(I_fft_ideal_40));
I_filtered_ideal_40 = abs(I_filtered_ideal_40(1:M, 1:N)); % Remove zero-padding

% Apply Ideal Low-Pass Filter (D = 80)
I_fft_ideal_80 = I_fft .* H_ideal_80;
I_filtered_ideal_80 = ifft2(ifftshift(I_fft_ideal_80));
I_filtered_ideal_80 = abs(I_filtered_ideal_80(1:M, 1:N)); % Remove zero-padding

% Step 3: Implement Gaussian Low-Pass Filter
sigma_40 = 40; % Sigma = 40
sigma_80 = 80; % Sigma = 80

% Gaussian low-pass filter for sigma = 40 and sigma = 80
H_gaussian_40 = exp(-(D.^2) / (2 * sigma_40^2));
H_gaussian_80 = exp(-(D.^2) / (2 * sigma_80^2));

% Apply Gaussian Low-Pass Filter (sigma = 40)
I_fft_gaussian_40 = I_fft .* H_gaussian_40;
I_filtered_gaussian_40 = ifft2(ifftshift(I_fft_gaussian_40));
I_filtered_gaussian_40 = abs(I_filtered_gaussian_40(1:M, 1:N)); % Remove zero-padding

% Apply Gaussian Low-Pass Filter (sigma = 80)
I_fft_gaussian_80 = I_fft .* H_gaussian_80;
I_filtered_gaussian_80 = ifft2(ifftshift(I_fft_gaussian_80));
I_filtered_gaussian_80 = abs(I_filtered_gaussian_80(1:M, 1:N)); % Remove zero-padding

% Save Log Fourier Transform of Original Image
figure;
imshow(log(1 + abs(I_fft)), []), title('Original Fourier (log)');
saveas(gcf, 'fft_original.png');

% Step 4: Save log absolute Fourier transforms of filtered images
figure;
imshow(log(1 + abs(I_fft_ideal_40)), []), title('Ideal LPF (D = 40) Fourier');
saveas(gcf, 'fft_ideal_40.png');

figure;
imshow(log(1 + abs(I_fft_ideal_80)), []), title('Ideal LPF (D = 80) Fourier');
saveas(gcf, 'fft_ideal_80.png');

figure;
imshow(log(1 + abs(I_fft_gaussian_40)), []), title('Gaussian LPF (sigma = 40) Fourier');
saveas(gcf, 'fft_gaussian_40.png');

figure;
imshow(log(1 + abs(I_fft_gaussian_80)), []), title('Gaussian LPF (sigma = 80) Fourier');
saveas(gcf, 'fft_gaussian_80.png');

% Step 5: Save frequency response of filters
figure;
imshow(log(1 + abs(H_ideal_40)), []), title('Ideal Low-Pass Filter (D = 40)');
saveas(gcf, 'ideal_lpf_40.png');

figure;
imshow(log(1 + abs(H_ideal_80)), []), title('Ideal Low-Pass Filter (D = 80)');
saveas(gcf, 'ideal_lpf_80.png');

figure;
imshow(log(1 + abs(H_gaussian_40)), []), title('Gaussian Low-Pass Filter (sigma = 40)');
saveas(gcf, 'gaussian_lpf_40.png');

figure;
imshow(log(1 + abs(H_gaussian_80)), []), title('Gaussian Low-Pass Filter (sigma = 80)');
saveas(gcf, 'gaussian_lpf_80.png');

% Step 6: Save filtered images
figure;
imshow(uint8(I_filtered_ideal_40)), title('Ideal LPF D = 40 Filtered Image');
saveas(gcf, 'filtered_ideal_40.png');

figure;
imshow(uint8(I_filtered_ideal_80)), title('Ideal LPF D = 80 Filtered Image');
saveas(gcf, 'filtered_ideal_80.png');

figure;
imshow(uint8(I_filtered_gaussian_40)), title('Gaussian LPF sigma = 40 Filtered Image');
saveas(gcf, 'filtered_gaussian_40.png');

figure;
imshow(uint8(I_filtered_gaussian_80)), title('Gaussian LPF sigma = 80 Filtered Image');
saveas(gcf, 'filtered_gaussian_80.png');
