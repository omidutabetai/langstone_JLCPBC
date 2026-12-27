% 5.76GHz ピラミッドホーン検証 (Antenna Toolbox)
% 1) 形状確認 -> 2) 利得 -> 3) S11 -> 4) プローブ長と位置の掃引
clear; close all;
c = 299792458; f0 = 5.76e9; lam = c/f0;

%% 寸法 [m]
wg_a = 40.39e-3; wg_b = 20.19e-3;   % WR-159 内寸
ap_a = 120e-3;   ap_b = 95e-3;      % 開口 (H面 x E面)
wg_len = 35e-3;  flare_len = 90e-3;
probe_pos = 17e-3;                  % 背面からのプローブ位置
probe_len = 12e-3;                  % プローブ長 (掃引で調整)

h = horn;
h.Length = wg_len;  h.Width = wg_a;  h.Height = wg_b;
h.FlareLength = flare_len;  h.FlareWidth = ap_a;  h.FlareHeight = ap_b;
h.FeedHeight = probe_len;   h.FeedWidth = 1.3e-3;
h.FeedOffset = [-(wg_len/2 - probe_pos), 0];   % 負 = 背面側(要確認)

%% 1) 形状確認: プローブが背面から17mm、広い面の中央にあるか
figure; show(h); title('geometry (check feed position)');

%% 2) 利得 (PEC・無損失の理想値)
figure; pattern(h, f0);
D = pattern(h, f0, 0, 0);
fprintf('boresight directivity: %.2f dBi (hand calc: 15.3 dBi)\n', D);
figure; patternElevation(h, f0, 0); title('Elevation cut az=0');
figure; patternAzimuth(h, f0, 0);   title('Azimuth cut el=0');

%% 3) S11 (5.0-6.5GHz)
mesh(h, 'MaxEdgeLength', lam/8);
freq = linspace(5.0e9, 6.5e9, 16);
figure; returnLoss(h, freq);

%% 4) プローブ長・位置の掃引 (時間がかかる: 各点で解析)
fs = [5.5e9 5.76e9 6.0e9];
lens = [9 10 11 12 13 14]*1e-3;
poss = [15 16 17 18 19]*1e-3;
S11 = nan(numel(lens), numel(poss));
for i = 1:numel(lens)
    for j = 1:numel(poss)
        g = h;
        g.FeedHeight = lens(i);
        g.FeedOffset = [-(wg_len/2 - poss(j)), 0];
        try
            s = sparameters(g, fs);
            tmp = 20*log10(abs(squeeze(rfparam(s,1,1))));
            S11(i,j) = tmp(2);                         % 5.76GHz
        catch ME
            warning('len=%.0f pos=%.0f: %s', lens(i)*1e3, poss(j)*1e3, ME.message);
        end
    end
end
T = array2table(S11, 'VariableNames', compose('pos%gmm', round(poss*1e3)), ...
    'RowNames', compose('len%gmm', round(lens*1e3)));
disp('S11 @5.76GHz [dB] (行: プローブ長, 列: 背面からの位置)'); disp(T);
[m, k] = min(S11(:)); [i, j] = ind2sub(size(S11), k);
fprintf('best: len=%.0fmm pos=%.0fmm  S11=%.1f dB\n', lens(i)*1e3, poss(j)*1e3, m);