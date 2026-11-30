`default_nettype none

module tt_um_bttf (
    input CLOCK_50,
    input [1:0] ui_in,    // Dedicated inputs

    output reg [3:0] uo_out,   // Dedicated outputs//BCD,
    output reg [10:0] uo_out,   // Dedicated outputs//ENABLE,
    // Display alfanumerico CT   // Orden: A, D, E, F, G, L
    output reg [5:0] uo_out,   // Dedicated outputs//ALPHA_SEG,
    // ALPHA_EN[0] = COM1    // ALPHA_EN[1] = COM2
    output reg [1:0] uo_out,   // Dedicated outputs//ALPHA_EN
);

    parameter DIVISOR = 50000;

    reg [15:0] contador = 0;

    reg [3:0] seleccion = 0;

    // Contador para display alfanumerico
    parameter DIV_ALPHA = 25000;

    reg [14:0] contador_alpha = 0;

    reg digito_alpha = 0;


    // Reloj y seleccion de los 11 displays
    always @(posedge CLOCK_50) begin

        if (KEY[0] == 1'b0) begin
            contador <= 0;
            seleccion <= 0;

        end
        else if (contador == DIVISOR-1) begin
            contador <= 0;

            if (seleccion == 10)
                seleccion <= 0;
            else
                seleccion <= seleccion + 1;

        end
        else begin
            contador <= contador + 1;
        end

    end


    // Multiplexacion de los 11 displays
    // Anodo comun, ENABLE activo en bajo

    always @(*) begin

        ENABLE = 11'b11111111111;

        case (seleccion)

            0: begin
                BCD = 4'b0000;
                ENABLE[10] = 1'b0;
            end

            1: begin
                BCD = 4'b0010;
                ENABLE[9] = 1'b0;
            end

            2: begin
                BCD = 4'b0110;
                ENABLE[8] = 1'b0;
            end

            3: begin
                BCD = 4'b0001;
                ENABLE[7] = 1'b0;
            end

            4: begin
                BCD = 4'b1001;
                ENABLE[6] = 1'b0;
            end

            5: begin
                BCD = 4'b1000;
                ENABLE[5] = 1'b0;
            end

            6: begin
                BCD = 4'b0101;
                ENABLE[4] = 1'b0;
            end

            7: begin
                BCD = 4'b0000;
                ENABLE[3] = 1'b0;
            end

            8: begin
                BCD = 4'b1001;
                ENABLE[2] = 1'b0;
            end

            9: begin
                BCD = 4'b0000;
                ENABLE[1] = 1'b0;
            end

            10: begin
                BCD = 4'b0000;
                ENABLE[0] = 1'b0;
            end

            default: begin
                BCD = 4'b0000;
            end

        endcase

    end


    // Multiplexacion del display alfanumerico
    // Frecuencia de cambio: 1000 Hz

    always @(posedge CLOCK_50) begin

        if (KEY[0] == 1'b0) begin
            contador_alpha <= 0;
            digito_alpha <= 0;

        end
        else if (contador_alpha == DIV_ALPHA-1) begin
            contador_alpha <= 0;
            digito_alpha <= ~digito_alpha;

        end
        else begin
            contador_alpha <= contador_alpha + 1;
        end

    end


    // Mostrar C y T permanentemente
    // Anodo comun: segmentos activos en bajo
    // Orden: A, D, E, F, G, L

    always @(*) begin

        // Apagar todos los segmentos
        ALPHA_SEG = 6'b111111;

        // Apagar ambos digitos
        ALPHA_EN = 2'b11;

        if (digito_alpha == 1'b0) begin

            // DIGITO 1: LETRA C
            ALPHA_SEG = 6'b000011;

            // Activar COM1
            ALPHA_EN = 2'b10;

        end
        else begin

            // DIGITO 2: LETRA T
            ALPHA_SEG = 6'b011100;

            // Activar COM2
            ALPHA_EN = 2'b01;

        end

    end

endmodule

