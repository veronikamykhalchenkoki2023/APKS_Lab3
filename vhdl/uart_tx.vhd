
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


-- UART transmitter (TX)
-- Transmits 8-bit data using the UART 8N1 frame format:
-- 1 start bit, 8 data bits, no parity, 1 stop bit.

entity uart_tx is
    generic (
        CLOCK_FREQ : integer := 50000000; -- System clock frequency (50 MHz)
        BAUD_RATE  : integer := 115200    -- UART transmission speed
    );
    port (
        clk       : in  std_logic; -- System clock
        rst       : in  std_logic; -- Reset, active high
        tx_start  : in  std_logic; -- Start transmission
        tx_data   : in  std_logic_vector(7 downto 0); -- Input data byte
        tx_serial : out std_logic; -- UART serial output
        tx_busy   : out std_logic; -- Transmitter busy flag
        tx_done   : out std_logic  -- Transmission completed
    );
end uart_tx;


architecture Behavioral of uart_tx is

    constant CLKS_PER_BIT : integer := CLOCK_FREQ / BAUD_RATE;

    type state_type is (IDLE, START_BIT, DATA_BITS, STOP_BIT);
    signal state : state_type := IDLE;

    signal clk_count : integer range 0 to CLKS_PER_BIT-1 := 0;
    signal bit_index : integer range 0 to 7 := 0;
    signal data_reg  : std_logic_vector(7 downto 0) := (others => '0');

    signal tx_reg   : std_logic := '1';
    signal busy_reg : std_logic := '0';
    signal done_reg : std_logic := '0';

begin

    tx_serial <= tx_reg;
    tx_busy   <= busy_reg;
    tx_done   <= done_reg;

    process(clk)
    begin
        if rising_edge(clk) then

            done_reg <= '0';

            if rst = '1' then
                state <= IDLE;
                tx_reg <= '1';
                busy_reg <= '0';
                done_reg <= '0';
                clk_count <= 0;
                bit_index <= 0;
                data_reg <= (others => '0');

            else
                case state is

                    when IDLE =>
                        tx_reg <= '1';
                        busy_reg <= '0';
                        clk_count <= 0;

                        if tx_start = '1' then
                            data_reg <= tx_data;
                            busy_reg <= '1';
                            state <= START_BIT;
                        end if;

                    when START_BIT =>
                        tx_reg <= '0';

                        if clk_count = CLKS_PER_BIT-1 then
                            clk_count <= 0;
                            bit_index <= 0;
                            state <= DATA_BITS;
                        else
                            clk_count <= clk_count + 1;
                        end if;

                    when DATA_BITS =>
                        tx_reg <= data_reg(bit_index);

                        if clk_count = CLKS_PER_BIT-1 then
                            clk_count <= 0;

                            if bit_index = 7 then
                                state <= STOP_BIT;
                            else
                                bit_index <= bit_index + 1;
                            end if;
                        else
                            clk_count <= clk_count + 1;
                        end if;

                    when STOP_BIT =>
                        tx_reg <= '1';

                        if clk_count = CLKS_PER_BIT-1 then
                            clk_count <= 0;
                            busy_reg <= '0';
                            done_reg <= '1';
                            state <= IDLE;
                        else
                            clk_count <= clk_count + 1;
                        end if;

                end case;
            end if;
        end if;
    end process;

end Behavioral;
