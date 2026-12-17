function out = geometric_mean_filter(img, ws)
% GEOMETRIC_MEAN_FILTER  Geometric mean filter (Lecture 08):
%   f(x,y) = ( prod g(s,t) )^(1/(m*n)) over the ws x ws window,
% computed as exp(mean(log(g))). A small eps avoids log(0).
%
%   img - double image in [0,1]
%   ws  - window size (default 3)

if nargin < 2 || isempty(ws), ws = 3; end

eps_ = 1e-6;
h = fspecial('average', ws);
out = zeros(size(img));
for ch = 1:size(img, 3)
    out(:,:,ch) = exp(imfilter(log(img(:,:,ch) + eps_), h, 'symmetric'));
end
out = min(max(out, 0), 1);
end
