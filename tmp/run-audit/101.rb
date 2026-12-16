#==============================================================================
# ■ Arrow_Base
#------------------------------------------------------------------------------
# 　在战斗画面使用的箭头光标的活动块。本类作为
# Arrow_Enemy 类与 Arrow_Actor 类的超级类使用。
#==============================================================================
class Arrow_Base < Sprite
  attr_accessor :lock
  attr_reader   :element_window
  attr_reader   :stats_window
  attr_reader   :combohit_window
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     viewport : 显示端口
  #--------------------------------------------------------------------------
  def initialize(viewport)
    super(viewport)
    self.bitmap = RPG::Cache.numeric("target2")#RPG::Cache.windowskin($game_system.windowskin_name)
    self.ox = 32
    self.oy = 16+96
    self.z = 12500
    @blink_count = 0
    @index = 0
    @help_window = nil
    @active = true
    @lock = false
    #######################
    if $scene.is_a?(Scene_Battle)
    @element_window = $scene.window_element
    
    end
###################
    @combohit_window = $scene.combohit_window
    update
  end
  
  def active=(value)
    if @lock == false
      if value == true
        @active = true
        self.opacity = 255
      else
        @active = false
        self.opacity = 0
      end
    end
  end
  
  def dispose
    super
    unless @element_window.nil?
      @element_window.actor = nil
    end
    unless @combohit_window.nil?
      @combohit_window.locked = false
    end   
  end
  
  #--------------------------------------------------------------------------
  # ● 刷新画面
  #--------------------------------------------------------------------------
  def update
    return if @active = false
    
   
   # @element_window.update
   # @stats_window.update
    # 刷新点灭记数
    @blink_count = (@blink_count + 1) % 8
    # 设置传送源矩形
    if @blink_count < 4
      self.src_rect.set(256, 192, 64, 64)
    else
      self.src_rect.set(320, 192, 64, 64)
    end
    # 刷新帮助文本 (update_help 定义了继承目标)
    if @help_window != nil
      update_help
    end
  end
end

#==============================================================================
# ■ Arrow_Enemy
#------------------------------------------------------------------------------
# 　选择敌人的箭头光标。本类继承 Arrow_Base
# 类。
#==============================================================================
class Arrow_Enemy < Arrow_Base
  @@last_arrow_index = 0
  
  def initialize(viewport)
    super(viewport)       
    self.bitmap = RPG::Cache.numeric("target2")#RPG::Cache.windowskin($game_system.windowskin_name)
    self.ox = 32
    self.oy = 20+96
    self.z = 12500
    @blink_count = 0
    @index = @@last_arrow_index
    if self.enemy == nil
      @index = 0
      @@last_arrow_index = 0 
    end
    @help_window = nil
    update
  end
 
  def update
    super
    
    # 如果指向不存在的敌人就离开
    @index = 0 if self.enemy == nil
    ($game_troop.enemies.size).times do
      break if self.enemy.exist?
      @index += 1
      @index %= ($game_troop.enemies.size)
    end
    # 光标右
    if Input.repeat?(Input::RIGHT)
      $game_system.se_play($data_system.cursor_se)
      ($game_troop.enemies.size).times do
        @index += 1
        @index %= ($game_troop.enemies.size)
        if self.enemy.exist?
          @@last_arrow_index = @index
          break 
        end
      end
    end
    # 光标左
    if Input.repeat?(Input::LEFT)
      $game_system.se_play($data_system.cursor_se)
      ($game_troop.enemies.size).times do
        @index += ($game_troop.enemies.size) - 1
        @index %= ($game_troop.enemies.size)
        if self.enemy.exist?
          @@last_arrow_index = @index
          break 
        end
      end
    end
    # 设置活动块坐标
    if self.enemy != nil
      unless self.enemy.is_a?(Game_Actor)
      zhandoutu = RPG::Cache.battler(self.enemy.battler_name,0)
      self.x = self.enemy.screen_x#-(zhandoutu.width/6)+32
      self.y = self.enemy.screen_y-(zhandoutu.height/3)+96
      else
      self.x = self.enemy.screen_x
      self.y = 480
      end  
    end
  
    unless @element_window.nil?
      detected = false
      
    unless self.enemy.is_a?(Game_Actor)  
      if $scene.is_a?(Scene_Battle)
        unless $scene.active_actor.nil?
          for id in DETECTOR_STATES
            if $scene.active_actor.state?(id)
              detected = true
              break
            end
          end
        end
      end
      detected = enemy.detected?
    end
      if detected
        @element_window.detected = true
      else
        @element_window.detected = false
      end
      @element_window.actor = self.enemy
    end
   
    
     # 刷新帮助文本 (update_help 定义了继承目标)
    if @help_window != nil
      update_help
    end   
    unless @combohit_window.nil?
      @combohit_window.refresh(self.enemy,1,true)
    end
  end
