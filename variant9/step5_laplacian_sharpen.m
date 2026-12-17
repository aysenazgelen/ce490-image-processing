function out = step5_laplacian_sharpen(in,c)
% Step 5: strong Laplacian sharpening after the blur,
% out = in - c * (Laplacian of in). Brings the edges back.
% in: double image, 0-255

K = [0 1 0; 1 -4 1; 0 1 0];  % simple laplacian

infilt = myFilt(in,K);

out = in - c * infilt;

out(out < 0) = 0;
out(out > 255) = 255;

end
