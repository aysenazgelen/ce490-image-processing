function [out,sigma,avgK] = step2_dct_omp(in,sigma)
% Step 2: sparse-coding denoising with an overcomplete DCT dictionary + OMP
% (see dct_denoise.m).
% 7x7 patches, 196 atoms, stride 1 (every patch), error factor C = 1.15.
% sigma = 10: chosen by trying sigma = 5, 7.5, 10, 12.5, 15 on all images
% (best mean PSNR). The automatic estimate inside dct_denoise runs after
% the median filter and underestimates the noise, so it is not used.
% in: double image, 0-255

[out,sigma,avgK] = dct_denoise(in,7,196,1,1.15,sigma);

end
