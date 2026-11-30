`default_nettype none


`default_nettype none

module tt_um_bttf (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,

    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,

    input  wire ena,
    input  wire clk,
    input  wire rst_n
);

    // =================================================
    // PARAMETROS
    // Reloj de entrada: 50 MHz
    // =================================================

    parameter integer DIVISOR   = 50000;
    parameter integer DIV_ALPHA = 25000;

    // =================================================
    // REGISTROS INTERNOS
    // =================================================

    reg [31:0] contador;
    reg [3:0] seleccion;

    reg [31:0] contador_alpha;
    reg digito_alpha;

    // Salidas internas
    reg [3:0] bcd;
    reg [3:0] digit_addr;

    reg [5:0] alpha_seg;
    reg [1:0] alpha_en;

    // =================================================
    // MAPEO DE LOS 16 PINES DE SALIDA
    // =================================================

    // uo_out[3:0] = BCD
    // uo_out[7:4] = direccion del 74HC154

    assign uo_out = {
        digit_addr,
        bcd
    };

    // uio_out[5:0] = segmentos A,D,E,F,G,L
    // uio_out[7:6] = habilitacion COM1, COM2

    assign uio_out = {
        alpha_en,
        alpha_seg
    };

    // Los ocho pines bidireccionales
    // se configuran permanentemente como salidas

    assign uio_oe = 8'b11111111;

    // =================================================
    // FSM / CONTADOR DE SELECCION DE LOS 11 DISPLAYS
    // =================================================

    always @(posedge clk) begin

        if (!rst_n) begin

            contador  <= 32'd0;
            seleccion <= 4'd0;

        end
        else if (ena) begin

            if (contador >= DIVISOR - 1) begin

                contador <= 32'd0;

                if (seleccion == 4'd10)
                    seleccion <= 4'd0;
                else
                    seleccion <= seleccion + 1'b1;

            end
            else begin

                contador <= contador + 1'b1;

            end

        end

    end

    // =================================================
    // GENERACION BCD Y DIRECCION DEL 74HC154
    // =================================================

    always @(*) begin

        bcd        = 4'b0000;
        digit_addr = seleccion;

        case (seleccion)

            4'd0:  bcd = 4'b0000;
            4'd1:  bcd = 4'b0010;
            4'd2:  bcd = 4'b0110;
            4'd3:  bcd = 4'b0001;
            4'd4:  bcd = 4'b1001;
            4'd5:  bcd = 4'b1000;
            4'd6:  bcd = 4'b0101;
            4'd7:  bcd = 4'b0000;
            4'd8:  bcd = 4'b1001;
            4'd9:  bcd = 4'b0000;
            4'd10: bcd = 4'b0000;

            default: begin
                bcd        = 4'b0000;
                digit_addr = 4'd0;
            end

        endcase

    end

    // =================================================
    // MULTIPLEXACION DISPLAY ALFANUMERICO CT
    // =================================================

    always @(posedge clk) begin

        if (!rst_n) begin

            contador_alpha <= 32'd0;
            digito_alpha   <= 1'b0;

        end
        else if (ena) begin

            if (contador_alpha >= DIV_ALPHA - 1) begin

                contador_alpha <= 32'd0;
                digito_alpha   <= ~digito_alpha;

            end
            else begin

                contador_alpha <= contador_alpha + 1'b1;

            end

        end

    end

    // =================================================
    // GENERACION DE SEGMENTOS C Y T
    // Orden: A, D, E, F, G, L
    // Anodo comun: segmentos activos en bajo
    // =================================================

    always @(*) begin

        alpha_seg = 6'b111111;
        alpha_en  = 2'b11;

        if (digito_alpha == 1'b0) begin

            // LETRA C
            alpha_seg = 6'b000011;

            // COM1 activo en bajo
            alpha_en = 2'b10;

        end
        else begin

            // LETRA T
            alpha_seg = 6'b011100;

            // COM2 activo en bajo
            alpha_en = 2'b01;

        end

    end

endmodule

`default_nettype wire


