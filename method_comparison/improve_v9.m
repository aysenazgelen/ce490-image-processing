% IMPROVE_V9  Experiments to raise the scores of variant 9 (blur -> Laplacian).
% Current variant 9: median 3x3 x2 -> DCT (sigma 10, C 1.15, stride 2)
%                    -> Laplacian c=0.8 -> Gaussian blur 1.5 -> Laplacian c=2.5
% Prints mean PSNR / SSIM over all images for each experiment.
function improve_v9()

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'pipeline3'));
imgDir = fullfile(here, '..', 'project_images');
d = dir(fullfile(imgDir, 'degraded', 'degraded_*.png'));
nImg = numel(d);

v9  = @(x) blur_then_laplacian(step3_sharpen(x, 0.8), 1.5, 2.5);   % current
bl  = @(x, sb, c) blur_then_laplacian(x, sb, c);                     % without first Laplacian

names = {}; P = []; S = [];
    function add(i, name, out, cln)
        k = find(strcmp(names, name));
        if isempty(k); names{end+1} = name; k = numel(names); end
        out = im2uint8(out);
        P(i,k) = psnr(out, cln); S(i,k) = ssim(out, cln);
    end

t0 = tic;
for i = 1:nImg
    base = erase(d(i).name, 'degraded_');
    deg = im2double(imread(fullfile(d(i).folder, d(i).name)));
    cln = imread(fullfile(imgDir, 'clean', base));

    med  = step1_median(deg, 3, 2);
    dct10 = step2_dct_omp(med, 10);

    % A. current variant 9
    add(i, 'A  current v9', v9(dct10), cln);

    % B. drop the first Laplacian (DCT -> blur -> Laplacian)
    for sb = [1 1.5 2]
        for c = [1.5 2.5 4]
            add(i, sprintf('B  no 1st Lap, blur %.1f, c %.1f', sb, c), bl(dct10, sb, c), cln);
        end
    end

    % C. DCT sigma jointly with the blur/sharpen step
    for sg = [7.5 12.5]
        dd = step2_dct_omp(med, sg);
        add(i, sprintf('C  sigma %.1f, current v9', sg), v9(dd), cln);
        add(i, sprintf('C  sigma %.1f, no 1st Lap, blur 1.5 c 2.5', sg), bl(dd, 1.5, 2.5), cln);
    end

    % D. adaptive median (Lecture 08) instead of fixed median
    am = adaptive_median(deg, 7);
    dam = step2_dct_omp(am, 10);
    add(i, 'D  adaptive median, current v9', v9(dam), cln);
    add(i, 'D  adaptive median -> median 3x3 x1, current v9', v9(step2_dct_omp(step1_median(am, 3, 1), 10)), cln);

    % E. DCT error factor C
    for Cf = [1.0 1.3]
        [Y] = dct_denoise(med*255, 7, 196, 2, Cf, 10);
        add(i, sprintf('E  DCT C=%.2f, current v9', Cf), v9(Y/255), cln);
    end

    % F. DCT stride 1 (every patch position, more averaging)
    Y1 = dct_denoise(med*255, 7, 196, 1, 1.15, 10);
    add(i, 'F  DCT stride 1, current v9', v9(Y1/255), cln);

    fprintf('%s (%.0fs)\n', base, toc(t0));
end

T = table(string(names(:)), mean(P,1)', mean(S,1)', mean(P,1)' - mean(P(:,1)), ...
    'VariableNames', {'experiment', 'mean_psnr', 'mean_ssim', 'dPSNR_vs_v9'});
disp(T);
writetable(T, fullfile(here, 'results', 'improve_v9.csv'));
end

% ---- adaptive median filter (Lecture 08), max window Smax ----
function out = adaptive_median(img, Smax)
out = img;
done = false(size(img));
for s = 3:2:Smax
    zmin = ordfilt2(img, 1, ones(s), 'symmetric');
    zmax = ordfilt2(img, s*s, ones(s), 'symmetric');
    zmed = medfilt2(img, [s s], 'symmetric');
    stageA = (zmed > zmin) & (zmed < zmax) & ~done;          % median is not an impulse
    keep = stageA & (img > zmin) & (img < zmax);             % pixel is not an impulse
    repl = stageA & ~keep;
    out(repl) = zmed(repl);
    done = done | stageA;
end
zmed = medfilt2(img, [Smax Smax], 'symmetric');
out(~done) = zmed(~done);
end
