% RUN_TABLE  Run Pipeline 3 on all test images and build Table 2
% ("Enhanced Image Statistics"): PSNR, MSE, SSIM, MS-SSIM, BRISQUE, NIQE, PIQE
% per image plus the average.
%
% Saves:
%   results/table2_enhanced_stats.csv  (and .xlsx)
%   results/images/<name>.png          final enhanced images

here = fileparts(mfilename('fullpath'));
imgDir = fullfile(here, '..', 'project_images');
resDir = fullfile(here, 'results');
outImgDir = fullfile(resDir, 'images');
if ~exist(outImgDir, 'dir'); mkdir(outImgDir); end

d = dir(fullfile(imgDir, 'degraded', 'degraded_*.png'));
nImg = numel(d);
names = strings(nImg, 1);
M = zeros(nImg, 7);

for i = 1:nImg
    base = erase(d(i).name, 'degraded_');
    [~, name] = fileparts(base);
    deg = imread(fullfile(d(i).folder, d(i).name));
    cln = imread(fullfile(imgDir, 'clean', base));

    final = pipeline3(deg);
    imwrite(final, fullfile(outImgDir, [name '.png']));

    m = compute_metrics(final, cln);
    names(i) = name;
    M(i,:) = [m.PSNR m.MSE m.SSIM m.MS_SSIM m.BRISQUE m.NIQE m.PIQE];
    fprintf('%s  PSNR=%.3f  SSIM=%.4f\n', name, m.PSNR, m.SSIM);
end

vars = {'PSNR', 'MSE', 'SSIM', 'MS_SSIM', 'BRISQUE', 'NIQE', 'PIQE'};
T = array2table([M; mean(M, 1)], 'VariableNames', vars);
T = addvars(T, [names; "Average"], 'Before', 1, 'NewVariableNames', 'TestImage');

writetable(T, fullfile(resDir, 'table2_enhanced_stats.csv'));
writetable(T, fullfile(resDir, 'table2_enhanced_stats.xlsx'));

fprintf('\n=== Table 2: Enhanced Image Statistics (Pipeline 3) ===\n');
disp(T);
