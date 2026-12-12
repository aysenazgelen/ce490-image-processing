function diagnose_noise()
cleanDir = 'project_images/clean';
degDir = 'project_images/degraded';

d = dir(fullfile(degDir, 'degraded_*.png'));
nImg = numel(d);

allResid = [];
meanVarPairsMean = [];
meanVarPairsVar = [];
fracSaltPepper = zeros(nImg,1);
periodicScore = zeros(nImg,1);

for i = 1:nImg
    degName = d(i).name;
    base = erase(degName, 'degraded_');
    cleanPath = fullfile(cleanDir, base);
    degPath = fullfile(degDir, degName);

    deg = im2double(imread(degPath));
    cln = im2double(imread(cleanPath));

    if size(deg,3) == 3
        deg = rgb2gray(deg);
    end
    if size(cln,3) == 3
        cln = rgb2gray(cln);
    end

    resid = deg - cln;
    allResid = [allResid; resid(:)]; %#ok<AGROW>

    % fraction of pixels that look like salt & pepper (extreme residual)
    extreme = abs(resid) > 0.45;
    fracSaltPepper(i) = mean(extreme(:));

    % local mean/var relationship on a non-extreme mask, block-wise
    nonExtreme = ~extreme;
    blockSz = 16;
    [H,W] = size(deg);
    for r = 1:blockSz:H-blockSz
        for c = 1:blockSz:W-blockSz
            blkD = deg(r:r+blockSz-1, c:c+blockSz-1);
            blkC = cln(r:r+blockSz-1, c:c+blockSz-1);
            blkMaskExtreme = extreme(r:r+blockSz-1, c:c+blockSz-1);
            if mean(blkMaskExtreme(:)) > 0.02
                continue; % skip blocks contaminated by impulse noise
            end
            m = mean(blkC(:));
            v = var(blkD(:) - blkC(:));
            meanVarPairsMean(end+1) = m; %#ok<AGROW>
            meanVarPairsVar(end+1) = v; %#ok<AGROW>
        end
    end

    % periodicity check: look at FFT magnitude of residual (excluding impulses)
    residClean = resid;
    residClean(extreme) = 0;
    F = fftshift(fft2(residClean));
    mag = abs(F);
    mag(round(end/2)-2:round(end/2)+2, round(end/2)-2:round(end/2)+2) = 0; % zero out DC region
    periodicScore(i) = max(mag(:)) / (median(mag(:)) + eps);
end

fprintf('=== Residual (degraded - clean) stats over non-impulse pixels ===\n');
nonImpulseResid = allResid(abs(allResid) <= 0.45);
fprintf('mean: %.5f\n', mean(nonImpulseResid));
fprintf('std:  %.5f\n', std(nonImpulseResid));
mu = mean(nonImpulseResid); sigma = std(nonImpulseResid);
skew = mean(((nonImpulseResid-mu)/sigma).^3);
kurt = mean(((nonImpulseResid-mu)/sigma).^4);
fprintf('skewness: %.4f\n', skew);
fprintf('kurtosis: %.4f (Gaussian=3)\n', kurt);

fprintf('\n=== Fraction of pixels flagged as impulse (|resid|>0.45) per image ===\n');
for i = 1:nImg
    fprintf('%s: %.4f%%\n', d(i).name, 100*fracSaltPepper(i));
end
fprintf('Mean impulse fraction: %.4f%%\n', 100*mean(fracSaltPepper));

fprintf('\n=== Variance vs local brightness (mean) correlation ===\n');
cc = corrcoef(meanVarPairsMean(:), meanVarPairsVar(:));
fprintf('corr(mean, var) = %.4f  (near 0 => additive/signal-independent; strongly positive => multiplicative/signal-dependent)\n', ...
    cc(1,2));

fprintf('\n=== Periodicity score (max/median FFT magnitude, excluding DC) ===\n');
for i = 1:nImg
    fprintf('%s: %.2f\n', d(i).name, periodicScore(i));
end
fprintf('Mean periodicity score: %.2f (large spikes >> rest would indicate periodic noise)\n', mean(periodicScore));

histogram(nonImpulseResid, 100);
title('Histogram of residual noise (non-impulse pixels)');
saveas(gcf, 'noise_residual_histogram.png');

end
