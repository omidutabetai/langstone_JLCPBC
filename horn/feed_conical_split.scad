// 5.76GHz 円錐給電ホーン 2分割版 (E面分割)  単位 mm
// 座標: 開口面 z=0、ホーンは +z へ伸びる(開口は下=皿向き)。E界(プローブ)は x 方向。
// 分割面は y=0 (E界と軸を含む面)。プローブ穴は分割面の上にあり、各半分に半円の溝として入る。
// PART = "A"(y>=0 側) / "B"(y<=0 側, ナットポケット付き) / "PLATE"(印刷配置) / "ASSY"(確認用)
PART = "PLATE";

D_G=36; D_AP=60; L_FL=42; G_LEN=38; WALL=2.5; BACK=3;
PROBE_Z=24.5; PROBE_D=2.3;
COLLAR_Z=46; PIN_R=29; EAR_T=3.5; EAR_GAP=6.6; PIN_D=3.4;
FLT=4;                       // フランジ厚(各半分)
SCREW_Z=[8,40,70];           // M3 の位置 (開口面から)
NUT_AF=5.6; NUT_H=2.7;       // M3 ナットポケット
ZB=L_FL+G_LEN; ZT=ZB+BACK;

function xl(z)= z<L_FL ? 31.5-12*z/L_FL : 19.5;
function xr(z)= z<L_FL ? 41.5-12*z/L_FL : 29.5;
function xc(z)=(xl(z)+xr(z))/2;

module body() difference(){
  rotate_extrude($fn=160) polygon([[0,0],[D_AP/2+WALL,0],[D_G/2+WALL,L_FL],[D_G/2+WALL,ZT],[0,ZT]]);
  rotate_extrude($fn=160) polygon([[0,-1],[D_AP/2,-1],[D_AP/2,0],[D_G/2,L_FL],[D_G/2,ZB],[0,ZB]]);
}
// 支柱ピン用リング(下面=印刷時に下になる側を45°面取り)
module collar() rotate_extrude($fn=96) polygon([[D_G/2+WALL-0.5,COLLAR_Z-9],[24,COLLAR_Z-9],[24,COLLAR_Z+6],[D_G/2+WALL-0.5,COLLAR_Z+9.5]]);
// 耳: (半径, z) 断面、印刷時の下側(z大)を45°の斜面に
module ear() for(sgn=[-1,1])
  translate([0, sgn>0?EAR_GAP/2:-EAR_GAP/2-EAR_T,0]) rotate([90,0,0]) translate([0,0,-EAR_T])
    linear_extrude(EAR_T) polygon([[20,COLLAR_Z-9],[PIN_R+6,COLLAR_Z-9],[PIN_R+6,COLLAR_Z+2],[20,COLLAR_Z+17]]);
module ears() for(a=[45:90:315]) rotate([0,0,a]) ear();
// フランジ(±x、y=-FLT..FLT)
module flange(){ for(s=[-1,1]) scale([s,1,1]) rotate([90,0,0]) translate([0,0,-FLT])
  linear_extrude(2*FLT) polygon([[xl(0),0],[xr(0),0],[xr(L_FL),L_FL],[xr(ZT),ZT],[xl(ZT),ZT],[xl(L_FL),L_FL]]); }
// 注: rotate([90,0,0]) で (x,z)->(x,?) になるので polygon の第2座標が z になる

module whole() difference(){
  union(){ body(); collar(); ears(); flange(); }
  // 空洞 (collar/flange が食い込んだ分を抜く)
  rotate_extrude($fn=160) polygon([[0,-1],[D_AP/2,-1],[D_AP/2,0],[D_G/2,L_FL],[D_G/2,ZB],[0,ZB]]);
  // 支柱ピン穴
  for(a=[45:90:315]) rotate([0,0,a]) translate([PIN_R,-10,COLLAR_Z]) rotate([-90,0,0]) cylinder(d=PIN_D,h=20,$fn=32);
  // プローブ穴 (+x, y=0 を中心 → 分割面で半割り)
  translate([0,0,ZB-PROBE_Z]) rotate([0,90,0]) cylinder(d=PROBE_D,h=D_G/2+WALL+9,$fn=32);
  // M3 通し穴 (y方向), ±x 各3か所
  for(s=[-1,1]) for(z=SCREW_Z) translate([s*xc(z),0,z]) rotate([90,0,0]) cylinder(d=3.4,h=3*FLT,center=true,$fn=32);
}
module halfA() intersection(){ whole(); translate([-60,0,-1]) cube([120,60,ZT+2]); }
module halfB() difference(){
  intersection(){ whole(); translate([-60,-60,-1]) cube([120,60,ZT+2]); }
  // ナットポケット (外面 y=-FLT 側から掘る)
  for(s=[-1,1]) for(z=SCREW_Z) translate([s*xc(z),-FLT-0.01,z]) rotate([-90,0,0]) cylinder(d=NUT_AF/cos(30),h=NUT_H,$fn=6);
}
// 印刷向き: 背面を下にして立てる (分割面が縦)
module standA() translate([0,-3,ZT]) rotate([180,0,0]) halfA();
module standB() translate([0,3,ZT]) rotate([180,0,0]) halfB();
if(PART=="A") standA(); else if(PART=="B") standB();
else if(PART=="PLATE"){ standA(); standB(); }
else { halfA(); color("orange") halfB(); }
