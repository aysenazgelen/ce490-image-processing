% RUN_COMPARISON  Compare candidate "third methods" added to Pipeline 3
% (median -> DCT/OMP -> Laplacian sharpen) on all test images.
%
% Variants:
%   P3 baseline
%   Midpoint 3x3        after median / after DCT / after the final sharpen
%   Geometric mean 3x3  after median / after DCT / after the final sharpen
%   Gaussian HPF        replaces the Laplacian sharpen
%   Blur -> Laplacian   added after Pipeline 3   (blur-then-sharpen, version A)
%   Unsharp masking     added after Pipeline 3   (blur-then-sharpen, version B)
%
% Stage 1 tunes the parameters of the last three on mean PSNR (fast metrics only).
% Stage 2 computes all 7 metrics (PSNR, MSE, SSIM, MS-SSIM, BRISQUE, NIQE, PIQE).
%
% Saves in results/:
%   tuning_*.csv               stage 1 grids
%   comparison_summary.csv/.xlsx  mean of each metric per variant
%   per_image_metrics.xlsx     one sheet per variant (Table 2 layout)
%   crops/                     kodim01 crop of each variant

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'pipeline3'));   % step1/2/3, dct_denoise, compute_metrics
imgDir = fullfile(here, '..', 'project_images');
resDir = fullfile(here, 'results');
cropDir = fullfile(resDir, 'crops');
if ~exist(cropDir, 'dir'); mkdir(cropDir); end

d = dir(fullfile(imgDir, 'degraded', 'degraded_*.png'));
nImg = numel(d);
sigma = 10; cLap = 0.8; ws = 3;
cropRows = 1:260; cropCols = 1:380;

% ---------------- stage 1: precompute + tune ----------------
ghpfGrid = {[40 80 160 320], [0.6 1.0 1.5 2.0]};   % D0, k
blapGrid = {[0.75 1 1.25 1.5], [0.8 1.5 2.5 4.0]};  % blur std, Laplacian c
usmGrid  = {[2 3 5 8], [0.1 0.2 0.3 0.6]};      % blur std, k

names = strings(nImg,1);
C = struct('cln', {}, 'med', {}, 'dct', {}, 'dctMid', {}, 'dctGeo', {});
tG = zeros(nImg, 4, 4); tB = zeros(nImg, 4, 4); tU = zeros(nImg, 4, 4);
t0 = tic;
for i = 1:nImg
    base = erase(d(i).name, 'degraded_');
    [~, names(i)] = fileparts(base);
    deg = im2double(imread(fullfile(d(i).folder, d(i).name)));
    cln = imread(fullfile(imgDir, 'clean', base));

    med = step1_median(deg, 3, 2);
    C(i).cln = cln;
    C(i).med = med;
    C(i).dct = step2_dct_omp(med, sigma);
    C(i).dctMid = step2_dct_omp(midpoint_filter(med, ws), sigma);
    C(i).dctGeo = step2_dct_omp(geometric_mean_filter(med, ws), sigma);
    p3 = step3_sharpen(C(i).dct, cLap);

    for a = 1:4
        for b = 1:4
            tG(i,a,b) = psnr(im2uint8(gaussian_highpass_sharpen(C(i).dct, ghpfGrid{1}(a), ghpfGrid{2}(b))), cln);
            tB(i,a,b) = psnr(im2uint8(blur_then_laplacian(p3, blapGrid{1}(a), blapGrid{2}(b))), cln);
            tU(i,a,b) = psnr(im2uint8(unsharp_mask(p3, usmGrid{1}(a), usmGrid{2}(b))), cln);
        end
    end
    fprintf('stage 1: %s (%.0fs)\n', names(i), toc(t0));
end

[bestG, tabG] = pick_best(tG, ghpfGrid, {'D0', 'k'});
[bestB, tabB] = pick_best(tB, blapGrid, {'blur_sigma', 'lap_c'});
[bestU, tabU] = pick_best(tU, usmGrid,  {'blur_sigma', 'k'});
writetable(tabG, fullfile(resDir, 'tuning_gaussian_hpf.csv'));
writetable(tabB, fullfile(resDir, 'tuning_blur_then_laplacian.csv'));
writetable(tabU, fullfile(resDir, 'tuning_unsharp_mask.csv'));
fprintf('\nBest Gaussian HPF:      D0=%g, k=%g\n', bestG);
fprintf('Best blur->Laplacian:   blur sigma=%g, c=%g\n', bestB);
fprintf('Best unsharp masking:   blur sigma=%g, k=%g\n\n', bestU);

