function out = midpoint_filter(img, ws)
% MIDPOINT_FILTER  Midpoint filter (Lecture 08):
%   f(x,y) = 1/2 * ( max g(s,t) + min g(s,t) ) over the ws x ws window.
% Suggested for Gaussian / uniform noise.
%
%   img - double image in [0,1]
%   ws  - window size (default 3)

if nargin < 2 || isempty(ws), ws = 3; end

out = zeros(size(img));
for ch = 1:size(img, 3)
    x = img(:,:,ch);
    mx = ordfilt2(x, ws*ws, ones(ws), 'symmetric');
    mn = ordfilt2(x, 1, ones(ws), 'symmetric');
    out(:,:,ch) = 0.5 * (mx + mn);
end
end
