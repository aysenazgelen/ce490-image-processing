function out = blur_then_laplacian(img, sb, c)
% BLUR_THEN_LAPLACIAN  "Blur, then sharpen" version A:
% Gaussian blur followed by Laplacian sharpening. Applied after Pipeline 3.
%   b   = Gaussian blur of img (std sb)
%   out = b - c * laplacian(b)
%
%   img - double image in [0,1] (Pipeline 3 output)
%   sb  - Gaussian blur standard deviation in pixels (default 1)
%   c   - Laplacian sharpening strength (default 0.8)

if nargin < 2 || isempty(sb), sb = 1; end
if nargin < 3 || isempty(c), c = 0.8; end

b = imgaussfilt(img, sb, 'Padding', 'symmetric');
h = fspecial('laplacian', 0.2);
out = zeros(size(img));
for ch = 1:size(img, 3)
    out(:,:,ch) = b(:,:,ch) - c * imfilter(b(:,:,ch), h, 'symmetric');
end
out = min(max(out, 0), 1);
end
