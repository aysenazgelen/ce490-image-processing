function out = step1_median(img, ws, passes)
% STEP1_MEDIAN  Pipeline 3, step 1: repeated median filter.
% Removes the impulse (salt-and-pepper) part of the noise.
%
%   img    - double image in [0,1] (grayscale or RGB)
%   ws     - window size (default 3 -> 3x3)
%   passes - number of passes (default 2)

if nargin < 2 || isempty(ws), ws = 3; end
if nargin < 3 || isempty(passes), passes = 2; end

out = img;
for p = 1:passes
    for ch = 1:size(out, 3)
        out(:,:,ch) = medfilt2(out(:,:,ch), [ws ws], 'symmetric');
    end
end
end
