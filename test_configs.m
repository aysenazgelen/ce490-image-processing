outDir = '/private/tmp/claude-501/-Users-aysenazgelen-Documents-MATLAB-490proj/be3d5c9e-bf2f-4cae-acdc-4e796de68ef3/scratchpad/configs';
if ~exist(outDir, 'dir'); mkdir(outDir); end

degDir = 'project_images/degraded';
cleanDir = 'project_images/clean';
name = 'kodim01';
deg = im2double(imread(fullfile(degDir, ['degraded_' name '.png'])));
cln = im2double(imread(fullfile(cleanDir, [name '.png'])));

medOut = median_denoise(deg, 3, 2);

configs = {
    'A_3x3_c0.8',  @() laplacian_sharpen(geometric_mean(medOut, 3), 0.8)
    'B_5x5_c0.8',  @() laplacian_sharpen(geometric_mean(medOut, 5), 0.8)
    'C_5x5_c0.3',  @() laplacian_sharpen(geometric_mean(medOut, 5), 0.3)
    'D_3x3cascade2_c0.3', @() laplacian_sharpen(geometric_mean(geometric_mean(medOut, 3), 3), 0.3)
    'E_7x7_c0.3',  @() laplacian_sharpen(geometric_mean(medOut, 7), 0.3)
};

% crop region showing the grainy wall, same as the published sample
cropRows = 1:260; cropCols = 1:380;

imwrite(deg(cropRows,cropCols,:), fullfile(outDir, '0_degraded_crop.png'));
imwrite(cln(cropRows,cropCols,:), fullfile(outDir, '9_clean_crop.png'));

for ci = 1:size(configs,1)
    tag = configs{ci,1};
    out = configs{ci,2}();
    p = psnr(out, cln); s = ssim(out, cln);
    imwrite(out(cropRows,cropCols,:), fullfile(outDir, [tag '_crop.png']));
    fprintf('%-22s PSNR=%.3f SSIM=%.4f\n', tag, p, s);
end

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
