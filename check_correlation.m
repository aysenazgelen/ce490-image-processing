degDir = 'project_images/degraded';
cleanDir = 'project_images/clean';
d = dir(fullfile(degDir, 'degraded_*.png'));

acc = zeros(5,5);
n = 0;
for i = 1:numel(d)
    base = erase(d(i).name, 'degraded_');
    deg = im2double(imread(fullfile(degDir, d(i).name)));
    cln = im2double(imread(fullfile(cleanDir, base)));
    if size(deg,3)==3; deg = rgb2gray(deg); end
    if size(cln,3)==3; cln = rgb2gray(cln); end
    resid = deg - cln;
    resid(abs(resid) > 0.45) = 0; % drop impulses

    v = var(resid(:));
    for dr = 0:4
        for dc = 0:4
            if dr==0 && dc==0; continue; end
            a = resid(1:end-dr, 1:end-dc);
            b = resid(1+dr:end, 1+dc:end);
            c = mean(a(:).*b(:)) / v;
            acc(dr+1, dc+1) = acc(dr+1, dc+1) + c;
        end
    end
    n = n + 1;
end
acc = acc / n;
acc(1,1) = 1;
disp('Normalized spatial autocorrelation of residual noise (rows=dRow, cols=dCol, 0..4):');
disp(acc);
