library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity eight_bit_adder is
Generic (
    eight_input_width : integer := 8
);
Port (
    a : in STD_LOGIC_VECTOR(eight_input_width-1 downto 0);
    b : in STD_LOGIC_VECTOR(eight_input_width-1 downto 0);
    cin : in STD_LOGIC;
    sum : out STD_LOGIC_VECTOR(eight_input_width-1 downto 0);
    cout: out STD_LOGIC
);
end eight_bit_adder;

architecture Behavioral of eight_bit_adder is
signal p : STD_LOGIC_VECTOR(eight_input_width-1 downto 0);
signal g : STD_LOGIC_VECTOR(eight_input_width-1 downto 0);
signal c : STD_LOGIC_VECTOR(eight_input_width downto 0);
begin
    p <= a xor b;
    g <= a and b;
    c(0) <= cin;
    c(1) <= g(0) or (p(0) and c(0));
    c(2) <= g(1) or (p(1) and g(0)) or (p(1) and p(0) and c(0));
    c(3) <= g(2) or (p(2) and g(1)) or (p(2) and p(1) and g(0)) or (p(2) and p(1) and p(0) and c(0));
    c(4) <= g(3) or (p(3) and g(2)) or (p(3) and p(2) and g(1)) or (p(3) and p(2) and p(1) and g(0))
          or (p(3) and p(2) and p(1) and p(0) and c(0));
    c(5) <= g(4) or (p(4) and g(3)) or (p(4) and p(3) and g(2)) or (p(4) and p(3) and p(2) and g(1))
          or (p(4) and p(3) and p(2) and p(1) and g(0))
          or (p(4) and p(3) and p(2) and p(1) and p(0) and c(0));
    c(6) <= g(5) or (p(5) and g(4)) or (p(5) and p(4) and g(3)) or (p(5) and p(4) and p(3) and g(2))
          or (p(5) and p(4) and p(3) and p(2) and g(1))
          or (p(5) and p(4) and p(3) and p(2) and p(1) and g(0))
          or (p(5) and p(4) and p(3) and p(2) and p(1) and p(0) and c(0));
    c(7) <= g(6) or (p(6) and g(5)) or (p(6) and p(5) and g(4)) or (p(6) and p(5) and p(4) and g(3))
          or (p(6) and p(5) and p(4) and p(3) and g(2))
          or (p(6) and p(5) and p(4) and p(3) and p(2) and g(1))
          or (p(6) and p(5) and p(4) and p(3) and p(2) and p(1) and g(0))
          or (p(6) and p(5) and p(4) and p(3) and p(2) and p(1) and p(0) and c(0));
    c(8) <= g(7) or (p(7) and g(6)) or (p(7) and p(6) and g(5)) or (p(7) and p(6) and p(5) and g(4))
          or (p(7) and p(6) and p(5) and p(4) and g(3))
          or (p(7) and p(6) and p(5) and p(4) and p(3) and g(2))
          or (p(7) and p(6) and p(5) and p(4) and p(3) and p(2) and g(1))
          or (p(7) and p(6) and p(5) and p(4) and p(3) and p(2) and p(1) and g(0))
          or (p(7) and p(6) and p(5) and p(4) and p(3) and p(2) and p(1) and p(0) and c(0));
    
    sum(0) <= p(0) xor c(0);
    sum(1) <= p(1) xor c(1);
    sum(2) <= p(2) xor c(2);
    sum(3) <= p(3) xor c(3);
    sum(4) <= p(4) xor c(4);
    sum(5) <= p(5) xor c(5);
    sum(6) <= p(6) xor c(6);
    sum(7) <= p(7) xor c(7);
    
    cout <= c(8);

    
end Behavioral; 

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity adder is
Generic (
    input_width : integer := 64
);
Port (
----------------------------------------------------------------------------------
	-- You are free to change the port definition of adder if this does not fit
----------------------------------------------------------------------------------
    a : in STD_LOGIC_VECTOR(input_width-1 downto 0);
    b : in STD_LOGIC_VECTOR(input_width-1 downto 0);
    neg_b : in STD_LOGIC; -- '0' for addition, '1' for subtraction
    s : out STD_LOGIC_VECTOR(input_width downto 0)
);
attribute dont_touch : string;
attribute dont_touch of adder : entity is "true";
end adder;

architecture Behavioral of adder is
signal cin0 : STD_LOGIC;
signal regb : STD_LOGIC_VECTOR(input_width-1 downto 0);
signal carry : STD_LOGIC_VECTOR(8 downto 0);
signal sum_submodules: STD_LOGIC_VECTOR(input_width-1 downto 0);
begin
    process(neg_b, b)
    begin
        if neg_b = '1' then
            regb <= not b;
            cin0 <= '1';
        else
            regb <= b;
            cin0 <= '0';
        end if;
    end process;
    carry(0) <= cin0;
    gen_adders: for i in 0 to 7 generate
        begin
            adder_instance: entity work.eight_bit_adder
                port map(
                    a => a(i*8+7 downto i*8),
                    b => regb(i*8+7 downto i*8),
                    cin => carry(i),
                    sum => sum_submodules(i*8+7 downto i*8),
                    cout => carry(i+1)
                );
         end generate;
     s <= carry(8) & sum_submodules;
end Behavioral;
