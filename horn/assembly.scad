// 5.76GHz パラボラ 組立確認用 (単位 mm)。同じフォルダの3つのSCADを読み込む。
// F5(プレビュー)で見る。F6(レンダー)は重いので、見るだけならF5でよい。
use <dish_quarter_lug_fast.scad>;     // module quarter()
use <feed_conical_split.scad>;        // module halfA(), halfB()

// ---- 表示の切り替え (1=表示, 0=非表示) ----
SHOW_DISH  = [1,1,1,1];   // 皿1〜4。0にすると中のリブが見える
SHOW_FEED  = 1;
SHOW_STRUT = 1;
SHOW_CABLE = 1;           // 給電線(セミリジッド同軸の取り回し例)
CUT_FEED   = 0;           // 1にするとホーンの半分(B)を消して、内側を見せる

// ---- 設計値 (strut.scad / dish_quarter_lug_fast.scad と同じ) ----
D=380; FD=0.5; T=2.0;
R=D/2; f=FD*D;
PC_BACK = 12;             // 位相中心を焦点に合わせるための仮の値(開口面を焦点より皿側へ)
PIN_R_IN=8; PIN_UP=3;     // 皿側ピン
FEED_PIN_R=29; FEED_PIN_Z=46;   // ホーン側ピン (軸からの距離, 開口面からの高さ)
STRUT_W=12; STRUT_TH=6; STRUT_PIN_D=3.4;

function top(r) = r*r/(4*f);
A = [R-PIN_R_IN, top(R)+PIN_UP];      // 皿側ピン (半径, 高さ)
B = [FEED_PIN_R, f-PC_BACK+FEED_PIN_Z];   // ホーン側ピン
L = norm([A[0]-B[0], A[1]-B[1]]);

color_dish = ["#9fb4cc", "#8499b3"];

module dish() {
  for (k=[0:3]) if (SHOW_DISH[k])
    color(color_dish[k%2]) rotate([0,0,90*k]) quarter();
  // quarter() は放物面の座標そのもの(頂点の殻の上面が z=0)。印刷用の持ち上げは入っていない。
}

module strut1() {
  // 板の長さ方向を A→B に、厚み方向を接線方向に向ける
  translate([A[0],0,A[1]]) rotate([0,atan2(B[1]-A[1], A[0]-B[0]),0]) rotate([90,0,0]) translate([0,0,-STRUT_TH/2])
    difference() {
      hull() { cylinder(d=STRUT_W,h=STRUT_TH,$fn=48); translate([-L,0,0]) cylinder(d=STRUT_W,h=STRUT_TH,$fn=48); }
      translate([0,0,-1]) cylinder(d=STRUT_PIN_D,h=STRUT_TH+2,$fn=32);
      translate([-L,0,-1]) cylinder(d=STRUT_PIN_D,h=STRUT_TH+2,$fn=32);
    }
}
module struts() {
  for (k=[0:3]) color("#4f9d69") rotate([0,0,45+90*k]) strut1();
}

module feed() {
  translate([0,0,f-PC_BACK]) {
    color("#e8903a") halfA();
    if (!CUT_FEED) color("#d97a1f") halfB();
  }
}


// ---- 給電線: 0.086インチ(外径2.2mm)セミリジッド同軸の取り回し例 ----
// ホーン側面(+x、背面内壁から24.5mm)から出て、45°の支柱に沿って皿の縁まで降り、縁の外側のSMAへ。
// 実際の経路・固定(結束バンドの位置など)は組んでから決める。
CABLE_D = 2.2;
PROBE_Z_G = f - PC_BACK + (38+42) - 24.5;     // プローブ穴の高さ (開口面からの背面内壁 80mm − 24.5mm)
function cp(r,a,off,z) = [r*cos(a)-off*sin(a), r*sin(a)+off*cos(a), z];
cable_pts = [
  cp(21,   0, 0, PROBE_Z_G),            // ホーンの穴から出る
  cp(36,   0, 0, PROBE_Z_G),            // +x方向へまっすぐ(穴の向きに沿う)
  cp(38,  45, 6, B[1]-2),               // 45°の支柱のすぐ横(接線方向に6mm)へ
  cp(A[0], 45, 6, A[1]),                // 支柱に沿って皿の縁の耳のそばまで
  cp(R+22, 45, 6, A[1]-2)               // 縁の外へ(ここにSMAコネクタ)
];
module cable() {
  color("#222") for (i=[0:len(cable_pts)-2])
    hull() { translate(cable_pts[i]) sphere(d=CABLE_D,$fn=16); translate(cable_pts[i+1]) sphere(d=CABLE_D,$fn=16); }
  // SMAコネクタ(目印)
  color("#c9a227") translate(cable_pts[len(cable_pts)-1]) rotate([0,90,45]) cylinder(d=6.5,h=14,$fn=24);
}

if (SHOW_CABLE) cable();
if (SHOW_FEED)  feed();
if (SHOW_STRUT) struts();
dish();
