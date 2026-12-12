function [out, sigma, avgK] = dct_stage_cached(img, name)
% DCT_STAGE_CACHED  Pipeline 3 denoising stage: dct_denoise on a [0,1] image,
% cached to disk so run_pipelines.m and save_outputs.m share one computation.
%
%   img  - double image in [0,1] (output of the median step)
%   name - image name used as cache key, e.g. 'kodim01'
%
% dct_denoise works in the 0..255 range (it clips to 255), so we scale in/out.
% Delete the cache/dct folder to force recomputation (e.g. after changing params).

p = 7; K = 196; stride = 2; C = 1.15;
% Fixed noise sigma (0-255 scale). The automatic wavelet estimate runs on the
% median-filtered image and underestimates the noise (~2 on kodim01), so OMP
% barely denoises. sigma = 10 tested best on kodim01.
sigmaFixed = 10;

cacheDir = fullfile('cache', 'dct');
if ~exist(cacheDir, 'dir'); mkdir(cacheDir); end
tag = sprintf('%s_p%d_K%d_s%d_C%.2f_sig%g.mat', name, p, K, stride, C, sigmaFixed);
cacheFile = fullfile(cacheDir, tag);

if exist(cacheFile, 'file')
    S = load(cacheFile, 'out', 'sigma', 'avgK');
    if isequal(size(S.out), size(img))
        out = S.out; sigma = S.sigma; avgK = S.avgK;
        return;
    end
end

t = tic;
[Y, sigma, avgK] = dct_denoise(img * 255, p, K, stride, C, sigmaFixed);
out = Y / 255;
save(cacheFile, 'out', 'sigma', 'avgK');
fprintf('  dct_denoise %s: sigma=%.2f (0-255 scale), avgK=%.2f, %.1fs\n', ...
    name, sigma, avgK, toc(t));
end
