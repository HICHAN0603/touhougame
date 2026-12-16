#==============================================================================
# ■ Window_Base
#==============================================================================
class Window_Base < Window
  alias xrxs_mp7_initialize initialize
  def initialize(x, y, width, height)
    xrxs_mp7_initialize(x, y, width, height)
    if 
  $scene.is_a?(Scene_Item) or 
       $scene.is_a?(Scene_Skill) or 
       $scene.is_a?(Scene_Equip) or 
       $scene.is_a?(Scene_Status) or 
       $scene.is_a?(Scene_Save) or
       $scene.is_a?(Scene_Lvup) or 
       #$scene.is_a?(Scene_Task) or 
       $scene.is_a?(Scene_Formation) or
       $scene.is_a?(Scene_MonsterBook) or
       #$scene.is_a?(Scene_Recycle) or
       $scene.is_a?(Scene_End)
      self.opacity = 0
      self.back_opacity = 0
    end
  end
end

module XRXS_MP7_Module
  def create_spriteset
    @spriteset = Spriteset_Map.new
  end
  
  def dispose_spriteset
    return if @spriteset.nil?
    begin
      @spriteset.dispose
    rescue
      # 忽略所有释放错误
    end
    @spriteset = nil
  end
end


class Scene_Item
  include XRXS_MP7_Module
  alias xrxs_mp7_main main
  def main
    create_spriteset
    xrxs_mp7_main
    dispose_spriteset
  end
end

class Scene_Skill
  include XRXS_MP7_Module
  alias xrxs_mp7_main main
  def main
    create_spriteset
    xrxs_mp7_main
    dispose_spriteset
  end
end

class Scene_Equip
  include XRXS_MP7_Module
  alias xrxs_mp7_main main
  def main
    create_spriteset
    xrxs_mp7_main
    dispose_spriteset
  end
end
=begin
class Scene_Status
  include XRXS_MP7_Module
  alias xrxs_mp7_main main
  def main
    create_spriteset
    xrxs_mp7_main
    dispose_spriteset
  end
end
=end
class Scene_Save
  include XRXS_MP7_Module
  alias xrxs_mp7_main main
  def main
    create_spriteset
    xrxs_mp7_main
    dispose_spriteset
  end
end

class Scene_End
  include XRXS_MP7_Module
  alias xrxs_mp7_main main
  def main
    create_spriteset
    xrxs_mp7_main
    dispose_spriteset
  end
end

class Scene_Lvup
  include XRXS_MP7_Module
  alias xrxs_mp7_main main
  def main
    create_spriteset
    xrxs_mp7_main
    dispose_spriteset
  end
end

class Scene_Task
  include XRXS_MP7_Module
  alias xrxs_mp7_main main
  def main
    create_spriteset
    xrxs_mp7_main
    dispose_spriteset
  end
end

class Scene_Formation
  include XRXS_MP7_Module
  alias xrxs_mp7_main main
  def main
    create_spriteset
    xrxs_mp7_main
    dispose_spriteset
  end
end

class Scene_MonsterBook
  include XRXS_MP7_Module
  alias xrxs_mp7_main main
  def main
    create_spriteset
    xrxs_mp7_main
    dispose_spriteset
  end
end

class Scene_Recycle
  include XRXS_MP7_Module
  alias xrxs_mp7_main main
  def main
    create_spriteset
    xrxs_mp7_main
    dispose_spriteset
  end
end

#==============================================================================
# 本脚本来自www.66RPG.com，使用和转载请保留此信息
#==============================================================================