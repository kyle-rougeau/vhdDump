library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity arm is
Port (  Clk, I, En, Safe : in STD_LOGIC;
	State : out UNSIGNED (2 downto 0) );
end arm;

architecture behv of arm is
Signal state_in : UNSIGNED (2 downto 0) := "000";
begin

process(Clk)
begin
if rising_edge(Clk) then

-- note that states are not binary representations of their index, but instead they are the composition of the commanded states of each motor --
case state_in is

  when "000" => -- 0: Open, Safe, Up
    if En = '1' and I = '1' then
      state_in <= "001";
      
    end if;

  when "001" => -- 1: Open, Safe, Down
    if En = '1' then
      if I = '1' then
        state_in <= "101";
        
      else
	state_in <= "000";
        
      end if;
    end if;

  when "101" => -- 2: Closed, Safe, Down
    if En = '1' then
      if I = '1' then
	state_in <= "100";
      else
	state_in <= "001";
      end if;
    end if;

  when "100" => -- 3: Closed, Safe, Up
    if En = '1' then
      if I = '1' then
	if Safe = '1' then
          state_in <= "110";
          
	end if;
      else
	state_in <= "101";
        
      end if;
    end if;

--------------------- DANGER ZONE ---------------------

  when "110" => -- 4: Closed, Danger, Up
    if En = '1' then
      if I = '1' then
        state_in <= "111";
        
      else
	state_in <= "100";
        
      end if;
    end if;

  when "111" => -- 5: Closed, Danger, Down
    if En = '1' then
      if I = '1' then
        state_in <= "011";
        
      else
	state_in <= "110";
        
      end if;
    end if;

  when "011" => -- 6: Open, Danger, Down
    if En = '1' then
      if I = '1' then
        state_in <= "010";
        
      else
	state_in <= "111";
        
      end if;
    end if;
  
  when "010" => -- 7: Open, Danger, Up
    if En = '1' and I = '0' then
      state_in <= "000";
      
    end if;

  when others =>
    state_in <= (others=>'X');
end case;

end if;
end process;

State <= state_in;

end behv;
