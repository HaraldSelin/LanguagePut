require 'mittsu'

module Nodes

  @@variables = Hash.new

  def self.add(name, object)
    @@variables[name] = object
  end

  def self.get_variable(name)
    return @@variables[name]
  end

  
   def self.get_color(color)
      case color
      when "green"
        return (0x00ff00)
      when "blue"
        return (0x003cff)
      when "red"
        return (0xff0d00)
      when "yellow"
        return (0xffee00)
      when "black"
        return (0x000000)
      when "white"
        return (0xffffff)
      else
        "Color #{color} isn't a valid choice" #Throw exception?
        return (0xffffff)
      end
    end


  
  
  class Program
    def initialize(operations)
      @operations = operations
    end

    def eval(scene)
      print("Var")
      print("\n\n\n\n")
     # print(@var)
      
      @operations.each{|a|
          a.each {|b| b.eval(scene)}
      }
      scene.render()
    end
  end

  class Put
    def initialize(var)
      @var = var
    end
    def eval(scene)

      if @var.class == Nodes::Variable_Call
         @var = @var.eval(scene)
         @var.add_to_scene(scene)
      else
        print(@var)
        @var.add_to_scene(scene)
      end
    end
  end

  class Variable
    def initialize(identifier, name, type)
      Nodes::add(name, type)
     # if type.class == Nodes::Box and identifier == "Box"
        
      @type = type
    end

    def eval(scene)
         @type
    end
    
  end

  class Variable_Call
    def initialize(variable_name)
      @variable_name = variable_name
    end
    
    def eval(scene)
      Nodes::get_variable(@variable_name)
    end
  end
  
  class Box
    
    def initialize(pos_x, pos_y, pos_z, color, size_x, size_y, size_z)

      @pos_x = pos_x
      @pos_y = pos_y
      @pos_z = pos_z
      @color = color
      @size_x = size_x
      @size_y = size_y
      @size_z = size_z

      @box =  Mittsu::Mesh.new(
        Mittsu::BoxGeometry.new(@size_x, @size_y, @size_z),
        Mittsu::MeshBasicMaterial.new(color: Nodes::get_color(@color))
      )
      @box.position.set(@pos_x, @pos_y, @pos_z)
      
    end

    def eval(scene)
    end

    def add_to_scene(scene)
      scene.objects << [@box, scene.get_new_id]
    end

    
  end


  class Scene

    attr_accessor :objects, :mittsuscene, :camera, :renderer
    def initialize()
      @datatypes = []
      @id_counter = 0
      @objects = []
      @SCREEN_WIDTH = 800
      @SCREEN_HEIGHT = 600
      @ASPECT = @SCREEN_WIDTH.to_f / @SCREEN_HEIGHT.to_f

      @renderer = Mittsu::OpenGLRenderer.new width: @SCREEN_WIDTH, height: @SCREEN_HEIGHT, title: 'Hello, World!'

      @mittsuscene = Mittsu::Scene.new

      @camera = Mittsu::PerspectiveCamera.new(75.0, @ASPECT, 0.1, 1000.0)
      @camera.position.z = 5.0

    end

    
    def render()

      for object in objects
        puts object[0]
        @mittsuscene.add(object[0])
      end
      
      @renderer.window.run do
        #@box.rotation.x += 0.1
        #@box.rotation.y += 0.1
        

        
        @renderer.render(@mittsuscene, @camera)
      end
      
    end

    def get_object(id)
      return @objects.find { |el| el[1] == id }[0]
    end

    def get_new_id()
      @id_counter += 1
      return @id_counter
    end



  end
  
end




  # s = Nodes::Scene.new()

  # Nodes::Box.new(1, 1, 1, "green", 1, 1, 1).eval(s)

  # b = s.get_object(1)
  # b.position.set(0, 0, 0)
  # s.render()


 #Nodes::Box.new.add_box(s, 10.0,0.5,1.0,"green")



