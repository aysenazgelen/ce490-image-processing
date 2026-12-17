function out = myFilt(in,K)
% Spatial filtering with any odd-sized kernel K (n x n):
% every pixel becomes the weighted sum of its neighbourhood.

n = size(K,1);
pSz = (n-1)/2;

inp = padarray(in,[pSz pSz],"symmetric");

[rows,cols] = size(inp);

outp = zeros(rows,cols);

for i = pSz+1:rows-pSz
    for j = pSz+1:cols-pSz
        neigh = inp(i-pSz:i+pSz,j-pSz:j+pSz);
        outp(i,j) = sum(neigh .* K,"all");
    end
end

out = outp(pSz+1:rows-pSz,pSz+1:cols-pSz); % unpad the output

end
