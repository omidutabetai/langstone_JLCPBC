% 追加掃引: プローブ位置 9-15mm, 長さ 11.5-13mm (5.76GHz の S11)
clear; close all;
c = 299792458; lam = c/5.76e9;
wg_len = 35e-3;
h = horn;
h.Length = wg_len;  h.Width = 40.39e-3;  h.Height = 20.19e-3;
h.FlareLength = 90e-3;  h.FlareWidth = 120e-3;  h.FlareHeight = 95e-3;
h.FeedWidth = 1.3e-3;

lens = [11.5 12 12.5 13]*1e-3;
poss = [9 10 11 12 13 14 15]*1e-3;
fs = 5.76e9;
S11 = nan(numel(lens), numel(poss));
for i = 1:numel(lens)
    for j = 1:numel(poss)
        g = h;
        g.FeedHeight = lens(i);
        g.FeedOffset = [-(wg_len/2 - poss(j)), 0];
        try
            s = sparameters(g, fs);
            S11(i,j) = 20*log10(abs(rfparam(s,1,1)));
        catch ME
            warning('len=%.1f pos=%.1f: %s', lens(i)*1e3, poss(j)*1e3, ME.message);
        end
    end
end
T = array2table(S11, 'VariableNames', compose('pos%gmm', poss*1e3), ...
    'RowNames', compose('len%gmm', lens*1e3));
disp('S11 @5.76GHz [dB]'); disp(T);
[m, k] = min(S11(:)); [i, j] = ind2sub(size(S11), k);
fprintf('best: len=%.1fmm pos=%.1fmm  S11=%.1f dB\n', lens(i)*1e3, poss(j)*1e3, m);

% 最良点の帯域特性 (5.0-6.5GHz)
g = h; g.FeedHeight = lens(i); g.FeedOffset = [-(wg_len/2 - poss(j)), 0];
figure; returnLoss(g, linspace(5.0e9, 6.5e9, 16));
title(sprintf('len=%.1fmm pos=%.1fmm', lens(i)*1e3, poss(j)*1e3));
