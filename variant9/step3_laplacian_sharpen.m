function out = step3_laplacian_sharpen(in,c)
% Step 3: Laplacian sharpening, out = in - c * (Laplacian of in).
% in: double image, 0-255

K = [0 1 0; 1 -4 1; 0 1 0];  % simple laplacian

infilt = myFilt(in,K);

out = in - c * infilt;

out(out < 0) = 0;
out(out > 255) = 255;

end
