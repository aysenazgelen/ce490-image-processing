function [final, steps, info] = pipeline3(deg)
% PIPELINE3  Full Pipeline 3: median -> DCT/OMP denoise -> Laplacian sharpen.
%
%   deg   - degraded image (uint8 or double in [0,1])
%
%   final - enhanced image, uint8
%   steps - struct with the image after each step (double in [0,1]):
%           steps.median, steps.dct, steps.sharpen
%   info  - struct with sigma and avgK (atoms per patch) from step 2

deg = im2double(deg);

steps.median  = step1_median(deg, 3, 2);
[steps.dct, info.sigma, info.avgK] = step2_dct_omp(steps.median, 10);
steps.sharpen = step3_sharpen(steps.dct, 0.8);

final = im2uint8(steps.sharpen);
end
