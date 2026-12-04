library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity main is
Port (  Clk, Ia, Ena, Ib, Enb, MoCa, MoCb, RESET : in STD_LOGIC;
	M1a, M2a, M3a, M1b, M2b, M3b : out STD_LOGIC );
end main;

architecture behv of main is
Signal state_a, state_b: UNSIGNED (2 downto 0) := "000";
Signal safe_a, safe_b : STD_LOGIC := '0';
Signal slowed_clock, ena_clean, enb_clean, tru_ena, tru_enb: STD_LOGIC := '0';

component arm
Port (  Clk, I, En, Safe : in STD_LOGIC;
	State : out UNSIGNED (2 downto 0) );
end component;

component m_decoder
Port (  state : in UNSIGNED (2 downto 0);
	RESET : in STD_LOGIC;
	M1, M2, M3 : out STD_LOGIC  );
end component;

component clock_divider
    generic (
        -- 50_000_000: 1-second clock period
        -- 25_000_000: 0.5-second clock period
        HALF_PERIOD_CYCLES : positive := 50_000_000
    );
    port (
        clk_in  : in  std_logic;
        clk_out : out std_logic
    );
end component;

component debounce_filter
generic (Debounce_LIMIT: integer:=100);
    Port ( i_clk : in STD_LOGIC;
           i_bouncy : in STD_LOGIC;
           o_debounced : out STD_LOGIC);
end component;

begin

cd0 : clock_divider Port Map (Clk, slowed_clock);

db_ena : debounce_filter Port Map (Clk, Ena, ena_clean);
db_enb : debounce_filter Port Map (Clk, Enb, enb_clean);

-- only allow state changes once *Mo*vement is *C*omplete --
process(Clk)
begin
if rising_edge(Clk) then

  if MoCa = '1' and ena_clean = '1' then
    tru_ena <= '1';
  else
    tru_ena <= '0';
  end if;

  if MoCb = '1' and enb_clean = '1' then
    tru_enb <= '1';
  else
    tru_enb <= '0';
  end if;
end if;
end process;

-- if one arm is in or entering the danger zone this cycle, dissalow the other from entering (if both attempt to enter at the same time, neither move) --
safe_a <= '0' when (state_b = "100" and tru_enb = '1' and Ib = '1') or state_b(1) = '1' else '1';
safe_b <= '0' when (state_a = "100" and tru_ena = '1' and Ia = '1') or state_a(1) = '1' else '1';

Arm_A : arm Port Map (slowed_clock, Ia, tru_ena, safe_a, state_a);
Arm_B : arm Port Map (slowed_clock, Ib, tru_enb, safe_b, state_b);

MaDecoder : m_decoder Port Map (state_a, RESET, M1a, M2a, M3a);

MbDecoder : m_decoder Port Map (state_b, RESET, M1b, M2b, M3b);

end behv;
