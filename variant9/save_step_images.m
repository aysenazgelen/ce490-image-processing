clear all; close all; clc;

% Saves the image after every step as a separate full-size PNG (for slides).
% results/step_images/<name>/0_degraded.png ... 5_laplacian2_final.png, 6_clean.png
% Step 1 is saved twice: after median pass 1 (1a) and after pass 2 (1b)

files = dir("../project_images/degraded/degraded_*.png");

for k = 1:numel(files)
    name = erase(files(k).name,["degraded_",".png"]);
    folder = "results/step_images/" + name + "/";
    if ~exist(folder,"dir"); mkdir(folder); end

    in = imread("../project_images/degraded/" + files(k).name);
    ref = imread("../project_images/clean/" + name + ".png");

    [out,steps] = main(in);

    imwrite(in,folder + "0_degraded.png");
    imwrite(uint8(myMedFilt(double(in),3)),folder + "1a_median_pass1.png");
    imwrite(uint8(steps.median),folder + "1b_median_pass2.png");
    imwrite(uint8(steps.dct),folder + "2_dct_omp.png");
    imwrite(uint8(steps.sharpen1),folder + "3_laplacian1.png");
    imwrite(uint8(steps.blur),folder + "4_gaussian_blur.png");
    imwrite(out,folder + "5_laplacian2_final.png");
    imwrite(ref,folder + "6_clean.png");

    fprintf("%s saved\n",name);
end
