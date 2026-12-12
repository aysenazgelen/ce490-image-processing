function [out, sigma, avgK] = step2_dct_omp(img, sigma)
% STEP2_DCT_OMP  Pipeline 3, step 2: sparse-coding denoise with an
% overcomplete DCT dictionary and OMP (see dct_denoise.m).
%
%   img   - double image in [0,1] (output of step 1)
%   sigma - noise level on the 0-255 scale (default 10)
%
%   out   - denoised image in [0,1]
%   avgK  - average number of dictionary atoms used per patch
%
% Settings: 7x7 patches, 196 atoms, stride 2, error factor C = 1.15.
% sigma is fixed because the automatic estimate in dct_denoise runs after the
% median step and badly underestimates the noise (~2 instead of ~10).
% dct_denoise works on the 0-255 range, so the image is scaled in and out.

if nargin < 2 || isempty(sigma), sigma = 10; end

p = 7; K = 196; stride = 2; C = 1.15;
[Y, sigma, avgK] = dct_denoise(img * 255, p, K, stride, C, sigma);
out = Y / 255;
end
