outDir = '/private/tmp/claude-501/-Users-aysenazgelen-Documents-MATLAB-490proj/be3d5c9e-bf2f-4cae-acdc-4e796de68ef3/scratchpad/samples';
if ~exist(outDir, 'dir')
    mkdir(outDir);
end

cleanDir = 'project_images/clean';
degDir = 'project_images/degraded';

samples = {'kodim01.png', 'kodim08.png', 'kodim17.png'};

medWs = 3; medPasses = 2;
sharpenC = 0.8;

for si = 1:numel(samples)
    base = samples{si};
    [~, name] = fileparts(base);
    deg = im2double(imread(fullfile(degDir, ['degraded_' base])));
    cln = im2double(imread(fullfile(cleanDir, base)));

    medOut = median_denoise(deg, medWs, medPasses);

    p1 = laplacian_sharpen(arithmetic_mean(medOut, 3), sharpenC);
    p2 = laplacian_sharpen(geometric_mean(medOut, 3), sharpenC);

    imwrite(deg, fullfile(outDir, [name '_1_degraded.png']));
    imwrite(medOut, fullfile(outDir, [name '_2_median.png']));
    imwrite(p1, fullfile(outDir, [name '_3_pipeline1.png']));
    imwrite(p2, fullfile(outDir, [name '_4_pipeline2.png']));
    imwrite(cln, fullfile(outDir, [name '_5_clean.png']));

    fprintf('%s: PSNR deg=%.2f median=%.2f p1=%.2f p2=%.2f\n', name, ...
        psnr(deg,cln), psnr(medOut,cln), psnr(p1,cln), psnr(p2,cln));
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
