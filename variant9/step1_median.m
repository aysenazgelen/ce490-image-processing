function out = step1_median(in,n,passes)
% Step 1: median filter (n x n), applied "passes" times.
% Removes the salt-and-pepper part of the noise.
% in: double image, 0-255

out = in;
for p = 1:passes
    out = myMedFilt(out,n);
end

end
