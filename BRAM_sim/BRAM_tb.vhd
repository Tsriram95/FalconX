-- Testbench for Single-Port Block RAM (BRAM)
-- ECE 338/443 BRAM Simulation Lab
--
-- Tests write and read operations for a 256 x 12-bit BRAM
-- Verifies Write-First operating mode behavior

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity BRAM_tb is
   -- Testbench has no ports
end BRAM_tb;

architecture Behavioral of BRAM_tb is

   -- Component declaration
   component BRAM
      generic (
         ADDR_WIDTH : integer := 8;
         DATA_WIDTH : integer := 12
      );
      port (
         clk  : in  std_logic;
         we   : in  std_logic;
         en   : in  std_logic;
         addr : in  std_logic_vector(ADDR_WIDTH - 1 downto 0);
         di   : in  std_logic_vector(DATA_WIDTH - 1 downto 0);
         do   : out std_logic_vector(DATA_WIDTH - 1 downto 0)
      );
   end component;

   -- Constants
   constant CLK_PERIOD : time := 10 ns;
   constant ADDR_WIDTH : integer := 8;
   constant DATA_WIDTH : integer := 12;

   -- Signals
   signal clk  : std_logic := '0';
   signal we   : std_logic := '0';
   signal en   : std_logic := '0';
   signal addr : std_logic_vector(ADDR_WIDTH - 1 downto 0) := (others => '0');
   signal di   : std_logic_vector(DATA_WIDTH - 1 downto 0) := (others => '0');
   signal do   : std_logic_vector(DATA_WIDTH - 1 downto 0);

   signal sim_done : boolean := false;

