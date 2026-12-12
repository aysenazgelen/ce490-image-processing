function tune_median()
cleanDir = 'project_images/clean';
degDir = 'project_images/degraded';
d = dir(fullfile(degDir, 'degraded_*.png'));

configs = {
    {3, 1}, {3, 2}, {3, 3}, {5, 1}, {5, 2}
};

for ci = 1:numel(configs)
    ws = configs{ci}{1};
    passes = configs{ci}{2};
    psnrs = zeros(numel(d),1);
    for i = 1:numel(d)
        degName = d(i).name;
        base = erase(degName, 'degraded_');
        deg = im2double(imread(fullfile(degDir, degName)));
        cln = im2double(imread(fullfile(cleanDir, base)));
        out = deg;
        for p = 1:passes
            for ch = 1:size(out,3)
                out(:,:,ch) = medfilt2(out(:,:,ch), [ws ws], 'symmetric');
            end
        end
        psnrs(i) = psnr(out, cln);
    end
    fprintf('window=%dx%d passes=%d -> mean PSNR=%.3f dB\n', ws, ws, passes, mean(psnrs));
end
end
