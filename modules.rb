require 'mittsu'

module Nodes

  #class Start
   # attr_accessor :scene
   # @scene = Scene.new()
  #end
  


  

  class Scene

    attr_accessor :objects, :mittsuscene, :camera, :renderer

    
    def initialize()
      
      
      @objects = []
      @SCREEN_WIDTH = 800
      @SCREEN_HEIGHT = 600
      @ASPECT = @SCREEN_WIDTH.to_f / @SCREEN_HEIGHT.to_f

      @renderer = Mittsu::OpenGLRenderer.new width: @SCREEN_WIDTH, height: @SCREEN_HEIGHT, title: 'Hello, World!'

      @mittsuscene = Mittsu::Scene.new

      @camera = Mittsu::PerspectiveCamera.new(75.0, @ASPECT, 0.1, 1000.0)
      @camera.position.z = 5.0

    end

    
    def render(scene)

      for object in objects
        @mittsuscene.add(object[0])
      end
      
      @renderer.window.run do
        #@box.rotation.x += 0.1
        #@box.rotation.y += 0.1

        @renderer.render(@mittsuscene, @camera)
      end
      
    end

    def get_color(color)
    if color == "green"
      return (0x00ff00)
    end
  end
    
  end

  class Box
    
    def add_box(scene, x, y, z, color)
      @box = Mittsu::Mesh.new(
        Mittsu::BoxGeometry.new(x, y, z),
        Mittsu::MeshBasicMaterial.new(color: scene.get_color(color))
      )
      scene.objects << [@box, @id]
      
      
    end

  end
  

  
end

s = Nodes::Scene.new()

Nodes::Box.new.add_box(s, 1.0,1.0,1.0,"green")

Nodes::Box.new.add_box(s, 10.0,0.5,1.0,"green")

s.render(s)


