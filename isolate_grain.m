outDir = '/private/tmp/claude-501/-Users-aysenazgelen-Documents-MATLAB-490proj/be3d5c9e-bf2f-4cae-acdc-4e796de68ef3/scratchpad/configs';
degDir = 'project_images/degraded';
cleanDir = 'project_images/clean';
name = 'kodim01';
deg = im2double(imread(fullfile(degDir, ['degraded_' name '.png'])));
cln = im2double(imread(fullfile(cleanDir, [name '.png'])));
medOut = median_denoise(deg, 3, 2);

cropRows = 1:260; cropCols = 1:380;

tests = {
    'F_geo5_nosharp',  geometric_mean(medOut, 5)
    'G_geo9_nosharp',  geometric_mean(medOut, 9)
    'H_geo15_nosharp', geometric_mean(medOut, 15)
};
for i = 1:size(tests,1)
    out = tests{i,2};
    imwrite(out(cropRows,cropCols,:), fullfile(outDir, [tests{i,1} '_crop.png']));
    fprintf('%s  PSNR=%.3f SSIM=%.4f\n', tests{i,1}, psnr(out,cln), ssim(out,cln));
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
