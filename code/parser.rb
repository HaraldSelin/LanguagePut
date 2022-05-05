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

        match("Function", String, "(", ")", "{", :block, "}") {|_, name, _, _, _, block, _| Nodes::Function_declaration.new(name, block)}

        match("Function", String, "(", :function_declaration_params, ")", "{", :block, "}") {|_, name, _, args, _, _, block, _| Nodes::Function_declaration.new(name, block, args)}

        
      end

      rule :function_declaration_params do
        match(:function_declaration_params, ",", :words) {|a, _, b| a + [b]}
        match(:words) {|m| [m]}
      end
      rule :words do
        match(/\w+/) {|m| m}
      end

      rule :block do
        match(:statements) {|a| Nodes::Block.new(a)}
      end


      rule :statements do
        match(:statements, :statement) {|a, b| a + [b]}
        match(:statement) {|a| [a]}
      end

      rule :statement do
        match(:return) {|m| m}
        match(:if) {|m| m}
        match(:while) {|m| m}
        match(:variable_declaration) {|m| m}
        match(:function_call) {|m| m}
        match(:put){|m| m}
        match(:rotate){|m| m}
      end


      rule :return do
        match("return", :datatypes) {|_, data| Nodes::Return.new(data)}
      end   

      rule :if do

        match("if", "(", :bool_chain, ")", "{", :block, "}", :elseif_multiple, "else", "{", :block, "}") {|_, _, compare, _, _, block, _, nodes, _, _, elseblock, _| Nodes::If_ElseIfNode.new(compare, block, nodes, elseblock)}

        match("if", "(", :bool_chain, ")", "{", :block, "}", :elseif_multiple) {|_, _, compare, _, _, block, _, nodes| Nodes::If_ElseIfNode.new(compare, block, nodes)}

        match("if", "(", :bool_chain, ")", "{", :block, "}", "else", "{", :block, "}") {|_, _, compare, _, _, block, _, _, _, elseblock, _| Nodes::IfNode.new(compare, block, elseblock)}

        match("if", "(", :bool_chain, ")", "{", :block, "}") {|_, _, compare, _, _, block, _| Nodes::IfNode.new(compare, block)}

        
      end

      rule :elseif_multiple do
      match(:elseif_multiple, :elseif) {|a, b| a + [b]}
      match(:elseif) {|a| [a]}
    end

      rule :elseif do
        match("elseif", "(", :bool_chain, ")", "{",:block, "}"){|_, _, compare, _, _, block, _| Nodes::ElseIfNode.new(compare, block)}
      end

      rule :while do
        match("while", "(", :comparison, ")", "{", :block, "}") {|_, _, compare, _, _, block, _| Nodes::WhileNode.new(compare, block)}
      end
      
      
      rule :function_call do
        match(/\w+/, "(", ")") {|name, _, _| Nodes::Function_Call.new(name)}
        match(/\w+/, "(", :function_call_params, ")") {|name, _, args, _| Nodes::Function_Call.new(name, args)}

      end


      rule :function_call_params do
        match(:arguments) {|m| Nodes::Param.new(m)}
      end

      rule :arguments do
        match(:arguments, ",", :argument) {|a, _, b| a + [b]}
        match(:argument) {|a| [a]}
      end

      rule :argument do
        match(:datatypes) {|a| [a]}
      end

      rule :variable_declaration do
        match(:data_identifier, /\w+/, "=", :datatypes){|identifier, name, _, type| Nodes::Variable.new(name, type, identifier)}
        match(/\w+/, "=", :datatypes){| name, _, type| Nodes::Variable_Update.new(name, type)}
        
      end
      
      rule :data_identifier do
        match("shape") {|m| m}
        match("float") {|m| m}
        match("bool") {|m| m}
      end
   
      
      rule :put do
        match("put", :shapes) {|_, m| Nodes::Put.new(m)}
        match("put", :variable) {|_, m| Nodes::Put.new(m)}
      end

      rule :rotate do
        match(:datatypes, ".", "rotate", "(", :simple_math, ",", :simple_math, ",",:simple_math,")"){|shape, _, _, _, x_axis, _, y_axis, _, z_axis, _|  Nodes::RotationNode.new(shape, "all", x_axis, y_axis, z_axis)}
        match(:datatypes, ".", "rotateX", "(", :simple_math, ")"){|shape, _, _, _, degree, _| Nodes::RotationNode.new(shape, "x", degree)}
        match(:datatypes, ".", "rotateY", "(", :simple_math, ")"){|shape, _, _, _, degree, _| Nodes::RotationNode.new(shape, "y", degree)}
        match(:datatypes, ".", "rotateZ", "(", :simple_math, ")"){|shape, _, _, _, degree, _| Nodes::RotationNode.new(shape, "z", degree)}
      end
      
      rule :datatypes do
        match(:shapes){|m| m}
        match(:function_call) {|m| m}
        match(:expr) {|m| m}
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

      rule :expr do
        match(:simple_math) {|m| m}  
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

      rule :comparison do
        match("!", :comparison){|_, a| Nodes::NegaBool.new(a)}
        match(:bool) {|m| m}
        match(:simple_math, :compare, :simple_math) {|a, b, c| Nodes::Comparison.new(a, b, c)}

      end

      rule :bool_chain do
        match(:bool_chain, :bool_compare, :comparison){|a, b, c| Nodes::BoolChain.new(a, b, c)}
        match(:comparison)
      end
      

      rule :bool do
        match("true") {|m| Nodes::BoolNode.new(m)}
        match("false") {|m| Nodes::BoolNode.new(m)}
      end
      
      rule :compare do
        match("=", "=") {|m, n| m + n}
        match("!", "=") {|m, n| m + n}
        match(">", "=") {|m, n| m + n}
        match("<", "=") {|m, n| m + n}
        match("<") {|m| m}
        match(">") {|m| m}
      end

      rule :bool_compare do
        match("&", "&") {|m, n| m + n}
        match("|", "|") {|m, n| m + n}
      end
      
      rule :atom do
        match(Float) {|m| Nodes::FloatNode.new(m)}
        match("(", :expr, ")") {|_, m, _| m}
        match(:variable) {|m| m}
      end
  
      rule :variable do
        match(/\w+/){|m| Nodes::Variable_Call.new(m)}
      end

    end
  end
  
  def start

    if ARGV.length >= 1 
      file = File.open(ARGV[0])
      text = file.read
      if(file.eof?)
      root_node = @Scene_parser.parse text
      s = Nodes::Scene.new()
      puts "#{root_node.eval(s)}"
    end
    else
      puts "Wrong number of arguments"
    end
  end

  def log(state = false)
    if state
      @Scene_parser.logger.level = Logger::DEBUG
    else
      @Scene_parser.logger.level = Logger::WARN
    end
  end 
end

s = Scene_parser.new
s.log
s.start
