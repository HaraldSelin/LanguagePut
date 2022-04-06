require_relative 'rdparse.rb'
require_relative 'modules.rb'

class Scene_parser
  def initialize()
    @diceParser = Parser.new("Scene_parser") do
      
      token(/\w+/) {|m| m.to_s}
      token(/\s*\d+\s*/) {|m| m.to_i}
      #token(/[+-]?([0-9]*[.])?[0-9]+/) {|m| m.to_i }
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
        match(:datatypes) {|m| m}
      end

      rule(:datatypes) do
        match(:shapes){|m| m}
      end

      rule(:shapes) do
        match(:box){|m| m}
      end

       rule :box do        
         match("put", "Box", "(", :atom, ",", :atom, ",", :atom, ",", :atom, ",", :atom, ",", :atom, ",", :atom, ")") {|_, _, _,  pos_x, _, pos_y, _, pos_z, _, color, _, size_x, _, size_y, _, size_z, _| Nodes::Box.new(pos_x, pos_y, pos_z, color, size_x, size_y, size_z)}                
       end
       
       rule :atom do
         match(Integer)
         match(String)        
       end
       
      

      # rule :statements do
      #   match(:var_dek)
      #   match(:funk_dek)
      #   match(:if)
      #   match(:for)
      #   match(:function)
      # end
            
      # start :start do        
      #   match(:box) {|m|
      #     #dosmth(m)
      #     s = Nodes::Scene.new
      #     m.eval(s)
      #     s.render()
      #   }        
      # end
     

      # rule :shapes do
      #   match("Box")
      #   match("Sphere")
      #   match("Cylinder")
      #   match("Plane")
      #   match("Octahedron")
      #   match(String, "=", :datatypes)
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
      root_node = @diceParser.parse text
      s = Nodes::Scene.new()
      puts "#{root_node.eval(s)}"
    end
  end
end

Scene_parser.new.start()

