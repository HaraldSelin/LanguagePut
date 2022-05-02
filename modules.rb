# coding: utf-8
require 'mittsu'

module Nodes

  @@functions = Hash.new

  def self.add_function(name, node)
    @@functions[name] = node
  end

  def self.get_function(name)
    return @@functions[name]
  end

  

  @@variables = [Hash.new]
  @@scope_level = 0

  def self.increment_scope()
    @@variables.append(Hash.new)
    @@scope_level += 1
  end

  def self.decrement_scope()
    @@variables.pop(@@scope_level)
    @@scope_level -= 1
  end

  def self.add_variable(name, object)
    @@variables[@@scope_level][name] = object
    # print("add var named: ")
    # print("\n")
    # print(name)
    # print("\n")
    #print(@@scope_level)
  end

  

  def self.get_variable(name)
    # print("get var named: ")
    # print("\n")
    # print(name)
    # print("\n")
    @@scope_level.downto(0) do |level|
      if @@variables[level][name]
        return @@variables[level][name]
      end
      
    end
      #print(level)
      #print("\n")
      #if @@variables[level][name]
        #print(@@variables[level][name].class)
       # return @@variables[level][name]
      #end
    #end
  end

  def self.get_variables()
    #For debugging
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

  class Function_declaration 
    def initialize(name, args, block)
      @name = name
      @args = args[0]
      @block = block
      
    end

     def get_args()
      return @args
    end

    def get_block()
      return @block
    end

    def eval(scene)
      Nodes::add_function(@name, self)
    end
    
  end

  class Function_Call
    def initialize(name, args)
      @name = name
      @args = args
    end

    def eval(scene)
      Nodes::increment_scope()
      @function = Nodes::get_function(@name)
      @func_args = @function.get_args()

      if @args.get_len() == @func_args.length()
        
        for i in (0..@args.get_len()) do
          Nodes::add_variable(@func_args[i], @args.get_node(i))
          #print("\n\n\n\n")
          #print(@args.get_node(i))
          
        end
        
        
        @return = @function.get_block().eval(scene)
      else
       # print("")
        #skriv ut felmeddelande
      end

      if(@return.class == Nodes::Return)
        @return = @return.value(scene)
      end

      Nodes::decrement_scope()
      return @return
    end
    
  end

  class Param
    def initialize(args)
      @args = args[0]
    end

    def get_len()
      return @args.length()
    end
    
    def eval(scene)
      
      
    end

    def get_node(index)
      a = @args[index]
      if a.class == Nodes::Variable_Call
        return a.eval_get_node()
      else
        return a
      end
    end
  end



  class Block
    def initialize(content)
      @content = content
    end
    def eval(scene)
      
     # print("Calling block eval \n\n\n\n\n\n")
      @content.each do |a|
       # print(a.class)
       # print("\n\n")
        if a.class == Nodes::Return
          return a
        else

          eval_node = a.eval(scene)
          if eval_node.class == Nodes::Return
            return eval_node
          end
        end
        
        
          
      end
    end
  end

  class Return
    def initialize(data)
      @data = data
    end
    def eval(scene)
      self
    end

    def value(scene)
      
      @data.eval(scene)
    end
  end

  class IfNode
    def initialize(compare, block, elseblock=nil)
      @compare = compare
      @block = block
      @elseblock = elseblock
      
    end

    def eval(scene)
      if @compare.eval(scene)
        return @block.eval(scene)
      elsif @elseblock != nil
        return @elseblock.eval(scene)
      end
    end
  end

  class If_ElseIfNode
    def initialize(compare, block, elseifnodes, elseblock=nil)
      @compare = compare
      @block = block
      @elseifnodes = elseifnodes
      @elseblock = elseblock
      
    end

    def eval(scene)

      if @compare.eval(scene)
        return @block.eval(scene)

      else
        @elseifnodes.each do |node|

          @temp = node.eval(scene)

          # print("Klass: \n")
          # print(@temp.class)
          # print("värde: \n")
          # print(@temp)
          # print("\n")
          

          if @temp.class == Nodes::Return
            # print("Returnnode värde: ")
            return @temp
          else
            if @temp
              return 0
            end
          end
        end

        if @elseblock != nil
          return @elseblock.eval(scene)
        end
        
      end
      
    end
  end

  class ElseIfNode
    def initialize(compare, block)
      @compare = compare
      @block = block
    end

    def eval(scene)
      if @compare.eval(scene)
        @return = @block.eval(scene)
        if @return.class == Nodes::Return
          return @return

        else
          return true
        end
      else
        return false
      end
        
    end
  end

  class WhileNode
    def initialize(compare, block)
      @compare = compare
      @block = block
    end
    def eval(scene)

      while(@compare.eval(scene))
        @return = @block.eval(scene)

        if @return.class == Nodes::Return
          return @return
        end
      end
      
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

      @name = name
      @type = type
    end

    def eval(scene)
      Nodes::add_variable(@name, @type)
      @type.eval(scene)
    end

    def get_name()
      return @name
    end
    
  end

  class Variable_Update
    def initialize(name, type)
      @name = name
      @type = type

      
      
    end
    def eval(scene)
      if Nodes::get_variable(@name)
        @value = @type.eval(scene)
        
        if @value.class == Float
          Nodes::add_variable(@name, Nodes::FloatNode.new(@value))
        elsif @value.class == TrueClass
          Nodes::add_variable(@name, Nodes::BoolNode.new(@value))
        elsif @value.class == FalseClass
          Nodes::add_variable(@name, Nodes::BoolNode.new(@value))
        else
          Nodes::add_variable(@name, @type.eval(scene))
        end
      end
    end
  end

  class Variable_Call
    def initialize(variable_name)
      @variable_name = variable_name
    end

    def get_name()
      return @variable_name
    end
    
    def eval(scene)
      Nodes::get_variable(@variable_name).eval(scene)
    end

    def eval_get_node()  
      if Nodes::get_variable(@variable_name).class == Nodes::Variable_Call
        return Nodes::get_variable(@variable_name).eval_get_node()
        
      else
        return Nodes::get_variable(@variable_name)
      end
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
      @box.scale.set(@size_x.eval(scene), @size_y.eval(scene), @size_z.eval(scene))
     self
    end

    def rotate(x_axis, y_axis, z_axis)
      @box.rotation.x += x_axis
      @box.rotation.y += y_axis
      @box.rotation.z += z_axis
    end

    def rotateX(axis)
      @box.rotation.x += axis
    end
    
    def rotateY(axis)
      @box.rotation.y += axis
      
    end
    
    def rotateZ(axis)
      @box.rotation.z += axis
    end

    def print_box(scene)
      print("\nBox values: ")
      print(@pos_x.eval(scene))
      print("\n")
      print(@pos_y.eval(scene))
      print("\n")
      print(@pos_z.eval(scene))
      print("\n")
      print(@size_x.eval(scene))
      print("\n")
      print(@size_y.eval(scene))
      print("\n")
      print(@size_z.eval(scene))
      print("\n")
    end

    def add_to_scene(scene)
       temp =  Mittsu::Mesh.new(
        Mittsu::BoxGeometry.new(1, 1, 1),
        Mittsu::MeshBasicMaterial.new(color: Nodes::get_color(@color))
       )
       temp.position.set(@pos_x.eval(scene), @pos_y.eval(scene), @pos_z.eval(scene))
       temp.scale.set(@size_x.eval(scene), @size_y.eval(scene), @size_z.eval(scene))
       temp.rotation.x = @box.rotation.x
       temp.rotation.y = @box.rotation.y
       temp.rotation.z = @box.rotation.z
       scene.objects << temp
    end
  end
  
  class RotationNode
    def initialize(shape, axis, x_rotation, y_rotation = nil, z_rotation = nil)
      @shape = shape
      @axis = axis
      @x_rotation = x_rotation
      @y_rotation = y_rotation
      @z_rotation = z_rotation
    end
    
    def eval(scene)
      if @axis == "all"
        @shape.eval(scene).rotate(@x_rotation.eval(scene), @y_rotation.eval(scene), @z_rotation.eval(scene))
      elsif  @axis == "x"
        @shape.eval(scene).rotateX(@x_rotation.eval(scene))
      elsif  @axis == "y"
        @shape.eval(scene).rotateY(@x_rotation.eval(scene))
      elsif   @axis == "z"
        @shape.eval(scene).rotateZ(@x_rotation.eval(scene))
      end
    end
  end
  
  class Comparison
    def initialize(a, b, c)
      @a = a
      @b = b
      @c = c
    end
    
    def eval(scene)
      return instance_eval("#{@a.eval(scene)} #{@b} #{@c.eval(scene)}")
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

  class BoolNode
    def initialize(a)

      case a
      when "true"
        @a = true
      when "false"
        @a = false
      else
        print("hejsan du gjore lite fel nu hörru")
      end
        
        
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
      @camera.position.z = 10.0

    end
    
    def render()

      for object in objects
        @mittsuscene.add(object)
      end
      
      @renderer.window.run do
        if @renderer.window.key_down?(GLFW_KEY_W)
          @camera.translate_z(-0.1)
        end
        if @renderer.window.key_down?(GLFW_KEY_S)
          @camera.translate_z(0.1)
        end
        if @renderer.window.key_down?(GLFW_KEY_A)
          @camera.translate_x(-0.1)
        end
        if @renderer.window.key_down?(GLFW_KEY_D)
          @camera.translate_x(0.1)
        end

        if @renderer.window.key_down?(GLFW_KEY_SPACE)
          @camera.translate_y(0.1)
        end

        if @renderer.window.key_down?(GLFW_KEY_LEFT_CONTROL)
         @camera.translate_y(-0.1)
        end

        
        if @renderer.window.key_down?(GLFW_KEY_UP)
          @camera.rotate_x(0.05)
        end
        if @renderer.window.key_down?(GLFW_KEY_DOWN)
          @camera.rotate_x(-0.05)
        end
        if @renderer.window.key_down?(GLFW_KEY_LEFT)
           @camera.rotate_y(0.05)
        end
        if @renderer.window.key_down?(GLFW_KEY_RIGHT)
          @camera.rotate_y(-0.05)
        end
        @renderer.render(@mittsuscene, @camera)
      end
    end
  end
end
