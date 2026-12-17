clear all; close all; clc;

% Runs variant 9 on all test images and fills Table 2
% (PSNR, MSE, SSIM, MS-SSIM, BRISQUE, NIQE, PIQE + average).
% Saves results/table2_enhanced_stats.csv/.xlsx and the enhanced images.

if ~exist("results/images","dir"); mkdir("results/images"); end

files = dir("../project_images/degraded/degraded_*.png");
nImg = numel(files);

names = strings(nImg,1);
M = zeros(nImg,7);

for k = 1:nImg
    name = erase(files(k).name,["degraded_",".png"]);

    in = imread("../project_images/degraded/" + files(k).name);
    ref = imread("../project_images/clean/" + name + ".png");

    out = main(in);
    imwrite(out,"results/images/" + name + ".png");

    m = compute_metrics(out,ref);
    names(k) = name;
    M(k,:) = [m.PSNR m.MSE m.SSIM m.MS_SSIM m.BRISQUE m.NIQE m.PIQE];

    fprintf("%s  PSNR = %.3f  SSIM = %.4f\n",name,m.PSNR,m.SSIM);
end

T = array2table([M; mean(M,1)],"VariableNames",["PSNR","MSE","SSIM","MS_SSIM","BRISQUE","NIQE","PIQE"]);
T = addvars(T,[names; "Average"],Before=1,NewVariableNames="TestImage");

writetable(T,"results/table2_enhanced_stats.csv");
writetable(T,"results/table2_enhanced_stats.xlsx");

disp(T);
