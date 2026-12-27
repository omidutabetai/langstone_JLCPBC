// 支柱4本を1枚のプレートに並べる (単位 mm)。 strut.scad と同じ形状。
// ベッド 220x200 向け: 30°傾けて4本を並べる。256mm角なら ANGLE=0 でまっすぐ並ぶ。
ANGLE = 30;       // 傾き [deg]。ベッドが広ければ 0
GAP   = 4;        // 支柱どうしの隙間 [mm]
N     = 4;        // 本数

D=380; FD=0.5; f=FD*D; R=D/2;
PIN_R_IN=8; PIN_UP=3; PC_BACK=12;
A=[R-PIN_R_IN, R*R/(4*f)+PIN_UP];       // 皿側ピン
B=[29, f-PC_BACK+46];                   // ホーン側ピン
L=norm([A[0]-B[0],A[1]-B[1]]);          // ピン間距離
W=12; TH=6; PIN_D=3.4;

module strut() difference() {
  hull(){ cylinder(d=W,h=TH,$fn=48); translate([L,0,0]) cylinder(d=W,h=TH,$fn=48); }
  translate([0,0,-1]) cylinder(d=PIN_D,h=TH+2,$fn=32);
  translate([L,0,-1]) cylinder(d=PIN_D,h=TH+2,$fn=32);
}

PY = (W+GAP)/cos(ANGLE);                // 隣との間隔(プレートのY方向)
echo("ピン間距離 L=",L, " 外形 約", (L+W)*cos(ANGLE)+W*sin(ANGLE), "x", (L+W)*sin(ANGLE)+W*cos(ANGLE)+(N-1)*PY, "mm");
// 左下を原点(0,0)に寄せる
translate([W*sin(ANGLE)/2 + W/2*sin(ANGLE), W/2*cos(ANGLE)+1, 0])
  for (i=[0:N-1]) translate([0, i*PY, 0]) rotate([0,0,ANGLE]) strut();
