-- Single-Port Block RAM (BRAM) with Synchronous Read/Write
-- ECE 338/443 BRAM Simulation Lab
-- Based on Xilinx HDL templates for inferring block RAM
--
-- Configuration: 256 x 12-bit (Write Width: 12, Write Depth: 256)
-- Operating Mode: Write First (data written is also presented on output)

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity BRAM is
   generic (
      ADDR_WIDTH : integer := 8;   -- log2(256) = 8 bits for 256 depth
      DATA_WIDTH : integer := 12   -- 12-bit data width
   );
   port (
      clk  : in  std_logic;
      we   : in  std_logic;                                   -- write enable
      en   : in  std_logic;                                   -- block enable
      addr : in  std_logic_vector(ADDR_WIDTH - 1 downto 0);   -- address
      di   : in  std_logic_vector(DATA_WIDTH - 1 downto 0);   -- data in
      do   : out std_logic_vector(DATA_WIDTH - 1 downto 0)    -- data out
   );
end BRAM;

architecture Behavioral of BRAM is

   type ram_type is array (0 to (2**ADDR_WIDTH) - 1)
      of std_logic_vector(DATA_WIDTH - 1 downto 0);

   signal ram : ram_type := (others => (others => '0'));

begin

   -- Single-port BRAM process (Write-First mode)
   -- On write: new data appears on output immediately
   -- On read:  data at address appears on output
   process(clk)
   begin
      if rising_edge(clk) then
         if en = '1' then
            if we = '1' then
               ram(to_integer(unsigned(addr))) <= di;
               do <= di;  -- Write-First: output reflects written data
            else
               do <= ram(to_integer(unsigned(addr)));
            end if;
         end if;
      end if;
   end process;

end Behavioral;
