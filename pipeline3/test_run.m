% TEST_RUN  Run Pipeline 3 on one image, show the image after each step,
% and print the metrics of the final image.
% Change imgName to try another image.

imgName = 'kodim01';

here = fileparts(mfilename('fullpath'));
imgDir = fullfile(here, '..', 'project_images');
deg = imread(fullfile(imgDir, 'degraded', ['degraded_' imgName '.png']));
cln = imread(fullfile(imgDir, 'clean', [imgName '.png']));

t = tic;
[final, steps, info] = pipeline3(deg);
fprintf('Pipeline 3 on %s: %.1f s  (sigma=%g, %.2f atoms/patch)\n', ...
    imgName, toc(t), info.sigma, info.avgK);

% ---- image after each step ----
figure('Name', ['Pipeline 3 - ' imgName], 'Position', [50 50 1500 650]);
tiledlayout(2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile; imshow(cln);           title('Original (clean)');
nexttile; imshow(deg);           title(sprintf('Degraded input  PSNR=%.2f dB', psnr(deg, cln)));
nexttile; imshow(steps.median);  title(sprintf('Step 1: median 3x3 x2  PSNR=%.2f dB', psnr(im2uint8(steps.median), cln)));
nexttile; imshow(steps.dct);     title(sprintf('Step 2: DCT/OMP (\\sigma=%g)  PSNR=%.2f dB', info.sigma, psnr(im2uint8(steps.dct), cln)));
nexttile; imshow(final);         title(sprintf('Step 3: sharpen c=0.8 (final)  PSNR=%.2f dB', psnr(final, cln)));
nexttile; imshowpair(final, cln, 'montage'); title('Final vs original');

% ---- metrics of the final image ----
m = compute_metrics(final, cln);
fprintf('\nEnhanced image statistics for %s:\n', imgName);
fprintf('  PSNR    = %.4f dB\n', m.PSNR);
fprintf('  MSE     = %.4f\n',    m.MSE);
fprintf('  SSIM    = %.4f\n',    m.SSIM);
fprintf('  MS-SSIM = %.4f\n',    m.MS_SSIM);
fprintf('  BRISQUE = %.4f\n',    m.BRISQUE);
fprintf('  NIQE    = %.4f\n',    m.NIQE);
fprintf('  PIQE    = %.4f\n',    m.PIQE);
