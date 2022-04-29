require_relative 'rdparse.rb'
require_relative 'modules.rb'

class Scene_parser
  def initialize()
    @Scene_parser = Parser.new("Scene_parser") do
      token(/\s*[+-]?([0-9]*[.])?[0-9]+\s*/) {|m| m.to_f }
      token(/\w+/) {|m| m.to_s}
      #token(/\s*([-]?\d+[.]\d+)\s*/){|m| m.to_f}
      #token(/\s*([-]?\d+)\s*/) {|m| m.to_i}
      token(/\s+/)
      token(/./) {|m| m }

      start :program do
        match(:instructions) {|var|
          Nodes::Program.new(var)         
        }
      end
      
      rule :instructions do
        match(:instructions, :instruction) {|a, b| a + [b]}
        match(:instruction) {|a| [a]}
      end
      
      rule :instruction do
        
        match(:function_declaration) {|m| [m]}
        match(:statements) {|m| m}
      end

      rule :function_declaration do
        match("Function", String, "(", :arguments, ")", "{", :block, "}") {|_, name, _, args, _, _, block, _| Nodes::Function_declaration.new(name, args, block)}
      end

      rule :function_call do
        match(/\w+/, "(", :param, ")") {|name, _, args, _| Nodes::Function_Call.new(name, args)}
      end

      rule :param do
        match(:arguments) {|m| Nodes::Param.new(m)}
      end

      rule :arguments do
        match(:arguments, :argument) {|a, b| a + [b]}
        match(:argument) {|a| [a]}
      end

      rule :argument do
        match(:datatypes) {|a| [a]}
      end

      rule :block do
        match(:statements) {|a| Nodes::Block.new(a)}
      end

      rule :return do
        match("return", :datatypes) {|_, data| Nodes::Return.new(data)}
      end

      rule :statements do
        match(:statements, :statement) {|a, b| a + [b]}
        match(:statement) {|a| [a]}
      end

      rule :statement do
        match(:return) {|m| m}
        match(:function_call) {|m| m}
        match(:variable_declaration) {|m| m}
        match(:put){|m| m}
      end
      
      rule :put do
        match("put", :shapes) {|_, m| Nodes::Put.new(m)}
        match("put", :variable) {|_, m| Nodes::Put.new(m)}
      end
      
      rule :variable_declaration do
        match(:data_identifier, /\w+/, "=", :datatypes){|identifier, name, _, type| Nodes::Variable.new(name, type, identifier)}
        match(/\w+/, "=", :datatypes){| name, _, type| Nodes::Variable_Update.new(name, type)}
        
      end
      
      rule :data_identifier do
        match("shape") {|m| m}
        match("int") {|m| m}
        match("bool") {|m| m}
      end
      
      rule :datatypes do
        match(:shapes){|m| m}
        match(:function_call) {|m| m}
        match(:expr) {|m| m}

        
      end

      rule :expr do
        #match(:comparison) {|m| m}
        match(:simple_math) {|m| m}  
      end

      rule :comparison do
        match(:simple_math, :compare, :simple_math) {|a, b, c| Nodes::Comparison.new(a, b, c)}

        match(:bool) {|m| m}
      end


      rule :bool do
        match("True") {|m| Nodes::BoolNode.new(m)}
        match("False") {|m| Nodes::BoolNode.new(m)}
      end
      
      rule :compare do
        match("==") {|m| m}
        match("!=") {|m| m}
        match(">=") {|m| m}
        match("<=") {|m| m}
        match("<") {|m| m}
        match(">") {|m| m}

      end

      rule :simple_math do
        match(:simple_math, "+", :complicated_math) {|a, _, b| Nodes::Adder.new(a, b)}
        match(:simple_math, "-", :complicated_math) {|a,_,b| Nodes::Subtracter.new(a,b)}
        match(:complicated_math)
      end

      rule :complicated_math do
        match(:complicated_math, "*", :atom) {|a, _, b| Nodes::Multiplier.new(a,b)}
        match(:complicated_math, "/", :atom) {|a, _, b| Nodes::Divider.new(a,b)}
        match(:atom)
      end

      rule :variable do
        match(/\w+/){|m| Nodes::Variable_Call.new(m)}
      end

      rule :shapes do
        match(:box){|m| m}
      end

      rule :box do
        
         match("Box", "(", :simple_math, ",", :simple_math, ",", :simple_math, ",", :str, ",", :simple_math, ",", :simple_math, ",", :simple_math, ")") {|_, _,  pos_x, _, pos_y, _, pos_z, _, color, _, size_x, _, size_y, _, size_z, _| Nodes::Box.new(pos_x, pos_y, pos_z, color, size_x, size_y, size_z)}
         
         match("Box", "(", :simple_math, ",", :simple_math, ",", :simple_math, ",", :str, ")") {|_, _,  pos_x, _, pos_y, _, pos_z, _, color, _,| Nodes::Box.new(pos_x, pos_y, pos_z, color, Nodes::FloatNode.new(1), Nodes::FloatNode.new(1), Nodes::FloatNode.new(1))}
         
         match("Box", "(", :simple_math, ",", :simple_math, ",", :simple_math, ",", :simple_math, ",", :simple_math, ",", :simple_math,  ")") {|_, _,  pos_x, _, pos_y, _, pos_z, _, size_x, _, size_y, _, size_z, _| Nodes::Box.new(pos_x, pos_y, pos_z, "white", size_x, size_y, size_z)}
         
         match("Box", "(", :simple_math, ",", :simple_math, ",", :simple_math, ")") {|_, _,  pos_x, _, pos_y, _, pos_z, _,| Nodes::Box.new(pos_x, pos_y, pos_z, "white", Nodes::FloatNode.new(1), Nodes::FloatNode.new(1), Nodes::FloatNode.new(1))} 
      end

      rule :str do
        match("\"", String, "\"") {|_, m, _| m}
      end

      
      rule :atom do

        match(Float) {|m| Nodes::FloatNode.new(m)}
        match("(", :expr, ")") {|_, m, _| m}
        match(:variable) {|m| m}
      end
       

      # rule :statements do
      #   match(:var_dek)
      #   match(:funk_dek)
      #   match(:if)
      #   match(:for)
      #   match(:function)
      # end
            
    
     

      # rule :shapes do
      #   match("Box")
      #   match("Sphere")
      #   match("Cylinder")
      #   match("Plane")
      #   match("Octahedron")
      # end

    end
  end
  
  def done(str)
    ["quit","exit","bye",""].include?(str.chomp)
  end
  
  def start
    file = File.open("test.txt")
    text = file.read

    
    if(file.eof?)
      root_node = @Scene_parser.parse text
      s = Nodes::Scene.new()
      puts "#{root_node.eval(s)}"
    end
  end
end

Scene_parser.new.start()

