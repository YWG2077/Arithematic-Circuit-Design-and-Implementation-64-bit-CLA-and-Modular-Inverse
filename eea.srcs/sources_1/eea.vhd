library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity field_inverse_eea is
Generic (
    input_width : integer := 64
);
Port (
    clk	: in STD_LOGIC;
    reset : in STD_LOGIC;
    input_r	: in std_logic;
    u : in STD_LOGIC_VECTOR(input_width-1 downto 0);
    v : in STD_LOGIC_VECTOR(input_width-1 downto 0);
    done : out STD_LOGIC;
    inverse : out STD_LOGIC_VECTOR(input_width-1 downto 0)
);
end field_inverse_eea;

architecture Behavioral of field_inverse_eea is
    type state_type is (idle, input_1, input_10, calc, u_half, x1_modify, v_half, x2_modify, 
                        usubv1, usubv2, usubv3, vsubu1, vsubu2, vsubu3, final_stage, final_add, final_sub, end_stage);
    signal state : state_type := idle;
    signal adder_a, adder_b : STD_LOGIC_VECTOR(input_width-1 downto 0);
    signal adder_neg_b      : STD_LOGIC := '0';
    signal adder_s          : STD_LOGIC_VECTOR(input_width-1 downto 0);
    signal adder_s_full          : STD_LOGIC_VECTOR(input_width downto 0);
    signal internal_u, internal_v: STD_LOGIC_VECTOR(input_width-1 downto 0);
    signal x1, x2: STD_LOGIC_VECTOR(input_width-1 downto 0);
    signal prime: STD_LOGIC_VECTOR(input_width-1 downto 0);
    signal finalresult: STD_LOGIC_VECTOR(input_width-1 downto 0);
begin

----------------------------------------------------------------------------------
	-- Please implement your logic and FSM solution here
	-- Instantiate the adder(s) instead of using STD NUMERIC
----------------------------------------------------------------------------------
    adder_instance: entity work.adder
        port map (
            a     => adder_a,
            b     => adder_b,
            neg_b => adder_neg_b,
            s => adder_s_full
    );
    adder_s <= adder_s_full(input_width-1 downto 0);
            
    
    process(all)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                state <= idle;
                internal_u <= (others => '0');
                internal_v <= (others => '0');
                x1 <= (others => '0');
                x2 <= (others => '0');
                prime <= (others => '0');
                inverse <= (others => '0');
                done <= '0';
            else
                case state is
                when idle =>
                    if input_r = '1' then
                        state <= input_1;
                        internal_u <= u;
                        internal_v <= v;
                        prime <= v;
                        x1 <= (input_width-1 downto 1 => '0') & '1';
                        x2 <= (others => '0');
                    end if;
                    
                when input_1 =>
                    if input_r = '0' then
                        state <= input_10;
                    end if;
                
                when input_10 =>
                    state <= calc;
                    
                when calc =>
                    if internal_u = (input_width-1 downto 1 => '0') & '1' then
                        state <= final_stage;
                        finalresult <= x1;
                    elsif internal_v = (input_width-1 downto 1 => '0') & '1' then
                        state <= final_stage;
                        finalresult <= x2;
                    elsif internal_u(0) = '0' then
                        state <= u_half;
                        internal_u <= internal_u(input_width - 1) & internal_u(input_width - 1 downto 1);
                        adder_a <= x1;
                        adder_neg_b <= '0';
                        if x1(0) = '0' then
                            adder_b <= (others => '0');
                        else 
                            adder_b <= prime;
                        end if;
                    elsif internal_v(0) = '0' then
                        state <= v_half;
                        internal_v <= internal_v(input_width - 1) & internal_v(input_width - 1 downto 1);
                        adder_a <= x2;
                        adder_neg_b <= '0';
                        if x2(0) = '0' then
                            adder_b <= (others => '0');
                        else 
                            adder_b <= prime;
                        end if;
                    elsif internal_u >= internal_v then
                        state <= usubv1;
                        adder_a <= internal_u;
                        adder_b <= internal_v;
                        adder_neg_b <= '1';
                    elsif internal_u < internal_v then
                        state <= vsubu1;
                        adder_a <= internal_v;
                        adder_b <= internal_u;
                        adder_neg_b <= '1';
                    end if;
                    
                when u_half =>
                    state <= x1_modify;
                    x1 <= adder_s(input_width-1) & adder_s(input_width-1 downto 1);
                
                when x1_modify =>
                    state <= calc;
                    
                when v_half =>
                    state <= x2_modify;
                    x2 <= adder_s(input_width-1) & adder_s(input_width-1 downto 1);
                
                when x2_modify =>
                    state <= calc;
                
                when usubv1 =>
                    state <= usubv2;
                    internal_u <= adder_s;
                    adder_a <= x1;
                    adder_b <= x2;
                    adder_neg_b <= '1';
                
                when usubv2 =>
                    state <= usubv3;
                    x1 <= adder_s;
                
                when usubv3 =>
                    state <= calc;
                    
                when vsubu1 =>
                    state <= vsubu2;
                    internal_v <= adder_s;
                    adder_a <= x2;
                    adder_b <= x1;
                    adder_neg_b <= '1';
                    
                when vsubu2 =>
                    state <= vsubu3;
                    x2 <= adder_s;
                    
                when vsubu3 =>
                    state <= calc;
                    
                when final_stage =>
                    if finalresult(input_width - 1) = '1' then
                        state <= final_add;
                        adder_a <= finalresult;
                        adder_b <= prime;
                        adder_neg_b <= '0';
                    elsif finalresult >= prime then
                        state <= final_sub;
                        adder_a <= finalresult;
                        adder_b <= prime;
                        adder_neg_b <= '1';
                    else
                        state <= end_stage;
                        done <= '1';
                        inverse <= finalresult;
                    end if; 
                    
                when final_add =>
                    state <= final_stage;
                    finalresult <= adder_s;
                    
                when final_sub =>
                    state <= final_stage;
                    finalresult <= adder_s;
                
                when end_stage =>
                    state <= idle;
                    internal_u <= (others => '0');
                    internal_v <= (others => '0');
                    x1 <= (others => '0');
                    x2 <= (others => '0');
                    prime <= (others => '0');
                    inverse <= (others => '0');
                    done <= '0';
                    
                when others =>
                    state <= idle;
                    internal_u <= (others => '0');
                    internal_v <= (others => '0');
                    inverse <= (others => '0');
                    x1 <= (others => '0');
                    x2 <= (others => '0');
                    prime <= (others => '0');
                    done <= '0';
                        
                end case;
            end if;
        end if;
                
    end process;
    

end Behavioral;
