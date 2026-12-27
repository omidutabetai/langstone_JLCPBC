// 5.76GHz 給電ホーン (パラボラ f/D=0.5 用)  単位 mm
// WR-159 の導波管部は検証済みのホーンと同じ(プローブ: 背面の内側から10mm、長さ11.5mm)。
// フレアだけを短く・小さくして、皿の縁(半角53°)の照度を約 -11dB にする。
// 内側寸法が基準、壁を外側へ足す。出力は背面を下にする(サポート不要)。

wg_a = 40.39;     // 導波管 内側の幅 (H面)
wg_b = 20.19;     // 導波管 内側の高さ (E面)
ap_a = 64;        // 開口 内側の幅 (H面)
ap_b = 48;        // 開口 内側の高さ (E面)
wg_len = 35;      // 導波管の直線部
flare_len = 70;   // フレアの長さ
wall = 2.5;       // 壁の厚み
back = 3;         // 背面板の厚み
probe_pos = 10;   // プローブ位置(背面の内側から)
probe_d = 2.3;    // プローブ用の穴径(ケーブル直付け用)

module taper(w1, h1, w2, h2, L) {
    hull() {
        translate([-w1/2, -h1/2, 0]) cube([w1, h1, 0.01]);
        translate([-w2/2, -h2/2, L]) cube([w2, h2, 0.01]);
    }
}

module horn_outer() {
    translate([-(wg_a+2*wall)/2, -(wg_b+2*wall)/2, -back])
        cube([wg_a+2*wall, wg_b+2*wall, wg_len+back]);
    translate([0, 0, wg_len])
        taper(wg_a+2*wall, wg_b+2*wall, ap_a+2*wall, ap_b+2*wall, flare_len);
}

module horn_inner() {
    translate([-wg_a/2, -wg_b/2, 0]) cube([wg_a, wg_b, wg_len+0.01]);
    translate([0, 0, wg_len])
        taper(wg_a, wg_b, ap_a, ap_b, flare_len + 0.02);
}

difference() {
    horn_outer();
    horn_inner();
    // プローブの穴: 広い面(+Y側)の片側の壁だけ。中央・背面の内側から probe_pos
    translate([0, 0, probe_pos]) rotate([-90, 0, 0])
        cylinder(d = probe_d, h = wg_b/2 + wall + 1, $fn = 40);
}
