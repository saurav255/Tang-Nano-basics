module blinky(led, clk, rst);
    input clk, rst;
    output reg led;
    reg [24:0]ctr;
    always@(posedge clk) begin
        if(~rst) begin
            ctr <= 0;
            led <= 0;
        end else begin
            if(ctr == 27000000) begin
                led <= ~led;
                ctr <= 0;
            end else begin
                ctr <= ctr + 1;
            end
        end
    end
    
    
endmodule 