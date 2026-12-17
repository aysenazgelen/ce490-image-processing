% MAKE_SIDE_BY_SIDE  Side-by-side crops of the variants whose mean PSNR is
% above 25 dB, plus the degraded input and the clean original.
% Each tile is labelled with that image's own PSNR.
% Saves results/side_by_side_<image>.png

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'pipeline3'));
imgDir = fullfile(here, '..', 'project_images');
resDir = fullfile(here, 'results');

% image name, crop rows, crop cols
shots = {
    'kodim01', 60:259, 1:300      % stone wall + windows (texture)
    'kodim23', 150:349, 40:339    % left parrot's face (fine detail + edges)
};

for s = 1:size(shots, 1)
    name = shots{s,1}; r = shots{s,2}; c = shots{s,3};
    deg = im2double(imread(fullfile(imgDir, 'degraded', ['degraded_' name '.png'])));
    cln = imread(fullfile(imgDir, 'clean', [name '.png']));

    dct = step2_dct_omp(step1_median(deg, 3, 2), 10);
    p3  = step3_sharpen(dct, 0.8);

    tiles = {
        'Degraded input',                 deg
        '1  Baseline',                    p3
        '6  Geometric mean after DCT',    step3_sharpen(geometric_mean_filter(dct, 3), 0.8)
        '7  Geometric mean after sharpen', geometric_mean_filter(p3, 3)
        '8  Gaussian HPF instead of Lap.', gaussian_highpass_sharpen(dct, 80, 1)
        '9  Blur -> Laplacian',           blur_then_laplacian(p3, 1.5, 2.5)
        '10 Unsharp masking',             unsharp_mask(p3, 3, 0.2)
        'Clean original',                 cln
    };

    imgs = cell(1, size(tiles, 1));
    for t = 1:size(tiles, 1)
        I = im2uint8(tiles{t,2});
        label = tiles{t,1};
        if ~strcmp(label, 'Clean original')
            label = sprintf('%s  (%.2f dB)', label, psnr(I, cln));
        end
        crop = I(r, c);
        crop = insertText(crop, [3 3], label, 'FontSize', 13, 'BoxOpacity', 0.75, ...
            'BoxColor', 'white', 'TextColor', 'black');
        imgs{t} = crop;
    end
    m = imtile(imgs, 'GridSize', [2 4], 'BorderSize', 5, 'BackgroundColor', 'w');
    imwrite(m, fullfile(resDir, ['side_by_side_' name '.png']));
    fprintf('saved side_by_side_%s.png\n', name);
end
