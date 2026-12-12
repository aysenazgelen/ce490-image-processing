cleanDir = 'project_images/clean';
degDir = 'project_images/degraded';
outRoot = 'outputs';

p1Dir = fullfile(outRoot, 'pipeline1_arithmetic_mean');
p2Dir = fullfile(outRoot, 'pipeline2_geometric_mean');
p3Dir = fullfile(outRoot, 'pipeline3_dct_omp');
resDir = fullfile(outRoot, 'results');
diagDir = fullfile(outRoot, 'diagnosis');

for dd = {p1Dir, p2Dir, p3Dir, resDir, diagDir}
    if ~exist(dd{1}, 'dir'); mkdir(dd{1}); end
end

d = dir(fullfile(degDir, 'degraded_*.png'));
nImg = numel(d);

medWs = 3; medPasses = 2;
sharpenC = 0.8;

rows = {};
p1PsnrAll = zeros(nImg,1); p1SsimAll = zeros(nImg,1);
p2PsnrAll = zeros(nImg,1); p2SsimAll = zeros(nImg,1);
p3PsnrAll = zeros(nImg,1); p3SsimAll = zeros(nImg,1);

for i = 1:nImg
    degName = d(i).name;
    base = erase(degName, 'degraded_');
    [~, name] = fileparts(base);
    deg = im2double(imread(fullfile(degDir, degName)));
    cln = im2double(imread(fullfile(cleanDir, base)));

    medOut = median_denoise(deg, medWs, medPasses);

    p1 = laplacian_sharpen(arithmetic_mean(medOut, 3), sharpenC);
    p2 = laplacian_sharpen(geometric_mean(medOut, 3), sharpenC);
    p3 = laplacian_sharpen(dct_stage_cached(medOut, name), sharpenC);

    imwrite(p1, fullfile(p1Dir, [name '.png']));
    imwrite(p2, fullfile(p2Dir, [name '.png']));
    imwrite(p3, fullfile(p3Dir, [name '.png']));

    p1PsnrAll(i) = psnr(p1, cln); p1SsimAll(i) = ssim(p1, cln);
    p2PsnrAll(i) = psnr(p2, cln); p2SsimAll(i) = ssim(p2, cln);
    p3PsnrAll(i) = psnr(p3, cln); p3SsimAll(i) = ssim(p3, cln);

    rows(end+1,:) = {name, p1PsnrAll(i), p1SsimAll(i), p2PsnrAll(i), p2SsimAll(i), p3PsnrAll(i), p3SsimAll(i)}; %#ok<SAGROW>
    fprintf('Saved outputs for %s\n', name);
end

perImageTab = cell2table(rows, 'VariableNames', ...
    {'image', 'pipeline1_psnr', 'pipeline1_ssim', 'pipeline2_psnr', 'pipeline2_ssim', 'pipeline3_psnr', 'pipeline3_ssim'});
writetable(perImageTab, fullfile(resDir, 'per_image_results.csv'));

summaryTab = table(["pipeline1_arithmetic_mean"; "pipeline2_geometric_mean"; "pipeline3_dct_omp"], ...
    [mean(p1PsnrAll); mean(p2PsnrAll); mean(p3PsnrAll)], [mean(p1SsimAll); mean(p2SsimAll); mean(p3SsimAll)], ...
    'VariableNames', {'pipeline', 'mean_psnr_db', 'mean_ssim'});
writetable(summaryTab, fullfile(resDir, 'summary_results.csv'));

% Full method sweep table from pipeline1_results.mat (produced by run_pipelines.m)
if exist('pipeline1_results.mat', 'file')
    S = load('pipeline1_results.mat');
    methodNames = S.methods(:,1);
    meanPsnr = mean(S.psnrTab,1)';
    meanSsim = mean(S.ssimTab,1)';
    sweepTab = table(string(methodNames), meanPsnr, meanSsim, ...
        'VariableNames', {'method', 'mean_psnr_db', 'mean_ssim'});
    sweepTab = sortrows(sweepTab, 'mean_psnr_db', 'descend');
    writetable(sweepTab, fullfile(resDir, 'full_sweep_results.csv'));
end

% Copy diagnosis evidence and report assets if present
if exist('noise_residual_histogram.png', 'file')
    copyfile('noise_residual_histogram.png', fullfile(diagDir, 'noise_residual_histogram.png'));
end
if exist('report_assets', 'dir')
    copyfile('report_assets', fullfile(outRoot, 'report_assets'));
end

fprintf('\nDone. Pipeline 1 mean PSNR=%.3f dB SSIM=%.4f\n', mean(p1PsnrAll), mean(p1SsimAll));
fprintf('Done. Pipeline 2 mean PSNR=%.3f dB SSIM=%.4f\n', mean(p2PsnrAll), mean(p2SsimAll));
fprintf('Done. Pipeline 3 mean PSNR=%.3f dB SSIM=%.4f\n', mean(p3PsnrAll), mean(p3SsimAll));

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

function out = laplacian_sharpen(img, c)
h = fspecial('laplacian', 0.2);
f = @(ch) ch - c * imfilter(ch, h, 'symmetric');
out = apply_per_channel(img, f);
out = min(max(out, 0), 1);
end
