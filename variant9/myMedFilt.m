function out = myMedFilt(in,n)
% Median filter with an n x n window:
% every pixel becomes the median of its neighbourhood.

pSz = (n-1)/2;

inp = padarray(in,[pSz pSz],"symmetric");

[rows,cols] = size(inp);

outp = zeros(rows,cols);

for i = pSz+1:rows-pSz
    for j = pSz+1:cols-pSz
        neigh = inp(i-pSz:i+pSz,j-pSz:j+pSz);
        outp(i,j) = median(neigh,"all");
    end
end

out = outp(pSz+1:rows-pSz,pSz+1:cols-pSz); % unpad the output

end