% ---------------- stage 2: all metrics ----------------
variants = {
    'P3_baseline',              @(c) step3_sharpen(c.dct, cLap)
    'midpoint_after_median',    @(c) step3_sharpen(c.dctMid, cLap)
    'midpoint_after_dct',       @(c) step3_sharpen(midpoint_filter(c.dct, ws), cLap)
    'midpoint_after_sharpen',   @(c) midpoint_filter(step3_sharpen(c.dct, cLap), ws)
    'geomean_after_median',     @(c) step3_sharpen(c.dctGeo, cLap)
    'geomean_after_dct',        @(c) step3_sharpen(geometric_mean_filter(c.dct, ws), cLap)
    'geomean_after_sharpen',    @(c) geometric_mean_filter(step3_sharpen(c.dct, cLap), ws)
    'gaussian_hpf_instead_lap', @(c) gaussian_highpass_sharpen(c.dct, bestG(1), bestG(2))
    'P3_blur_then_laplacian',   @(c) blur_then_laplacian(step3_sharpen(c.dct, cLap), bestB(1), bestB(2))
    'P3_unsharp_mask',          @(c) unsharp_mask(step3_sharpen(c.dct, cLap), bestU(1), bestU(2))
};
nV = size(variants, 1);
metricNames = {'PSNR', 'MSE', 'SSIM', 'MS_SSIM', 'BRISQUE', 'NIQE', 'PIQE'};
R = zeros(nImg, 7, nV);

for i = 1:nImg
    for v = 1:nV
        out = im2uint8(variants{v,2}(C(i)));
        m = compute_metrics(out, C(i).cln);
        R(i,:,v) = [m.PSNR m.MSE m.SSIM m.MS_SSIM m.BRISQUE m.NIQE m.PIQE];
        if names(i) == "kodim01"
            imwrite(out(cropRows, cropCols, :), fullfile(cropDir, sprintf('%02d_%s.png', v, variants{v,1})));
        end
    end
    if names(i) == "kodim01"
        imwrite(C(i).cln(cropRows, cropCols, :), fullfile(cropDir, '00_clean.png'));
    end
    fprintf('stage 2: %s (%.0fs)\n', names(i), toc(t0));
end

% ---- per-image sheets (Table 2 layout) ----
xlsFile = fullfile(resDir, 'per_image_metrics.xlsx');
if exist(xlsFile, 'file'); delete(xlsFile); end
for v = 1:nV
    T = array2table([R(:,:,v); mean(R(:,:,v), 1)], 'VariableNames', metricNames);
    T = addvars(T, [names; "Average"], 'Before', 1, 'NewVariableNames', 'TestImage');
    writetable(T, xlsFile, 'Sheet', variants{v,1});
end

% ---- summary ----
avg = squeeze(mean(R, 1))';                 % nV x 7
S = array2table(avg, 'VariableNames', metricNames);
S = addvars(S, string(variants(:,1)), 'Before', 1, 'NewVariableNames', 'Variant');
S.dPSNR_vs_P3 = S.PSNR - S.PSNR(1);
S.dSSIM_vs_P3 = S.SSIM - S.SSIM(1);
writetable(S, fullfile(resDir, 'comparison_summary.csv'));
writetable(S, fullfile(resDir, 'comparison_summary.xlsx'));

fprintf('\n=== Mean metrics over %d images (higher better: PSNR, SSIM, MS-SSIM; lower better: MSE, BRISQUE, NIQE, PIQE) ===\n', nImg);
disp(S);
fprintf('Total time %.0fs\n', toc(t0));

% ---------------- local functions ----------------
function [best, T] = pick_best(scores, grid, labels)
mp = squeeze(mean(scores, 1));             % grid of mean PSNR
[A, B] = ndgrid(grid{1}, grid{2});
T = table(A(:), B(:), mp(:), 'VariableNames', [labels, {'mean_psnr_db'}]);
T = sortrows(T, 'mean_psnr_db', 'descend');
best = [T{1,1} T{1,2}];
end
