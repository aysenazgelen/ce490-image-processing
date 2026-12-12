function m = compute_metrics(enh, ref)
% COMPUTE_METRICS  Metrics for the "Enhanced Image Statistics" table.
%
%   enh - enhanced image (uint8)
%   ref - clean reference image (uint8)
%
% Full-reference (compared with ref):
%   PSNR (dB, higher better), MSE (0-255 scale, lower better),
%   SSIM and MS-SSIM (0..1, higher better)
% No-reference (enhanced image only, lower = better perceived quality):
%   BRISQUE, NIQE, PIQE

enh = im2uint8(enh);
ref = im2uint8(ref);

m.PSNR    = psnr(enh, ref);
m.MSE     = immse(double(enh), double(ref));
m.SSIM    = ssim(enh, ref);
m.MS_SSIM = multissim(enh, ref);
m.BRISQUE = brisque(enh);
m.NIQE    = niqe(enh);
m.PIQE    = piqe(enh);
end
