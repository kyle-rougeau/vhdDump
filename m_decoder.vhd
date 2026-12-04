library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity m_decoder is
Port (  state : in UNSIGNED (2 downto 0);
	RESET : in STD_LOGIC;
	M1, M2, M3 : out STD_LOGIC  );
end m_decoder;

architecture behv of m_decoder is
begin

-- currently just ouputs dummy numbers, can be replaced with a real motor-controller component at another time
M1 <= '1' when state(0) = '1'                 else '0'; -- claw (does not reset after RESET)
M2 <= '1' when state(1) = '1' and RESET = '0' else '0'; -- rotation
M3 <= '1' when state(2) = '1' and RESET = '0' else '0'; -- elevation

end behv;
