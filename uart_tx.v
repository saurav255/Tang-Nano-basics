module UartTransmitter( input clk, rst, input trig_inv, output reg tx
    );
    parameter idle = 3'b000;
    parameter start_bit = 3'b001;
    parameter data_bits = 3'b010;
    parameter stop_bit = 3'b011;
    parameter cleanup = 3'b100;
    // Setting baud rates and counters 
    parameter clk_speed = 27000000, baud_rate = 115200; //Fpga clk speed and uart parameter
    parameter clk_cycles = clk_speed/baud_rate;
    reg indicator;
// prbs num generator 
reg [7:0]num; 
reg [7:0]lfsr;   
wire trig = ~trig_inv;

    //trigger debounce
    reg prev_state;
    reg debounced_trigger;
    always@(posedge clk) begin
    if(trig&(~prev_state))
    debounced_trigger <= 1'b1;
    else
    debounced_trigger <= 1'b0;
    prev_state <= trig;
    end
    //variable declerations
    reg [2:0]state = 0;
    reg [25:0]clk_ctr = 0;
    reg [2:0]no_bits = 0;
    //State machine
    always@(posedge clk, negedge rst) begin
    if(rst==0) begin
        state <= idle;
        clk_ctr <= 0;
        no_bits <= 0;
        tx <= 1'b1;
        indicator <= 0;
        num<=0;
        lfsr <= 8'b10111000;
    end
    else begin
    case(state)
    // IDLE STATE 
    idle: begin
        indicator <= 1'b0;
        clk_ctr <= 0;
        tx <= 1'b1;
        if(debounced_trigger==1'b1) begin
            state<=start_bit;
            num <= lfsr;
            lfsr <= {lfsr[0]^lfsr[1],lfsr[7:1]};
        end
        else
        state <= idle;
        end
    //START BIT STATE
    start_bit: begin
        if(clk_ctr <= (clk_cycles-1)) begin
        tx<=1'b0;
        clk_ctr<=clk_ctr+1;
        state<=start_bit;
        end
        else begin
        clk_ctr <= 0;
        state <= data_bits;
        end
        end
        //DATA BITS STATE
        data_bits: begin
        tx<=num[no_bits];
        if(clk_ctr == clk_cycles-1) begin 
         
        clk_ctr <= 0;
        if(no_bits<7) begin
        no_bits<=no_bits+1;
        state <= data_bits;
        end
        else begin
        state <= stop_bit;
        no_bits<=0;
        clk_ctr<=0;
        end
        end
        else begin 
        clk_ctr <= clk_ctr+1;
        state <= data_bits;
        end
        end
        //STOP BIT STATE
        stop_bit: begin
        if(clk_ctr < clk_cycles-1) begin
        clk_ctr<=clk_ctr+1;
        state<=stop_bit;
        tx <= 1'b1;
        end
        else begin
        clk_ctr<=0;
        indicator <= 1'b1;
        tx<=1'b1;
        state<=cleanup;
        end
        end
        //CLEANUP STATE
        cleanup: begin
        indicator <= 1'b0;
        state <= idle;
        no_bits <= 0;
        clk_ctr <= 0;
        tx <= 1'b1;
        end
        default: state <= idle; 
        endcase
        end
        end
    
    
endmodule
