cleanDir = 'project_images/clean';
degDir = 'project_images/degraded';
d = dir(fullfile(degDir, 'degraded_*.png'));
nImg = numel(d);

medWs = 3; medPasses = 2;
sharpenC = 0.8;

% ---- Pipeline 1 candidate methods (applied after the shared median step) ----
methods = {
    'arithmetic_3',   @(x) arithmetic_mean(x, 3)
    'geometric_3',    @(x) geometric_mean(x, 3)
    'harmonic_3',     @(x) harmonic_mean(x, 3)
    'contraharm_Qp1p5',  @(x) contraharmonic_mean(x, 3, 1.5)
    'contraharm_Qm1p5',  @(x) contraharmonic_mean(x, 3, -1.5)
    'midpoint_3',     @(x) midpoint_filter(x, 3)
    'alphatrim_3_d2', @(x) alpha_trimmed_mean(x, 3, 2)
    'alphatrim_3_d4', @(x) alpha_trimmed_mean(x, 3, 4)
    'none',           @(x) x
};

nMethods = size(methods,1);
psnrTab = zeros(nImg, nMethods);
ssimTab = zeros(nImg, nMethods);

for i = 1:nImg
    degName = d(i).name;
    base = erase(degName, 'degraded_');
    deg = im2double(imread(fullfile(degDir, degName)));
    cln = im2double(imread(fullfile(cleanDir, base)));

    medOut = median_denoise(deg, medWs, medPasses);

    for m = 1:nMethods
        denoised = methods{m,2}(medOut);
        sharp = laplacian_sharpen(denoised, sharpenC);
        psnrTab(i,m) = psnr(sharp, cln);
        ssimTab(i,m) = ssim(sharp, cln);
    end
    fprintf('Pipeline1 processed %s\n', degName);
end

fprintf('\n=== Pipeline 1: mean PSNR / SSIM across %d images ===\n', nImg);
for m = 1:nMethods
    fprintf('%-20s  PSNR=%.3f dB   SSIM=%.4f\n', methods{m,1}, mean(psnrTab(:,m)), mean(ssimTab(:,m)));
end
[bestPsnr, bestIdxP] = max(mean(psnrTab,1));
[bestSsim, bestIdxS] = max(mean(ssimTab,1));
fprintf('\nBest by PSNR: %s (%.3f dB)\n', methods{bestIdxP,1}, bestPsnr);
fprintf('Best by SSIM: %s (%.4f)\n', methods{bestIdxS,1}, bestSsim);

save('pipeline1_results.mat', 'psnrTab', 'ssimTab', 'methods', 'd');

% ---- Pipeline 2: hypothesis-driven single method ----
% Diagnosis: residual after median is still impulse-contaminated in a small
% fraction of pixels (median 3x3x2 passes does not fully clean every pixel)
% plus a dominant additive, signal-independent, near-Gaussian component.
% => alpha-trimmed mean filter is the textbook match (handles residual
%    salt-and-pepper + Gaussian jointly), so we commit to it exclusively.
p2Psnr = zeros(nImg,1);
p2Ssim = zeros(nImg,1);
p2d = 4; % trims 2 lowest + 2 highest of the 9 samples in a 3x3 window

for i = 1:nImg
    degName = d(i).name;
    base = erase(degName, 'degraded_');
    deg = im2double(imread(fullfile(degDir, degName)));
    cln = im2double(imread(fullfile(cleanDir, base)));

    medOut = median_denoise(deg, medWs, medPasses);
    denoised = alpha_trimmed_mean(medOut, 3, p2d);
    sharp = laplacian_sharpen(denoised, sharpenC);

    p2Psnr(i) = psnr(sharp, cln);
    p2Ssim(i) = ssim(sharp, cln);
end

fprintf('\n=== Pipeline 2 (guessed noise type -> alpha-trimmed mean, d=%d) ===\n', p2d);
fprintf('Mean PSNR=%.3f dB   Mean SSIM=%.4f\n', mean(p2Psnr), mean(p2Ssim));

save('pipeline2_results.mat', 'p2Psnr', 'p2Ssim', 'p2d', 'd');

