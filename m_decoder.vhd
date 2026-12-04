library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity m_decoder is
Port (  state : in UNSIGNED (2 downto 0);
	RESET : in STD_LOGIC;
	M1, M2, M3 : out UNSIGNED (7 downto 0)  );
end m_decoder;

architecture behv of m_decoder is
begin

-- currently just ouputs dummy numbers, can be replaced with a real motor-controller component at another time
M1 <= (others=>'1') when state(0) = '1'                else (others=>'0'); -- claw (does not reset after RESET)
M2 <= (others=>'1') when state(1) = '1' and RESET = '0' else (others=>'0'); -- rotation
M3 <= (others=>'1') when state(2) = '1' and RESET = '0' else (others=>'0'); -- elevation

end behv;
