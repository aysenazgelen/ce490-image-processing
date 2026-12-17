function out = unsharp_mask(img, sb, k)
% UNSHARP_MASK  "Blur, then sharpen" version B: unsharp masking /
% high-boost filtering (Lecture 07). Applied after Pipeline 3.
%   mask = img - GaussianBlur(img)
%   out  = img + k * mask        (k = 1: unsharp masking, k > 1: high-boost)
%
%   img - double image in [0,1] (Pipeline 3 output)
%   sb  - Gaussian blur standard deviation in pixels (default 1)
%   k   - weight of the mask (default 1)

if nargin < 2 || isempty(sb), sb = 1; end
if nargin < 3 || isempty(k), k = 1; end

b = imgaussfilt(img, sb, 'Padding', 'symmetric');
out = img + k * (img - b);
out = min(max(out, 0), 1);
end
