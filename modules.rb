# coding: utf-8
require 'mittsu'

module Nodes

  @@variables = Hash.new

  def self.add_variable(name, object)
    @@variables[name] = object
  end

  def self.get_variable(name)
    return @@variables[name]
  end

  def self.get_variables()
    return @@variables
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
      @var = @var.eval(scene)
      @var.add_to_scene(scene)
    end
  end

  class Variable
    def initialize(name, type, identifier)

      Nodes::add_variable(name, type)
      @type = type
    end

    def eval(scene)
      @type.eval(scene)
    end
    
  end

  class Variable_Update
    def initialize(name, type)
      @name = name
      @type = type

      if Nodes::get_variable(name)
        Nodes::add_variable(name, type)
      end
      
    end
    def eval(scene)
    end
  end

  class Variable_Call
    def initialize(variable_name)
      @variable_name = variable_name
    end
    
    def eval(scene)
      Nodes::get_variable(@variable_name).eval(scene)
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
        Mittsu::BoxGeometry.new(1, 1, 1),
        Mittsu::MeshBasicMaterial.new(color: Nodes::get_color(@color))
      )
      
    end

    def eval(scene)
      @box.position.set(@pos_x.eval(scene), @pos_y.eval(scene), @pos_z.eval(scene))
      print("\n\n\n\n\n\n")
      print("\n scale x: ")
      print(@box.scale.x)
      print("\n scale y: ")
      print(@box.scale.y)
      print("\n scale x after eval: ")
      print(@size_x.eval(scene))
      @box.scale.set(@size_x.eval(scene), @size_y.eval(scene), @size_z.eval(scene))
      #@box.scale.y = @size_y.eval(scene)
      #@box.scale.z = @size_z.eval(scene)

     self
    end

    def add_to_scene(scene)
      scene.objects << @box
    end

    
  end


  class Adder
    def initialize(a, b)
      @a = a
      @b = b
    end

    def eval(scene)
      return @a.eval(scene) + @b.eval(scene)
    end
    
  end
  
  class Subtracter
    def initialize(a, b)
      @a = a
      @b = b
    end

    def eval(scene)
      return @a.eval(scene) - @b.eval(scene)
    end
    
  end

  class Multiplier
    def initialize(a, b)
      @a = a
      @b = b
    end

    def eval(scene)
      return @a.eval(scene) * @b.eval(scene)
    end
    
  end

  class Divider
    def initialize(a, b)
      @a = a
      @b = b
    end

    def eval(scene)
      return @a.eval(scene) / @b.eval(scene)
    end
    
  end

  class FloatNode
    def initialize(a)
      @a = a
    end

    def eval(scene)
      return @a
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
        @mittsuscene.add(object)
      end
      
      @renderer.window.run do
        #@box.rotation.x += 0.1
        #@box.rotation.y += 0.1
        

        
        @renderer.render(@mittsuscene, @camera)
      end
    end
  end
  
end

