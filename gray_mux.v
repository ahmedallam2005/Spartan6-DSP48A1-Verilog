module gray_mux #(parameter MUX_SEL =0 ,RSTTYPE="SYNC",WIDTH=1) (input [WIDTH-1:0] in ,
output reg [WIDTH-1:0] out ,input clk,rst,cen
    
);
generate
    if (MUX_SEL == 0) begin
    always @(*) begin
        out=in;
    end  
    end else if (MUX_SEL) begin
        if(RSTTYPE=="ASYNC") begin
            always @(posedge clk or posedge rst) begin
                if (rst) begin
                    out <= 0;
                end else if(cen) begin
                    out <= in;
                end
            end
        end else if (RSTTYPE=="SYNC") begin
        always @(posedge clk ) begin
            if(cen) begin
                if (rst) begin
                    out <= 0;
                end else begin
                    out <= in;
                end
            
        end
        end

        end
    end
endgenerate




endmodule //gray_mux