% TEST_PIPELINE3  Configuration tests for Pipeline 3 (median -> DCT/OMP -> sharpen),
% the Pipeline 3 counterpart of test_configs / isolate_grain / balance_test /
% make_samples. All scores are means over ALL images (not just kodim01).
%
% Outputs (outputs/pipeline3_tests/):
%   sigma_sharpen_sweep.csv  - sigma x sharpen-c grid (median 3x3, 2 passes)
%   median_sweep.csv         - median config at sigma=10, c=0.8
%   controls.csv             - auto-sigma variants and plain mean-filter controls
%   crops/                   - kodim01 crops (same region as test_configs)
%   samples/                 - degraded / median / P3 / clean for 3 sample images

cleanDir = 'project_images/clean';
degDir = 'project_images/degraded';
outDir = fullfile('outputs', 'pipeline3_tests');
cropDir = fullfile(outDir, 'crops');
sampDir = fullfile(outDir, 'samples');
for dd = {outDir, cropDir, sampDir}
    if ~exist(dd{1}, 'dir'); mkdir(dd{1}); end
end

d = dir(fullfile(degDir, 'degraded_*.png'));
nImg = numel(d);

sigmas = [5 7.5 10 12.5 15];
cs = [0 0.3 0.8];
medCfgs = {3,1; 3,2; 3,3; 5,2};
cropRows = 1:260; cropCols = 1:380;
samples = {'kodim01', 'kodim08', 'kodim17'};

gridP = zeros(nImg, numel(sigmas), numel(cs));
gridS = zeros(nImg, numel(sigmas), numel(cs));
gridK = zeros(nImg, numel(sigmas));
medP = zeros(nImg, size(medCfgs,1));
medS = zeros(nImg, size(medCfgs,1));
ctrlNames = {'auto_sigma_after_median_c0.8', 'auto_sigma_from_degraded_c0.8', ...
             'median+arith3_c0.8 (P1)', 'median+arith5_c0.8', 'median+arith7_c0.8', ...
             'median+arith7_c0.3', 'median_only_c0.8'};
ctrlP = zeros(nImg, numel(ctrlNames));
ctrlS = zeros(nImg, numel(ctrlNames));

tAll = tic;
for i = 1:nImg
    degName = d(i).name;
    base = erase(degName, 'degraded_');
    [~, name] = fileparts(base);
    deg = im2double(imread(fullfile(degDir, degName)));
    cln = im2double(imread(fullfile(cleanDir, base)));
    med = median_denoise(deg, 3, 2);

    % --- sigma x sharpen grid ---
    for si = 1:numel(sigmas)
        [Y, ~, gridK(i,si)] = dct_denoise(med*255, [], [], [], [], sigmas(si));
        o = Y / 255;
        for ci = 1:numel(cs)
            sh = laplacian_sharpen(o, cs(ci));
            gridP(i,si,ci) = psnr(sh, cln);
            gridS(i,si,ci) = ssim(sh, cln);
            if strcmp(name, 'kodim01')
                tag = sprintf('sig%g_c%.1f', sigmas(si), cs(ci));
                imwrite(sh(cropRows,cropCols,:), fullfile(cropDir, ['P3_' tag '_crop.png']));
            end
        end
    end

    % --- median config sweep (sigma=10, c=0.8) ---
    for mi = 1:size(medCfgs,1)
        m2 = median_denoise(deg, medCfgs{mi,1}, medCfgs{mi,2});
        sh = laplacian_sharpen(dct_denoise(m2*255, [], [], [], [], 10)/255, 0.8);
        medP(i,mi) = psnr(sh, cln); medS(i,mi) = ssim(sh, cln);
    end

    % --- controls ---
    ctrl = cell(1, numel(ctrlNames));
    ctrl{1} = laplacian_sharpen(dct_denoise(med*255)/255, 0.8);
    [~, sDeg] = dct_denoise(deg*255);                     % sigma estimated on degraded image
    ctrl{2} = laplacian_sharpen(dct_denoise(med*255, [], [], [], [], sDeg)/255, 0.8);
    ctrl{3} = laplacian_sharpen(arithmetic_mean(med, 3), 0.8);
    ctrl{4} = laplacian_sharpen(arithmetic_mean(med, 5), 0.8);
    ctrl{5} = laplacian_sharpen(arithmetic_mean(med, 7), 0.8);
    ctrl{6} = laplacian_sharpen(arithmetic_mean(med, 7), 0.3);
    ctrl{7} = laplacian_sharpen(med, 0.8);
    for k = 1:numel(ctrl)
        ctrlP(i,k) = psnr(ctrl{k}, cln); ctrlS(i,k) = ssim(ctrl{k}, cln);
    end

    % --- crops and samples ---
    if strcmp(name, 'kodim01')
        imwrite(deg(cropRows,cropCols,:), fullfile(cropDir, '0_degraded_crop.png'));
        imwrite(cln(cropRows,cropCols,:), fullfile(cropDir, '9_clean_crop.png'));
        imwrite(ctrl{5}(cropRows,cropCols,:), fullfile(cropDir, 'ctrl_arith7_c0.8_crop.png'));
    end
    if any(strcmp(name, samples))
        p3 = laplacian_sharpen(dct_denoise(med*255, [], [], [], [], 10)/255, 0.8);
        imwrite(deg, fullfile(sampDir, [name '_1_degraded.png']));
        imwrite(med, fullfile(sampDir, [name '_2_median.png']));
        imwrite(p3,  fullfile(sampDir, [name '_3_pipeline3.png']));
        imwrite(cln, fullfile(sampDir, [name '_4_clean.png']));
    end
    fprintf('%s done (%.0fs elapsed)\n', name, toc(tAll));
end

% ---- tables ----
[S_, C_] = ndgrid(sigmas, cs);
gridTab = table(S_(:), C_(:), reshape(mean(gridP,1), [], 1), reshape(mean(gridS,1), [], 1), ...
    'VariableNames', {'sigma', 'sharpen_c', 'mean_psnr_db', 'mean_ssim'});
gridTab = sortrows(gridTab, 'mean_psnr_db', 'descend');
writetable(gridTab, fullfile(outDir, 'sigma_sharpen_sweep.csv'));

medNames = cellfun(@(w,p) sprintf('%dx%d_x%d', w, w, p), medCfgs(:,1), medCfgs(:,2), 'UniformOutput', false);
medTab = table(string(medNames), mean(medP,1)', mean(medS,1)', ...
    'VariableNames', {'median_config', 'mean_psnr_db', 'mean_ssim'});
writetable(medTab, fullfile(outDir, 'median_sweep.csv'));

ctrlTab = table(string(ctrlNames(:)), mean(ctrlP,1)', mean(ctrlS,1)', ...
    'VariableNames', {'method', 'mean_psnr_db', 'mean_ssim'});
writetable(ctrlTab, fullfile(outDir, 'controls.csv'));

fprintf('\n=== Sigma x sharpen sweep (median 3x3 x2), mean over %d images ===\n', nImg);
disp(gridTab);
fprintf('Mean atoms/patch per sigma: '); fprintf('%g:%.2f  ', [sigmas; mean(gridK,1)]); fprintf('\n');
fprintf('\n=== Median config sweep (sigma=10, c=0.8) ===\n'); disp(medTab);
fprintf('\n=== Controls ===\n'); disp(ctrlTab);
fprintf('Total time %.0fs\n', toc(tAll));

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

function out = laplacian_sharpen(img, c)
h = fspecial('laplacian', 0.2);
f = @(ch) ch - c * imfilter(ch, h, 'symmetric');
out = apply_per_channel(img, f);
out = min(max(out, 0), 1);
end
