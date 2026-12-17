function out = step4_gaussian_blur(in,sigma)
% Step 4: Gaussian low-pass filter (blur) in the spatial domain.
% Kernel: K(x,y) = exp(-(x^2+y^2) / (2*sigma^2)), normalised to sum 1.
% Size n = 2*ceil(2*sigma)+1  (7x7 for sigma = 1.5).
% in: double image, 0-255

pSz = ceil(2*sigma);
[x,y] = meshgrid(-pSz:pSz,-pSz:pSz);

K = exp(-(x.^2 + y.^2) / (2*sigma^2));
K = K / sum(K,"all");

out = myFilt(in,K);

end
