// 支柱 1本 (4本印刷)。皿の耳のピンとホーンの耳のピンを結ぶ平板。 単位 mm
D=380; FD=0.5; f=FD*D; R=D/2;
PIN_R_IN=8; PIN_UP=3; PC_BACK=12;            // PC_BACK: 位相中心が焦点に来るよう開口面を焦点より下げる量
A=[R-PIN_R_IN, R*R/(4*f)+PIN_UP];            // 皿側ピン (半径, 高さ)
B=[29, f-PC_BACK+46];                        // ホーン側ピン (半径, 高さ=開口面+COLLAR_Z)
L=norm([A[0]-B[0],A[1]-B[1]]);
W=12; TH=6; PIN_D=3.4;
echo("ピン間距離 L=",L," 水平に対する角度=",atan((B[1]-A[1])/(A[0]-B[0])));
difference(){
  hull(){ cylinder(d=W,h=TH,$fn=48); translate([L,0,0]) cylinder(d=W,h=TH,$fn=48); }
  translate([0,0,-1]) cylinder(d=PIN_D,h=TH+2,$fn=32);
  translate([L,0,-1]) cylinder(d=PIN_D,h=TH+2,$fn=32);
}
