clear all; close all; clc;

% For every test image, shows its stages next to each other:
% degraded | step 1 | step 2 | step 3 | step 4 | step 5 | clean
% One figure per image (24 in total), also saved to results/steps/<name>.png

if ~exist("results/steps","dir"); mkdir("results/steps"); end

files = dir("../project_images/degraded/degraded_*.png");

for k = 1:numel(files)
    name = erase(files(k).name,["degraded_",".png"]);

    in = imread("../project_images/degraded/" + files(k).name);
    ref = imread("../project_images/clean/" + name + ".png");

    [out,steps] = main(in);

    p1 = psnr(uint8(steps.median),ref);
    p2 = psnr(uint8(steps.dct),ref);
    p3 = psnr(uint8(steps.sharpen1),ref);
    p4 = psnr(uint8(steps.blur),ref);
    p5 = psnr(out,ref);

    figure("Name",name,"Position",[20 200 2100 380]);
    subplot(171); imshow(in); title(sprintf("Degraded (%.2f dB)",psnr(in,ref)));
    subplot(172); imshow(uint8(steps.median)); title(sprintf("1: Median (%.2f dB)",p1));
    subplot(173); imshow(uint8(steps.dct)); title(sprintf("2: DCT/OMP (%.2f dB)",p2));
    subplot(174); imshow(uint8(steps.sharpen1)); title(sprintf("3: Laplacian (%.2f dB)",p3));
    subplot(175); imshow(uint8(steps.blur)); title(sprintf("4: Gaussian blur (%.2f dB)",p4));
    subplot(176); imshow(out); title(sprintf("5: Laplacian (%.2f dB)",p5));
    subplot(177); imshow(ref); title("Clean original");
    sgtitle(name);

    exportgraphics(gcf,"results/steps/" + name + ".png","Resolution",250);
    fprintf("%s saved\n",name);
end
