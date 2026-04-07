module DSP #(parameter A0REG=0, A1REG=1,B0REG=0, B1REG =1 ,CREG=1, DREG=1, MREG=1,
PREG=1, CARRYINREG=1,CARRYOUTREG=1,OPMODEREG=1,CARRYINSEL="OPMODE5",B_INPUT="DIRECT",RSTTYPE="SYNC")
( A,B,D,C, clk,carryin,opmode,bcin,
 rsta,rstb,rstm,rstp,rstc,rstd,rstcarryin,rstopmode,CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE,pcin,
BCOUT,PCOUT,P,M, CARRYOUT,CARRYOUTF
    
);
input [17:0]A,B,D;input[47:0]C;input clk,carryin;input [7:0]opmode;
input [17:0]bcin;input rsta,rstb,rstm,rstp,rstc,rstd,rstcarryin,rstopmode,CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE;
input [47:0]pcin;
output  [17:0]BCOUT;output [47:0]PCOUT;
output [47:0]P;output [35:0]M;
output CARRYOUT,CARRYOUTF;
wire [17:0] B_mux1;
wire [17:0] D_mux,A0_mux,A1_mux,B0_mux,B1_mux;
wire [47:0]C_mux;
wire [35:0]m_mux_before;
wire [47:0]p_mux_before;
wire [7:0]opmode_mux;
wire cyin_mux,cyout_mux_before;
wire [17:0] pre_addr_sub,post_addr_sub;
wire [17:0] mux_opm4;
wire [47:0]mux_x_out,mux_z_out;
wire carry_cascaded_out;
assign B_mux1 = (B_INPUT == "DIRECT") ? B :(B_INPUT == "CASCADE") ? bcin : 18'b0;

gray_mux #(.MUX_SEL(DREG),.RSTTYPE(RSTTYPE),.WIDTH(18)) D_mux_inst (.in(D),.out(D_mux),.clk(clk),.cen(CED),.rst(rstd));
gray_mux #(.MUX_SEL(A0REG),.RSTTYPE(RSTTYPE),.WIDTH(18)) A0_mux_inst (.in(A),.out(A0_mux),.clk(clk),.cen(CEA),.rst(rsta));
gray_mux #(.MUX_SEL(B0REG),.RSTTYPE(RSTTYPE),.WIDTH(18)) B0_mux_inst (.in(B_mux1),.out(B0_mux),.clk(clk),.cen(CEB),.rst(rstb));
gray_mux #(.MUX_SEL(CREG),.RSTTYPE(RSTTYPE),.WIDTH(48)) C_mux_inst (.in(C),.out(C_mux),.clk(clk),.cen(CEC),.rst(rstc));
gray_mux #(.MUX_SEL(OPMODEREG),.RSTTYPE(RSTTYPE),.WIDTH(8)) opmode_mux_inst (.in(opmode),.out(opmode_mux),.clk(clk),.cen(CEOPMODE),.rst(rstopmode));

assign pre_addr_sub = ((opmode_mux[6])?(D_mux-B0_mux):(D_mux+B0_mux));
assign mux_opm4 = (opmode_mux[4])? pre_addr_sub :B0_mux ;

gray_mux #(.MUX_SEL(B1REG),.RSTTYPE(RSTTYPE),.WIDTH(18)) B1_mux_inst (.in(mux_opm4),.out(B1_mux),.clk(clk),.cen(CEB),.rst(rstb));
gray_mux #(.MUX_SEL(A1REG),.RSTTYPE(RSTTYPE),.WIDTH(18)) A1_mux_inst (.in(A0_mux),.out(A1_mux),.clk(clk),.cen(CEA),.rst(rsta));

assign BCOUT = B1_mux;

assign m_mux_before=A1_mux*B1_mux;
gray_mux #(.MUX_SEL(MREG),.RSTTYPE(RSTTYPE),.WIDTH(36)) m_mux_inst (.in(m_mux_before),.out(M),.clk(clk),.cen(CEM),.rst(rstm));
assign mux_x_out=(opmode_mux[1:0]==0)?0:(opmode_mux[1:0]==1)?{12'b0,M}:(opmode_mux[1:0]==2)?PCOUT:{D_mux[11:0], A1_mux[17:0],B1_mux[17:0]};

assign mux_z_out=((opmode_mux[3:2]==0)?0:(opmode_mux[3:2]==1)?pcin:(opmode_mux[3:2]==2)?P:C_mux);

assign carry_cascaded_out =((CARRYINSEL=="OPMODE5") ?  opmode_mux[5]: (CARRYINSEL=="CARRYIN")?carryin:0);
gray_mux #(.MUX_SEL(CARRYINREG),.RSTTYPE(RSTTYPE),.WIDTH(1)) carryin_mux_inst (.in(carry_cascaded_out),.out( cyin_mux),.clk(clk),.cen(CECARRYIN),.rst(rstcarryin));

assign {cyout_mux_before,p_mux_before} = (opmode_mux[7]) ? mux_z_out-(cyin_mux+mux_x_out) : (mux_z_out+cyin_mux+mux_x_out);
gray_mux #(.MUX_SEL(CARRYOUTREG),.RSTTYPE(RSTTYPE),.WIDTH(1)) carryout_mux_inst (.in(cyout_mux_before),.out(CARRYOUT),.clk(clk),.cen(CECARRYIN),.rst(rstcarryin));
assign CARRYOUTF = CARRYOUT;
gray_mux #(.MUX_SEL(PREG),.RSTTYPE(RSTTYPE),.WIDTH(48)) p_mux_inst (.in(p_mux_before),.out(P),.clk(clk),.cen(CEP),.rst(rstp));
assign PCOUT = P;
endmodule //DSP