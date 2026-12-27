// 5.76GHz ピラミッドホーン(内側寸法が基準)
// 単位: mm

wg_a = 40.39;     // 導波管 内側の幅
wg_b = 20.19;     // 導波管 内側の高さ
ap_a = 120;       // 開口 内側の幅
ap_b = 95;        // 開口 内側の高さ
wg_len = 35;      // 導波管の直線部(仮)
flare_len = 90;   // ホーン部の長さ
wall = 2.5;       // 壁の厚み
back = 3;         // 背面板の厚み
probe_pos = 17;   // プローブ位置(背面から)
probe_d = 1.3;    // プローブ穴の径(SMAに合わせて変更)

// 角錐台の内側または外側を作る(z方向に長さL)
module taper(w1, h1, w2, h2, L) {
    hull() {
        translate([-w1/2, -h1/2, 0]) cube([w1, h1, 0.01]);
        translate([-w2/2, -h2/2, L]) cube([w2, h2, 0.01]);
    }
}

module horn_outer() {
    // 導波管部
    translate([-(wg_a+2*wall)/2, -(wg_b+2*wall)/2, -back])
        cube([wg_a+2*wall, wg_b+2*wall, wg_len+back]);
    // ホーン部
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
    // 給電プローブの穴(広い面の中央、背面から probe_pos)
    translate([0, 0, probe_pos]) rotate([90, 0, 0])
        cylinder(d = probe_d, h = wg_b + 2*wall + 2, center = true, $fn = 40);
}