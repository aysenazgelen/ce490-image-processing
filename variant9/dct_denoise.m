function [Y, sigma, avgK] = dct_denoise(I, p, K, stride, C, sigma)
if nargin < 2 || isempty(p), p = 7; end
if nargin < 3 || isempty(K), K = 196; end
if nargin < 4 || isempty(stride), stride = 1; end
if nargin < 5 || isempty(C), C = 1.15; end

D = odct_dict(p, K);
X = double(I);
Y = zeros(size(X));
nc = size(X, 3);
s = zeros(nc, 1);
k = zeros(nc, 1);

for c = 1:nc
    if nargin < 6 || isempty(sigma)
        s(c) = estimate_noise(X(:,:,c));
    else
        s(c) = sigma;
    end
    [Y(:,:,c), k(c)] = denoise_patches(X(:,:,c), D, s(c), p, stride, C);
end

Y = cast(min(max(Y, 0), 255), class(I));
sigma = mean(s);
avgK = mean(k);
end

function D = odct_dict(p, K)
k = sqrt(K);
D1 = zeros(p, k);
for j = 0:k-1
    v = cos((0:p-1)' * j * pi / k);
    if j > 0
        v = v - mean(v);
    end
    D1(:, j+1) = v / norm(v);
end
D = zeros(p^2, K);
c = 0;
for i = 1:k
    for j = 1:k
        c = c + 1;
        atom = D1(:, j) * D1(:, i)';
        D(:, c) = atom(:) / norm(atom(:));
    end
end
end

function sigma = estimate_noise(X)
X = X(1:2*floor(end/2), 1:2*floor(end/2));
HH = (X(1:2:end,1:2:end) - X(1:2:end,2:2:end) - X(2:2:end,1:2:end) + X(2:2:end,2:2:end)) / 2;
sigma = median(abs(HH(:))) / 0.6745;
end

function [Y, avgK] = denoise_patches(X, D, sigma, p, stride, C)
[h, w] = size(X);
n = p^2;
err = sqrt(n) * C * sigma;
kmax = floor(n/2);
Y = zeros(h, w);
W = zeros(h, w);
nnzTotal = 0;
cnt = 0;
rows = unique([1:stride:h-p+1, h-p+1]);
cols = unique([1:stride:w-p+1, w-p+1]);
for i = rows
    for j = cols
        P = X(i:i+p-1, j:j+p-1);
        b = P(:);
        mu = mean(b);
        a = my_OMP(D, b - mu, kmax, err);
        Y(i:i+p-1, j:j+p-1) = Y(i:i+p-1, j:j+p-1) + reshape(D*a + mu, p, p);
        W(i:i+p-1, j:j+p-1) = W(i:i+p-1, j:j+p-1) + 1;
        nnzTotal = nnzTotal + nnz(a);
        cnt = cnt + 1;
    end
end
Y = Y ./ W;
avgK = nnzTotal / cnt;
end

function x = my_OMP(A, b, kmax, err)
m = size(A, 2);
x = zeros(m, 1);
r = b;
S = [];
k = 0;
norm2sqA = sum(A.^2, 1)';
while k < kmax && norm(r) > err
    k = k + 1;
    atr = A' * r;
    e = norm(r)^2 - atr.^2 ./ norm2sqA;
    e(S) = inf;
    [~, j0] = min(e);
    S = [S j0];
    As = A(:, S);
    w = (As' * As) \ (As' * b);
    x = zeros(m, 1);
    x(S) = w;
    r = b - As * w;
end
end
