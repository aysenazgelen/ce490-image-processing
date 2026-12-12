function out = step3_sharpen(img, c)
% STEP3_SHARPEN  Pipeline 3, step 3: Laplacian sharpening.
% out = img - c * laplacian(img), clipped to [0,1].
%
%   img - double image in [0,1] (output of step 2)
%   c   - sharpening strength (default 0.8)

if nargin < 2 || isempty(c), c = 0.8; end

h = fspecial('laplacian', 0.2);
out = zeros(size(img));
for ch = 1:size(img, 3)
    out(:,:,ch) = img(:,:,ch) - c * imfilter(img(:,:,ch), h, 'symmetric');
end
out = min(max(out, 0), 1);
end
