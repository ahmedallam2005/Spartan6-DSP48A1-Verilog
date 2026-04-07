module DSP_tb #(parameter A0REG=0, A1REG=1,B0REG=0, B1REG =1 ,CREG=1, DREG=1, MREG=1,
PREG=1, CARRYINREG=1,CARRYOUTREG=1,OPMODEREG=1,CARRYINSEL="OPMODE5",B_INPUT="DIRECT",RSTTYPE="SYNC") ();
reg [17:0]A,B,D;
reg [47:0]C;
reg clk,carryin;
reg [7:0]opmode;
reg [17:0]bcin;
reg rsta,rstb,rstm,rstp,rstc,rstd,rstcarryin,rstopmode;
reg [47:0]pcin;
 wire [17:0]BCOUT;
 wire[47:0]PCOUT,P;
 wire[35:0]M;
 wire CARRYOUT,CARRYOUTF;
 reg CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE;

DSP #(.A0REG(A0REG), .A1REG(A1REG),.B0REG(B0REG), .B1REG(B1REG) , .CREG(CREG), .DREG(DREG), .MREG(MREG),
.PREG(PREG), .CARRYINREG(CARRYINREG),.CARRYOUTREG(CARRYOUTREG),.OPMODEREG(OPMODEREG),.CARRYINSEL(CARRYINSEL),
.B_INPUT(B_INPUT),.RSTTYPE(RSTTYPE)) dut (.A(A),.B(B),.D(D),.C(C),.clk(clk),.carryin(carryin),
.opmode(opmode),.bcin(bcin),.rsta(rsta),.rstb(rstb),.rstm(rstm),.rstp(rstp),.rstc(rstc),
.rstd(rstd),.rstcarryin(rstcarryin),
.rstopmode(rstopmode),.CEA(CEA),.CEB(CEB),.CEM(CEM),.CEP(CEP),.CEC(CEC),.CED(CED),.CECARRYIN(CECARRYIN),
.CEOPMODE(CEOPMODE),.pcin(pcin),
.BCOUT(BCOUT),.PCOUT(PCOUT),.P(P),.M(M),.CARRYOUT(CARRYOUT),.CARRYOUTF(CARRYOUTF)
);

initial begin
    clk=0;
    forever #5 clk=~clk;
end
initial begin
    rsta=1;rstb=1;rstm=1;rstp=1;rstc=1;rstd=1;rstcarryin=1;rstopmode=1;
    A=$random;B=$random;D=$random;C=$random;carryin=$random;opmode=$random;bcin=$random;pcin=$random;
    CEA=1;CEB=1;CEM=1;CEP=1;CEC=1;CED=1;CECARRYIN=1;CEOPMODE=1;
    @(negedge clk);
   if(P!=0||PCOUT!=0 || M!=0 || BCOUT!=0 || CARRYOUT!=0 ||CARRYOUTF != 0) begin
      $display("error");
      $stop;
    end
    rsta=0;rstb=0;rstm=0;rstp=0;rstc=0;rstd=0;rstcarryin=0;rstopmode=0;
     A=20;B=10;D=25;C=350;
     opmode = 8'b11011101;
    repeat(4) @(negedge clk);
    if(P!='h32||PCOUT!='h32 || M!='h12c || BCOUT!='hf || CARRYOUT!=0 ||CARRYOUTF != 0) begin
      $display("error");
      $stop;
    end

    A=20;B=10;D=25;C=350;
     opmode = 8'b00010000;
    repeat(3) @(negedge clk);
    if(P!='h0||PCOUT!='h0 || M!='h2bc || BCOUT!='h23 || CARRYOUT!=0 ||CARRYOUTF != 0) begin
      $display("error");
      $stop;
    end
     A=20;B=10;D=25;C=350;
     opmode = 8'b00001010;
    repeat(3) @(negedge clk);
    if(P!='h0||PCOUT!='h0 || M!='hc8 || BCOUT!='ha || CARRYOUT!=0 ||CARRYOUTF != 0) begin
      $display("error");
      $stop;
    end
 A=5;B=6;D=25;C=350;pcin=3000;
     opmode = 8'b10100111;
    repeat(3) @(negedge clk);
    if(P!='hfe6fffec0bb1 || PCOUT!='hfe6fffec0bb1 || M!='h1e || BCOUT!='h6 || CARRYOUT!=1 ||CARRYOUTF != 1) begin
      $display("error");
      $stop;
    end
    $stop;
end
endmodule //DSP_tb