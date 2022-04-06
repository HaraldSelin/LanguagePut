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
            
      start :start do        
        match(:box) {|m|
          #dosmth(m)
          s = Nodes::Scene.new
          m.eval(s)
          s.render()
        }        
      end
      
      rule :box do        
        match("put", "Box", "(", :atom, ",", :atom, ",", :atom, ",", :atom, ",", :atom, ",", :atom, ",", :atom, ")") {|_, _, _,  pos_x, _, pos_y, _, pos_z, _, color, _, size_x, _, size_y, _, size_z, _| Nodes::Box.new(pos_x, pos_y, pos_z, color, size_x, size_y, size_z)}                
      end
      
      rule :atom do
        match(Integer)
        match(String)        
      end
      
      # start :program do
      #   match(:instructions)
      # end
      
      # rule :instructions do
      #   match(:instructions, :instruction)
      #   match(:instruction)
      # end
      
      # rule :instruction do
        
      # end

      # rule :datatypes do
      #   match(:shapes) {|a| renderShape(a)}
      #   match(:shapes, ".(", int, int, int, ");") {|a, _, int,| renderShape(a)}
        
      #   match(Integer)
      #   match(Bool)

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
  
  def dosmth(m)
    # puts "test"  
    s = Nodes::Scene.new
    m.eval(s)
    s.render()    
  end
  
  def done(str)
    ["quit","exit","bye",""].include?(str.chomp)
  end
  
  def start
    str = File.read("test.txt")
    puts str
    puts "#{@diceParser.parse str}"
  end
end

s = Scene_parser.new.start
