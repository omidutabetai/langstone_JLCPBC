% 給電ホーン検証 (Antenna Toolbox): 5.76GHz
% 1) 指向性 2) 皿の縁(半角53.13°)での照度 3) S11 4) プローブ長・位置の簡易掃引
clear; close all;
c = 299792458; f0 = 5.76e9; lam = c/f0;

wg_a = 40.39e-3; wg_b = 20.19e-3;     % WR-159
ap_a = 64e-3;    ap_b = 48e-3;        % 開口 (H面 x E面)
wg_len = 35e-3;  flare_len = 70e-3;
probe_pos = 10e-3; probe_len = 11.5e-3;

h = horn;
h.Length = wg_len;  h.Width = wg_a;  h.Height = wg_b;
h.FlareLength = flare_len;  h.FlareWidth = ap_a;  h.FlareHeight = ap_b;
h.FeedHeight = probe_len;   h.FeedWidth = 1.3e-3;
h.FeedOffset = [-(wg_len/2 - probe_pos), 0];    % 負 = 背面側 (確認済み)

%% 1) 形状
figure; show(h); title('feed horn');

%% 2) 指向性と縁の照度 (目標: 縁で約 -10〜-12dB、両断面でそろう)
D0 = pattern(h, f0, 0, 0);
fprintf('boresight directivity: %.2f dBi (手計算の目安: 約11dBi)\n', D0);
ang = -90:1:90;
Dcut1 = squeeze(pattern(h, f0, ang, 0));   % 方位断面 (elevation=0)
Dcut2 = squeeze(pattern(h, f0, 0, ang));   % 仰角断面 (azimuth=0)
edge = 53.13;                              % f/D=0.5 の皿の縁の半角
fprintf('縁(±%.1f°)の照度 [dB]  断面1: %.1f / %.1f   断面2: %.1f / %.1f\n', edge, ...
    interp1(ang, Dcut1(:)-D0, -edge), interp1(ang, Dcut1(:)-D0, edge), ...
    interp1(ang, Dcut2(:)-D0, -edge), interp1(ang, Dcut2(:)-D0, edge));
figure; plot(ang, Dcut1-D0, ang, Dcut2-D0); grid on; ylim([-30 0]);
xline(-edge,'--'); xline(edge,'--'); yline(-10,':');
xlabel('angle [deg]'); ylabel('relative directivity [dB]');
legend('cut 1 (az)', 'cut 2 (el)'); title('feed pattern vs dish edge');

%% 3) S11
figure; returnLoss(h, linspace(5.0e9, 6.5e9, 16));

%% 4) プローブ長・位置の簡易掃引 (フレアを変えたので再確認。15点)
lens = [10.5 11 11.5 12 12.5]*1e-3;
poss = [9 10 11]*1e-3;
S11 = nan(numel(lens), numel(poss));
for i = 1:numel(lens)
    for j = 1:numel(poss)
        g = h;
        g.FeedHeight = lens(i);
        g.FeedOffset = [-(wg_len/2 - poss(j)), 0];
        try
            s = sparameters(g, f0);
            S11(i,j) = 20*log10(abs(squeeze(rfparam(s,1,1))));
        catch ME
            warning('len=%.1f pos=%.0f: %s', lens(i)*1e3, poss(j)*1e3, ME.message);
        end
    end
end
T = array2table(S11, 'VariableNames', compose('pos%gmm', round(poss*1e3)), ...
    'RowNames', compose('len%gmm', lens*1e3));
disp('S11 @5.76GHz [dB]'); disp(T);
[m, k] = min(S11(:)); [i, j] = ind2sub(size(S11), k);
fprintf('best: len=%.1fmm pos=%.0fmm  S11=%.1f dB\n', lens(i)*1e3, poss(j)*1e3, m);