begin

   -- Instantiate the Unit Under Test (UUT)
   uut: BRAM
      generic map (
         ADDR_WIDTH => ADDR_WIDTH,
         DATA_WIDTH => DATA_WIDTH
      )
      port map (
         clk  => clk,
         we   => we,
         en   => en,
         addr => addr,
         di   => di,
         do   => do
      );

   -- Clock generation process
   clk_process: process
   begin
      while not sim_done loop
         clk <= '0';
         wait for CLK_PERIOD / 2;
         clk <= '1';
         wait for CLK_PERIOD / 2;
      end loop;
      wait;
   end process;

   -- Stimulus process
   stim_process: process
   begin
      -- Initialize: enable is low, wait for global reset
      wait for CLK_PERIOD * 2;

      -- Enable the BRAM
      en <= '1';

      -------------------------------------------------------
      -- TEST 1: Write data to addresses 0 through 7
      -------------------------------------------------------
      report "TEST 1: Writing data to addresses 0-7";
      we <= '1';

      -- Write 0xAAA to address 0
      addr <= std_logic_vector(to_unsigned(0, ADDR_WIDTH));
      di   <= x"AAA";
      wait for CLK_PERIOD;

      -- Write 0x555 to address 1
      addr <= std_logic_vector(to_unsigned(1, ADDR_WIDTH));
      di   <= x"555";
      wait for CLK_PERIOD;

      -- Write 0x123 to address 2
      addr <= std_logic_vector(to_unsigned(2, ADDR_WIDTH));
      di   <= x"123";
      wait for CLK_PERIOD;

      -- Write 0x456 to address 3
      addr <= std_logic_vector(to_unsigned(3, ADDR_WIDTH));
      di   <= x"456";
      wait for CLK_PERIOD;

      -- Write 0x789 to address 4
      addr <= std_logic_vector(to_unsigned(4, ADDR_WIDTH));
      di   <= x"789";
      wait for CLK_PERIOD;

      -- Write 0xABC to address 5
      addr <= std_logic_vector(to_unsigned(5, ADDR_WIDTH));
      di   <= x"ABC";
      wait for CLK_PERIOD;

      -- Write 0xDEF to address 6
      addr <= std_logic_vector(to_unsigned(6, ADDR_WIDTH));
      di   <= x"DEF";
      wait for CLK_PERIOD;

      -- Write 0xFFF to address 7
      addr <= std_logic_vector(to_unsigned(7, ADDR_WIDTH));
      di   <= x"FFF";
      wait for CLK_PERIOD;

      -------------------------------------------------------
      -- TEST 2: Read back data from addresses 0 through 7
      -------------------------------------------------------
      report "TEST 2: Reading data from addresses 0-7";
      we <= '0';

      addr <= std_logic_vector(to_unsigned(0, ADDR_WIDTH));
      wait for CLK_PERIOD;
      assert do = x"AAA"
         report "Read mismatch at addr 0: expected 0xAAA" severity error;

      addr <= std_logic_vector(to_unsigned(1, ADDR_WIDTH));
      wait for CLK_PERIOD;
      assert do = x"555"
         report "Read mismatch at addr 1: expected 0x555" severity error;

      addr <= std_logic_vector(to_unsigned(2, ADDR_WIDTH));
      wait for CLK_PERIOD;
      assert do = x"123"
         report "Read mismatch at addr 2: expected 0x123" severity error;

      addr <= std_logic_vector(to_unsigned(3, ADDR_WIDTH));
      wait for CLK_PERIOD;
      assert do = x"456"
         report "Read mismatch at addr 3: expected 0x456" severity error;

      addr <= std_logic_vector(to_unsigned(4, ADDR_WIDTH));
      wait for CLK_PERIOD;
      assert do = x"789"
         report "Read mismatch at addr 4: expected 0x789" severity error;

      addr <= std_logic_vector(to_unsigned(5, ADDR_WIDTH));
      wait for CLK_PERIOD;
      assert do = x"ABC"
         report "Read mismatch at addr 5: expected 0xABC" severity error;

      addr <= std_logic_vector(to_unsigned(6, ADDR_WIDTH));
      wait for CLK_PERIOD;
      assert do = x"DEF"
         report "Read mismatch at addr 6: expected 0xDEF" severity error;

      addr <= std_logic_vector(to_unsigned(7, ADDR_WIDTH));
      wait for CLK_PERIOD;
      assert do = x"FFF"
         report "Read mismatch at addr 7: expected 0xFFF" severity error;

      -------------------------------------------------------
      -- TEST 3: Overwrite and verify
      -------------------------------------------------------
      report "TEST 3: Overwrite address 0 and verify";
      we <= '1';
      addr <= std_logic_vector(to_unsigned(0, ADDR_WIDTH));
      di   <= x"001";
      wait for CLK_PERIOD;

      -- Verify Write-First: output should already show new data
      assert do = x"001"
         report "Write-First mode failed at addr 0" severity error;

      -- Read back to confirm
      we <= '0';
      addr <= std_logic_vector(to_unsigned(0, ADDR_WIDTH));
      wait for CLK_PERIOD;
      assert do = x"001"
         report "Overwrite verification failed at addr 0" severity error;

      -------------------------------------------------------
      -- TEST 4: Verify enable signal (disabled read)
      -------------------------------------------------------
      report "TEST 4: Verify enable signal behavior";
      en <= '0';
      addr <= std_logic_vector(to_unsigned(1, ADDR_WIDTH));
      wait for CLK_PERIOD;
      -- Output should retain previous value when enable is low
      assert do = x"001"
         report "Enable disable test failed: output changed when en='0'" severity error;

      -- Re-enable and read
      en <= '1';
      addr <= std_logic_vector(to_unsigned(1, ADDR_WIDTH));
      wait for CLK_PERIOD;
      assert do = x"555"
         report "Re-enable read failed at addr 1" severity error;

      -------------------------------------------------------
      -- TEST 5: Write to high addresses
      -------------------------------------------------------
      report "TEST 5: Write/read at boundary address (255)";
      we <= '1';
      addr <= std_logic_vector(to_unsigned(255, ADDR_WIDTH));
      di   <= x"BAD";
      wait for CLK_PERIOD;

      we <= '0';
      addr <= std_logic_vector(to_unsigned(255, ADDR_WIDTH));
      wait for CLK_PERIOD;
      assert do = x"BAD"
         report "Boundary address 255 read mismatch" severity error;

      -------------------------------------------------------
      -- Simulation complete
      -------------------------------------------------------
      report "All tests completed successfully!" severity note;
      sim_done <= true;
      wait;
   end process;

end Behavioral;