end

#==============================================================================
# ■ Arrows_Set
#------------------------------------------------------------------------------
# 　指示多个单位的指针
#==============================================================================

class Arrows_Set   
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     viewport : 显示端口
  #--------------------------------------------------------------------------
  def initialize
     @arrows = []
     @random_flag = false #成员指针是否随机显示
     @active_arrow = nil
   end
   
  #--------------------------------------------------------------------------
  # ● 随机指针设定
  #--------------------------------------------------------------------------
  def random_flag=(value)
    if value == true
      for i in @arrows
        i[0].active = true
      end
      @random_flag = true
    elsif value == false
      for i in @arrows
        i[0].active = false
      end
      @random_flag = false   
    end
  end
  #--------------------------------------------------------------------------
  # ● 增加目标
  #--------------------------------------------------------------------------
  def add(target,viewport)
    if target.is_a?(Game_Battler)
      arrow = Array.new(2)
      arrow[0] = Arrow_Base.new(viewport)
      arrow[0].x = target.screen_x
      arrow[0].y = target.screen_y 
      if target.is_a?(Game_Actor)
        arrow[0].y = 480
      end
      arrow[0].active = false if @random_flag == true
      arrow[1] = target
      @arrows.push(arrow)
    end
  end
  #--------------------------------------------------------------------------
  # ● 删除目标
  #--------------------------------------------------------------------------
  def delete(target)
    if target.is_a?(Game_Battler)
      for i in @arrows
        if i[1] == target
          i[0].dispose
          @arrows.delete(i)
        end
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● 固定目标
  #--------------------------------------------------------------------------
  def lock(target)
    if target.is_a?(Game_Battler)
      for i in @arrows
        if i[1] == target
          i[0].lock = true
        end
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● 解除固定目标
  #--------------------------------------------------------------------------
  def unlock(target)
    if target.is_a?(Game_Battler)
      for i in @arrows
        if i[1] == target
          i[0].lock = false
        end
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● 刷新画面
  #--------------------------------------------------------------------------
  def update
    unless @random_flag == true
      for i in @arrows
        i[0].update
      end
      if @arrows.size == 1 #单体指针
        unless i[0].element_window.nil?
          if i[1].is_a?(Game_Enemy)
            detected = false
            if $scene.is_a?(Scene_Battle)
              unless $scene.active_actor.nil?
                for id in DETECTOR_STATES
                  if $scene.active_actor.state?(id)
                    detected = true
                    break
                  end
                end
              end
            end
            detected = i[1].detected?
            if detected #已遭遇
              i[0].element_window.detected = true
            else
              i[0].element_window.detected = false
            end
            i[0].element_window.actor = i[1]
          elsif i[1].is_a?(Game_Actor)
            unless i[0].element_window.nil?
              i[0].element_window.actor = i[1]
            end
          end
        end
        unless i[0].combohit_window.nil?
          i[0].combohit_window.refresh(i[1],1,true)
        end
      end
    else
      @active_arrow.active = false if @active_arrow != nil
      @active_arrow = @arrows[rand(@arrows.size)][0]
      if @active_arrow != nil
          @active_arrow.active = true
          @active_arrow.update
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● 删除指针
  #--------------------------------------------------------------------------
  def dispose
    for i in @arrows
      i[0].dispose
    end
    for i in @arrows
      @arrows.delete(i)
    end   
  end
  #--------------------------------------------------------------------------
  # ● 删除内容
  #--------------------------------------------------------------------------
  def clear
    for i in @arrows
      i[0].dispose
    end
    for i in @arrows
      @arrows.delete(i)
    end   
  end  
end