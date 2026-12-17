function out = gaussian_highpass_sharpen(img, D0, k)
% GAUSSIAN_HIGHPASS_SHARPEN  Sharpening with a Gaussian high-pass filter
% in the frequency domain (Lecture 07):
%   H(u,v) = 1 - exp( -D(u,v)^2 / (2*D0^2) )
%   g = f + k * IFFT( H * FFT(f) )        (high-frequency emphasis)
% Used here in place of the Laplacian sharpen of Pipeline 3.
%
%   img - double image in [0,1]
%   D0  - cutoff frequency in pixels of the padded spectrum (default 40)
%   k   - strength of the added high-pass detail (default 1)

if nargin < 2 || isempty(D0), D0 = 40; end
if nargin < 3 || isempty(k), k = 1; end

[M, N, nc] = size(img);
P = 2*M; Q = 2*N;                         % pad to avoid wrap-around
[V, U] = meshgrid((0:Q-1) - floor(Q/2), (0:P-1) - floor(P/2));
D2 = U.^2 + V.^2;
H = ifftshift(1 - exp(-D2 / (2*D0^2)));

out = zeros(size(img));
for ch = 1:nc
    f = img(:,:,ch);
    fp = padarray(f, [M N], 'symmetric', 'post');
    hp = real(ifft2(H .* fft2(fp)));
    out(:,:,ch) = f + k * hp(1:M, 1:N);
end
out = min(max(out, 0), 1);
end
