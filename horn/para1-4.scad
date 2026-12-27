// 5.76GHz パラボラ 1/4 パーツ (単位 mm)
// 放物面 z = r^2/(4f) の1/4扇形。反射面は上面、裏は縦リブの格子で底面(z=0)まで届く。
// 同じものを4個出力し、直線縁のフランジをM3で締めて直径Dの皿にする。

D  = 380;      // 皿の直径 (1/4 が 220x200 に収まる上限は約390)
FD = 0.5;      // f/D
T  = 2.4;      // 反射面の殻の厚み(法線方向)
RIB = 2.4;     // リブの厚み
FL = 4;        // 継ぎ手フランジの厚み
HOLE = 3.4;    // M3 通し穴
RIB_STEP = 15; // 放射状リブの角度ピッチ [deg]
HOLE_X = [80, 125, 165];   // フランジのM3穴位置 (中心から)
N = 96;        // 断面の分割数

// --- 支柱用クレビス(二股)耳: 各1/4の45°位置、縁リブの内側に立てる ---
EAR_T   = 3.5;   // 耳の板厚
EAR_GAP = 6.6;   // 耳の間隔 (支柱厚6mm + 0.6 すき間)
PIN_D   = 3.4;   // M3 ピン穴
PIN_R_IN = 8;    // 縁から内側へのピン位置 [mm]
PIN_UP   = 3;    // 縁上面からのピン高さ [mm]

R = D / 2;
f = FD * D;
RINGS = [R*0.25, R*0.5, R*0.75];   // 同心リブの半径 (外周リブは別に付く)

function top(r) = r*r / (4*f);
function low(r) = top(r) - T / cos(atan(r / (2*f)));
zb = low(0);                       // 底面の高さ (頂点の殻の下面)
H  = top(R) - zb + 5;              // リブの高さ (上面で切るので余裕を見る)

// 殻の断面 (r, z): 上面と、法線方向に T だけ下の面
module profile_shell() {
    polygon(concat(
        [for (i = [0:N])    [R*i/N, top(R*i/N)]],
        [for (i = [N:-1:0]) [R*i/N, low(R*i/N)]]
    ));
}
// 底面から上面までの充填断面 (リブを上面で切るため)
module profile_fill() {
    polygon(concat(
        [[0, zb], [R, zb]],
        [for (i = [N:-1:0]) [R*i/N, top(R*i/N)]]
    ));
}

module quarter() {
    difference() {
        union() {
            // 反射面の殻
            rotate_extrude(angle = 90, $fn = 256) profile_shell();
            // 支柱用の耳 2枚 (殻の上に立てる。縁リブ R-2.4..R に食い込ませる)
            rotate([0, 0, 45]) for (sgn = [-1, 1])
                translate([R - 16, sgn > 0 ? EAR_GAP/2 : -EAR_GAP/2 - EAR_T, top(R) - 12])
                    cube([15.5, EAR_T, 24]);
            // リブとフランジ (上面より上は切り落とす)
            intersection() {
                rotate_extrude(angle = 90, $fn = 256) profile_fill();
                union() {
                    // 放射状リブ
                    for (a = [0 : RIB_STEP : 90])
                        rotate([0, 0, a]) translate([0, -RIB/2, zb])
                            cube([R + 2, RIB, H]);
                    // 同心リブ + 外周リブ
                    for (r = concat(RINGS, [R - RIB/2]))
                        translate([0, 0, zb]) difference() {
                            cylinder(h = H, r = r + RIB/2, $fn = 256);
                            translate([0, 0, -1])
                                cylinder(h = H + 2, r = r - RIB/2, $fn = 256);
                        }
                    // 継ぎ手フランジ (x軸縁 / y軸縁)
                    translate([0, 0, zb]) cube([R, FL, H]);
                    translate([0, 0, zb]) cube([FL, R, H]);
                }
            }
        }
        // 耳のピン穴 (接線方向 = 45°方向に直交)
        rotate([0, 0, 45]) translate([R - PIN_R_IN, -20, top(R) + PIN_UP])
            rotate([-90, 0, 0]) cylinder(d = PIN_D, h = 40, $fn = 32);
        // M3 穴: 殻の下面と底面の中間の高さ
        for (x = HOLE_X) {
            zc = (zb + low(x)) / 2;
            translate([x, -2, zc]) rotate([-90, 0, 0])
                cylinder(d = HOLE, h = FL + 4, $fn = 32);
            translate([-2, x, zc]) rotate([0, 90, 0])
                cylinder(d = HOLE, h = FL + 4, $fn = 32);
        }
    }
}

// 底面を z=0 に合わせる (そのままベッドに置ける)
translate([0, 0, -zb]) quarter();

// 確認用: 4個を組んだ姿は、下の行の先頭の // を外す
// for (a = [0:90:270]) rotate([0, 0, a]) translate([0, 0, -zb]) quarter();