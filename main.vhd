library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity main is
Port (  Clk, Ia, Ena, Ib, Enb, MoCa, MoCb, RESET : in STD_LOGIC;
	M1a, M2a, M3a, M1b, M2b, M3b : out UNSIGNED (7 downto 0) );
end main;

architecture behv of main is
Signal state_a, state_b: UNSIGNED (2 downto 0) := "000";
Signal safe_a, safe_b, clk_a, clk_b : STD_LOGIC := '0';

component arm
Port (  Clk, I, En, Safe : in STD_LOGIC;
	State : out UNSIGNED (2 downto 0) );
end component;

component m_decoder
Port (  state : in UNSIGNED (2 downto 0);
	RESET : in STD_LOGIC;
	M1, M2, M3 : out UNSIGNED (7 downto 0)  );
end component;

begin

-- only allow state changes once *Mo*vement is *C*omplete --
process(Clk)
begin
if rising_edge(Clk) then

  if MoCa = '1' then
    clk_a <= '1';
  else
    clk_a <= '0';
  end if;

  if MoCb = '1' then
    clk_b <= '1';
  else
    clk_b <= '0';
  end if;

end if;
end process;

-- if one arm is in or entering the danger zone this cycle, dissalow the other from entering (if both attempt to enter at the same time, neither move) --
safe_a <= '0' when (state_b = "100" and Enb = '1' and Ib = '1') or state_b(1) = '1' else '1';
safe_b <= '0' when (state_a = "100" and Ena = '1' and Ia = '1') or state_a(1) = '1' else '1';

Arm_A : arm Port Map (clk_a, Ia, Ena, safe_a, state_a);
Arm_B : arm Port Map (clk_b, Ib, Enb, safe_b, state_b);

MaDecoder : m_decoder Port Map (state_a, RESET, M1a, M2a, M3a);

MbDecoder : m_decoder Port Map (state_b, RESET, M1b, M2b, M3b);

end behv;
