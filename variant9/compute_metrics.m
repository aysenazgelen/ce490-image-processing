function m = compute_metrics(out,ref)
% Metrics for Table 2 (out = enhanced image, ref = clean image, both uint8).
% Full-reference: PSNR (dB), MSE (0-255), SSIM, MS-SSIM -> compared with ref
% No-reference:   BRISQUE, NIQE, PIQE (lower = better)  -> enhanced image only

m.PSNR = psnr(out,ref);
m.MSE = mean((double(out) - double(ref)).^2,"all");
m.SSIM = ssim(out,ref);
m.MS_SSIM = multissim(out,ref);
m.BRISQUE = brisque(out);
m.NIQE = niqe(out);
m.PIQE = piqe(out);

end
