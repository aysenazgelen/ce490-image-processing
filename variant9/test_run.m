clear all; close all; clc;

% Runs variant 9 on one image, shows the image after each step and
% prints the metrics of the final image. Change "name" to try another image.

name = "kodim01";

in = imread("../project_images/degraded/degraded_" + name + ".png");
ref = imread("../project_images/clean/" + name + ".png");

tic;
[out,steps,info] = main(in);
toc;

figure;
subplot(241); imshow(ref); title("Original (clean)");
subplot(242); imshow(in); title("Degraded  " + sprintf("%.2f dB",psnr(in,ref)));
subplot(243); imshow(uint8(steps.median)); title("Step 1: median  " + sprintf("%.2f dB",psnr(uint8(steps.median),ref)));
subplot(244); imshow(uint8(steps.dct)); title("Step 2: DCT/OMP  " + sprintf("%.2f dB",psnr(uint8(steps.dct),ref)));
subplot(245); imshow(uint8(steps.sharpen1)); title("Step 3: Laplacian  " + sprintf("%.2f dB",psnr(uint8(steps.sharpen1),ref)));
subplot(246); imshow(uint8(steps.blur)); title("Step 4: Gaussian blur  " + sprintf("%.2f dB",psnr(uint8(steps.blur),ref)));
subplot(247); imshow(out); title("Step 5: Laplacian (final)  " + sprintf("%.2f dB",psnr(out,ref)));
subplot(248); imshowpair(out,ref,"montage"); title("Final vs original");

m = compute_metrics(out,ref);

fprintf("\n%s: sigma = %g, %.2f atoms/patch\n",name,info.sigma,info.avgK);
fprintf("PSNR    = %.4f dB\n",m.PSNR);
fprintf("MSE     = %.4f\n",m.MSE);
fprintf("SSIM    = %.4f\n",m.SSIM);
fprintf("MS-SSIM = %.4f\n",m.MS_SSIM);
fprintf("BRISQUE = %.4f\n",m.BRISQUE);
fprintf("NIQE    = %.4f\n",m.NIQE);
fprintf("PIQE    = %.4f\n",m.PIQE);
