outDir = '/private/tmp/claude-501/-Users-aysenazgelen-Documents-MATLAB-490proj/be3d5c9e-bf2f-4cae-acdc-4e796de68ef3/scratchpad/configs';
degDir = 'project_images/degraded';
cleanDir = 'project_images/clean';
name = 'kodim01';
deg = im2double(imread(fullfile(degDir, ['degraded_' name '.png'])));
cln = im2double(imread(fullfile(cleanDir, [name '.png'])));

cropRows = 1:260; cropCols = 1:380;

% Candidate 1: bigger smoothing window, much lighter sharpen
medOut = median_denoise(deg, 3, 2);
cand1 = laplacian_sharpen(geometric_mean(medOut, 9), 0.15);

% Candidate 2: bigger/more median (edge-preserving), light sharpen, no extra mean stage
medBig = median_denoise(deg, 5, 3);
cand2 = laplacian_sharpen(medBig, 0.25);

% Candidate 3: bigger median + modest geometric mean + light sharpen
cand3 = laplacian_sharpen(geometric_mean(medBig, 5), 0.2);

imwrite(cand1(cropRows,cropCols,:), fullfile(outDir, 'I_cand1_geo9_c0.15_crop.png'));
imwrite(cand2(cropRows,cropCols,:), fullfile(outDir, 'J_cand2_med5x3_c0.25_crop.png'));
imwrite(cand3(cropRows,cropCols,:), fullfile(outDir, 'K_cand3_med5x3_geo5_c0.2_crop.png'));

fprintf('cand1 (geo9,c0.15)        PSNR=%.3f SSIM=%.4f\n', psnr(cand1,cln), ssim(cand1,cln));
fprintf('cand2 (med5x3,c0.25)      PSNR=%.3f SSIM=%.4f\n', psnr(cand2,cln), ssim(cand2,cln));
fprintf('cand3 (med5x3+geo5,c0.2)  PSNR=%.3f SSIM=%.4f\n', psnr(cand3,cln), ssim(cand3,cln));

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