% ---- Pipeline 3: median -> DCT sparse-coding denoise (OMP) -> sharpen ----
% Overcomplete DCT dictionary (7x7 patches, 196 atoms), OMP per patch with an
% error threshold set from the wavelet-estimated noise sigma. See dct_denoise.m.
% Results are cached in cache/dct/ (see dct_stage_cached.m).
p3Psnr = zeros(nImg,1);
p3Ssim = zeros(nImg,1);
p3Sigma = zeros(nImg,1);
p3AvgK = zeros(nImg,1);

for i = 1:nImg
    degName = d(i).name;
    base = erase(degName, 'degraded_');
    [~, name] = fileparts(base);
    deg = im2double(imread(fullfile(degDir, degName)));
    cln = im2double(imread(fullfile(cleanDir, base)));

    medOut = median_denoise(deg, medWs, medPasses);
    [denoised, p3Sigma(i), p3AvgK(i)] = dct_stage_cached(medOut, name);
    sharp = laplacian_sharpen(denoised, sharpenC);

    p3Psnr(i) = psnr(sharp, cln);
    p3Ssim(i) = ssim(sharp, cln);
    fprintf('Pipeline3 processed %s\n', degName);
end

fprintf('\n=== Pipeline 3 (median -> DCT/OMP denoise -> sharpen) ===\n');
fprintf('Mean PSNR=%.3f dB   Mean SSIM=%.4f   mean sigma=%.2f   mean atoms/patch=%.2f\n', ...
    mean(p3Psnr), mean(p3Ssim), mean(p3Sigma), mean(p3AvgK));

save('pipeline3_results.mat', 'p3Psnr', 'p3Ssim', 'p3Sigma', 'p3AvgK', 'd');

% ---- local functions ----
function out = apply_per_channel(img, fn)
out = zeros(size(img));
for ch = 1:size(img,3)
    out(:,:,ch) = fn(img(:,:,ch));
end
end

function out = median_denoise(img, ws, passes)
out = img;
f = @(ch) medfilt2(ch, [ws ws], 'symmetric');
for p = 1:passes
    out = apply_per_channel(out, f);
end
end

function out = arithmetic_mean(img, ws)
h = fspecial('average', ws);
f = @(ch) imfilter(ch, h, 'symmetric');
out = apply_per_channel(img, f);
end

function out = geometric_mean(img, ws)
eps_ = 1e-6;
f = @(ch) exp(imfilter(log(ch + eps_), fspecial('average', ws), 'symmetric'));
out = apply_per_channel(img, f);
end

function out = harmonic_mean(img, ws)
eps_ = 1e-6;
f = @(ch) (ws*ws) ./ imfilter(1 ./ (ch + eps_), ones(ws), 'symmetric');
out = apply_per_channel(img, f);
end

function out = contraharmonic_mean(img, ws, Q)
eps_ = 1e-6;
f = @(ch) imfilter((ch+eps_).^(Q+1), ones(ws), 'symmetric') ./ ...
          imfilter((ch+eps_).^Q, ones(ws), 'symmetric');
out = apply_per_channel(img, f);
end

function out = midpoint_filter(img, ws)
f = @(ch) 0.5 * (ordfilt2(ch, ws*ws, ones(ws), 'symmetric') + ...
                  ordfilt2(ch, 1, ones(ws), 'symmetric'));
out = apply_per_channel(img, f);
end

function out = alpha_trimmed_mean(img, ws, dd)
n = ws*ws;
fun = @(x) alpha_trim_cols(x, dd, n);
f = @(ch) colfilt(ch, [ws ws], 'sliding', fun);
out = apply_per_channel(img, f);
end

function y = alpha_trim_cols(x, dd, n)
s = sort(x, 1);
lo = floor(dd/2) + 1;
hi = n - floor(dd/2);
y = mean(s(lo:hi, :), 1);
end

function out = laplacian_sharpen(img, c)
h = fspecial('laplacian', 0.2);
f = @(ch) ch - c * imfilter(ch, h, 'symmetric');
out = apply_per_channel(img, f);
out = min(max(out, 0), 1);
end
