function [out,steps,info] = main(in)
% Variant 9:
% 1. median 3x3, 2 passes
% 2. DCT/OMP denoising (sigma = 10, best of the values tried)
% 3. Laplacian sharpening, c = 0.8
% 4. Gaussian blur, sigma = 1.5
% 5. Laplacian sharpening, c = 2.5
%
% in:    degraded image (uint8)
% out:   enhanced image (uint8)
% steps: image after each step (double, 0-255)
% info:  sigma and average number of atoms per patch from step 2

in = double(in);

steps.median = step1_median(in,3,2);
[steps.dct,info.sigma,info.avgK] = step2_dct_omp(steps.median,10);
steps.sharpen1 = step3_laplacian_sharpen(steps.dct,0.8);
steps.blur = step4_gaussian_blur(steps.sharpen1,1.5);
steps.sharpen2 = step5_laplacian_sharpen(steps.blur,2.5);

out = uint8(steps.sharpen2);

end
