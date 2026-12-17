% SAVE_FULL_IMAGES  Full-size (uncropped) outputs of the variants whose mean
% PSNR is above 25 dB, for all 24 images, plus full-size side-by-side figures.
%   results/full_images/<variant>/<name>.png
%   results/full_side_by_side_<name>.png

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'pipeline3'));
imgDir = fullfile(here, '..', 'project_images');
outRoot = fullfile(here, 'results', 'full_images');

variants = {
    '01_baseline',                @(dct, p3) p3
    '06_geomean_after_dct',       @(dct, p3) step3_sharpen(geometric_mean_filter(dct, 3), 0.8)
    '07_geomean_after_sharpen',   @(dct, p3) geometric_mean_filter(p3, 3)
    '08_gaussian_hpf',            @(dct, p3) gaussian_highpass_sharpen(dct, 80, 1)
    '09_blur_then_laplacian',     @(dct, p3) blur_then_laplacian(p3, 1.5, 2.5)
    '10_unsharp_mask',            @(dct, p3) unsharp_mask(p3, 3, 0.2)
};
for v = 1:size(variants, 1)
    if ~exist(fullfile(outRoot, variants{v,1}), 'dir'); mkdir(fullfile(outRoot, variants{v,1})); end
end
figFor = {'kodim01', 'kodim23'};

d = dir(fullfile(imgDir, 'degraded', 'degraded_*.png'));
for i = 1:numel(d)
    base = erase(d(i).name, 'degraded_');
    [~, name] = fileparts(base);
    deg = im2double(imread(fullfile(d(i).folder, d(i).name)));
    cln = imread(fullfile(imgDir, 'clean', base));
    dct = step2_dct_omp(step1_median(deg, 3, 2), 10);
    p3 = step3_sharpen(dct, 0.8);

    tiles = {insertText(im2uint8(deg), [6 6], sprintf('Degraded input (%.2f dB)', psnr(im2uint8(deg), cln)), 'FontSize', 22)};
    for v = 1:size(variants, 1)
        out = im2uint8(variants{v,2}(dct, p3));
        imwrite(out, fullfile(outRoot, variants{v,1}, [name '.png']));
        lbl = sprintf('%s (%.2f dB)', strrep(variants{v,1}, '_', ' '), psnr(out, cln));
        tiles{end+1} = insertText(out, [6 6], lbl, 'FontSize', 22); %#ok<SAGROW>
    end
    tiles{end+1} = insertText(cln, [6 6], 'Clean original', 'FontSize', 22);

    if any(strcmp(name, figFor))
        m = imtile(tiles, 'GridSize', [2 4], 'BorderSize', 8, 'BackgroundColor', 'w');
        imwrite(m, fullfile(here, 'results', ['full_side_by_side_' name '.png']));
    end
    fprintf('%s saved\n', name);
end
