% Read the images T1.jpg and T2.jpg
J1 = imread('T1.jpg');
J2 = imread('T2.jpg');
% Rotate the second image by 28.5 degrees anti-clockwise
theta = 28.5;
J3 = imrotate(J2, theta, 'bilinear', 'crop');
imshow(J3);

% Initialize arrays to store the results
theta_range = -45:1:45;
NCC_values = zeros(size(theta_range));
JE_values = zeros(size(theta_range));
QMI_values = zeros(size(theta_range));

% Calculate the NCC, JE, and QMI for each theta in the range
for i = 1:length(theta_range)
    % Rotate J3 by the current theta
    J4 = imrotate(J3, theta_range(i), 'bilinear', 'crop');
    
    % Compute NCC and take the maximum value
    ncc_matrix = normxcorr2(J1, J4);
    NCC_values(i) = max(ncc_matrix(:));

    % Compute Joint Entropy (JE)
    joint_histogram = compute_joint_histogram(J1, J4, 10);
    JE_values(i) = -sum(joint_histogram(:) .* log2(joint_histogram(:) + eps));

    % Compute Quadratic Mutual Information (QMI)
    pI1 = sum(joint_histogram, 2);
    pI2 = sum(joint_histogram, 1);
    QMI_values(i) = sum(sum((joint_histogram - pI1 * pI2).^2));
end

% Joint histogram function
function joint_histogram = compute_joint_histogram(I1, I2, bin_width)
    % Compute the joint histogram of two images
    max_value = max(max(I1(:)), max(I2(:)));
    bin_edges = 0:bin_width:max_value;
    
    % Adjust for the edge case where the intensity might exactly match max_value
    if max_value > bin_edges(end)
        bin_edges = [bin_edges max_value + bin_width];
    end
    
    % Initialize the joint histogram matrix
    joint_histogram = zeros(length(bin_edges) - 1, length(bin_edges) - 1);
    
    % Populate the joint histogram
    for i = 1:size(I1, 1)
        for j = 1:size(I1, 2)
            % Find the bin index for both images
            bin1 = find(bin_edges <= I1(i, j), 1, 'last');
            bin2 = find(bin_edges <= I2(i, j), 1, 'last');
            
            % Ensure indices are within the bounds of the joint_histogram matrix
            if bin1 > length(bin_edges) - 1
                bin1 = length(bin_edges) - 1;
            end
            if bin2 > length(bin_edges) - 1
                bin2 = length(bin_edges) - 1;
            end
            
            % Increment the corresponding position in the joint histogram
            joint_histogram(bin1, bin2) = joint_histogram(bin1, bin2) + 1;
        end
    end
    
    % Normalize the joint histogram
    joint_histogram = joint_histogram / sum(joint_histogram(:));
end


% Plot NCC vs Theta
figure;
plot(theta_range, NCC_values);
title('NCC vs Theta');
xlabel('Theta (degrees)');
ylabel('NCC');

% Plot JE vs Theta
figure;
plot(theta_range, JE_values);
title('JE vs Theta');
xlabel('Theta (degrees)');
ylabel('Joint Entropy (JE)');

% Plot QMI vs Theta
figure;
plot(theta_range, QMI_values);
title('QMI vs Theta');
xlabel('Theta (degrees)');
ylabel('Quadratic Mutual Information (QMI)');

% Determine optimal theta for each metric
[~, max_NCC_index] = min(NCC_values);  % Maximize NCC
optimal_theta_NCC = theta_range(max_NCC_index);

[~, min_JE_index] = min(JE_values);  % Minimize JE
optimal_theta_JE = theta_range(min_JE_index);

[~, max_QMI_index] = max(QMI_values);  % Maximize QMI
optimal_theta_QMI = theta_range(max_QMI_index);

% Display optimal theta values
fprintf('Optimal theta (NCC): %.2f degrees\n', optimal_theta_NCC);
fprintf('Optimal theta (JE): %.2f degrees\n', optimal_theta_JE);
fprintf('Optimal theta (QMI): %.2f degrees\n', optimal_theta_QMI);

% Optimal rotation using JE
optimal_J4 = imrotate(J3, optimal_theta_JE, 'bilinear', 'crop');

% Compute and plot the joint histogram
joint_histogram_optimal = compute_joint_histogram(J1, optimal_J4, 10);
figure;
imagesc(joint_histogram_optimal);
colorbar;
title('Joint Histogram for Optimal Rotation using JE');
