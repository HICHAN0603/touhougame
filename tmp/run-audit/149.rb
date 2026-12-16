# 角色死亡后更换其角色图像
# Zunk 2010 02 21

# 针对兼容性做出更新 Zunk 2010 03 12

# 增加石化属性 Zunk 2011 05 06
# 带有这个属性的状态加上后会显示为石化
$石化属性ID=62

# 使魔战斗系统
# Zunk 2011 07 29
# 相关脚本:★RTAB 角色死亡后更换战斗图，|-RTAB 横纵版+隐藏恢复战斗图
#          |-RTAB连击+连击数威力   


# 多重状态显示
# 状态动画帧数大于1认为可以显示
# Zunk 2011 08 29
# 相关脚本:|-RTAB 横纵版+隐藏恢复战斗; Game_Battler 2; |-状态动画图

STATE_ANIMATION_DISPLAY_MAX = 3 #最大附加的同时显示状态动画数目
                                #不包含默认显示的那个

module RPG
  module Cache
    def self.battler_ko(filename,hue)
      self.load_bitmap("Graphics/Battlers/KO/", filename, hue)
    end
  end
end

#==============================================================================
# ■ Sprite_Battler
#------------------------------------------------------------------------------
# 　バトラー表示用のスプライトです。Game_Battler クラスのインスタンスを監視し、
# スプライトの状態を自動的に変化させます。
#==============================================================================
class Sprite_Battler < RPG::Sprite # 被击倒的角色图
  #SUB_SPRITE_BIAS_LIST = [] #下属战斗图显示相对位置
  SUB_SPRITE_BIAS_LIST = [[-24,0],[-16,-24],[-16,24],[16,-28],[16,28],[24,-12],[24,12],[0,-32],[0,32]] #下属战斗图显示相对位置
  #--------------------------------------------------------------------------
  # ● 定义实例变量
  #--------------------------------------------------------------------------
  attr_accessor :battler                  # 战斗者
  attr_accessor :slave_name                  # 下属战斗者标示名
  attr_accessor :sub_sprites              # 下属的战斗者图像
  attr_accessor :battler_set              # 从属状态时使用，战斗者图像，[battle_name,battle_hue]的数组
                                          # 为空时设为[nil,nil]
  attr_accessor :master_sprite            # 从属状态时使用，主战斗图
  attr_accessor :battler_ko               #死亡图像
  attr_accessor :frozen                   #冻结
  attr_accessor :bias                     #显示偏移
  attr_accessor :can_play_animation       #是否负责播放角色动画
  attr_accessor :no_escape_ani            #不显示隐藏动画
  attr_reader   :slave_flag               #是否为从属
  attr_accessor :state_sprites            #状态显示用图
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     viewport : 显示端口
  #     battler  : 战斗者 (Game_Battler)
  #--------------------------------------------------------------------------
  alias ko_initialize_zunk20103012 initialize
  def initialize(viewport, battler = nil, ko_flag = false, slave_flag = false, battler_set = nil)
    @ko_flag = ko_flag
    @slave_flag = slave_flag
    @can_play_animation = !@slave_flag
    ko_initialize_zunk20103012(viewport, battler)    
    @viewport = viewport
    @battler_set = battler_set
    @sub_sprites = []
    @state_sprites = []
    @master_sprite = nil
    @bias = [0,0]
    @frozen = false
    @old_loop_animation_index = 0
    if ko_flag == false
      @battler_ko = Sprite_Battler.new(viewport,battler,true, @slave_flag, battler_set) #同时创建死亡图
      @battler_ko.x = self.x
      @battler_ko.y = self.y
      @battler_ko.z = self.z      
      unless @slave_flag
        for i in 0...STATE_ANIMATION_DISPLAY_MAX
          #状态动画
          sprite = Sprite_State.new(@viewport,@battler)
          
          sprite.x = self.x
          sprite.y = self.y
          sprite.z = self.z
          sprite.visible = self.visible
          sprite.opacity = self.opacity
          @state_sprites.push(sprite)  #状态显示图
        end
      end
    else
      @active_flag = false 
    end
  end
  #--------------------------------------------------------------------------
  # ● 判断是否播放动画
  #--------------------------------------------------------------------------
  def cannot_play_animation?
    return !@can_play_animation
  end
  #--------------------------------------------------------------------------
  # ● 增加下属战斗图
  #--------------------------------------------------------------------------
  def add_sub_sprite(slave_name,battler_set = nil)  
    return -1 if @slave_flag
    sprite = Sprite_Battler.new(@viewport,battler, false, true, battler_set)
    sprite.master_sprite = self
    sprite.slave_name = slave_name
    sprite.battler_set = battler_set
    bias = get_sub_sprite_pos(@sub_sprites.size)
    sprite.x = self.x+bias[0]
    sprite.y = self.y+bias[1]
    sprite.z = self.z+bias[1]
    sprite.bias = bias
    @sub_sprites.push(sprite)
    return @sub_sprites.size
  end
  #--------------------------------------------------------------------------
  # ● 弹出下属战斗图
  #--------------------------------------------------------------------------
  def pop_sub_sprite 
    return -1 if @slave_flag
    sprite = @sub_sprites.pop
    unless sprite.nil?
      sprite.dispose
    end
    return @sub_sprites.size
  end
  #--------------------------------------------------------------------------
  # ● 删除下属战斗图
  #--------------------------------------------------------------------------
  def delete_sub_sprite(name) 
    bias_list = SUB_SPRITE_BIAS_LIST
    return -1 if @slave_flag
    number = nil
    if name.is_a?(Numeric)
      number = name
    else
      for i in 0...@sub_sprites.size
        sprite = @sub_sprites[i]
        if sprite.slave_name == name
          number = i
          break
        end
      end    
    end
    unless number.nil?
      sprite = @sub_sprites[number]
      sprite.dispose
      @sub_sprites.delete_at(number)
    end
    for i in 0...@sub_sprites.size
      sprite = @sub_sprites[i]
      bias = get_sub_sprite_pos(i)
      sprite.x = self.x+bias[0]
      sprite.y = self.y+bias[1]
      sprite.z = self.z+bias[1]
      sprite.bias = bias
    end
    return @sub_sprites.size
  end
  #--------------------------------------------------------------------------
  # ● 切换显示动画的战斗图,-1为主战斗图，其他为下属战斗图数组中顺序图,只能在主战斗图中设置
  #--------------------------------------------------------------------------
  def switch_main_to(number)
    return if @slave_flag
    for sprite in @sub_sprites
      sprite.can_play_animation = false
    end    
    if number.is_a?(Numeric)
      if number > 0 and number < @sub_sprites.size
        self.can_play_animation = false
        @sub_sprites[number].can_play_animation = true
      else
        self.can_play_animation = true
      end
    else
      self.can_play_animation = true
      for sprite in @sub_sprites
        if sprite.slave_name == number
          self.can_play_animation = false
          sprite.can_play_animation = true
          break
        end
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● 取得下属战斗图位置
  #--------------------------------------------------------------------------
  def get_sub_sprite_pos(name)
    bias_list = SUB_SPRITE_BIAS_LIST
    if name.is_a?(Numeric)
      number = name
    else
      number = bias_list.size
      for i in 0...@sub_sprites.size
        sprite = @sub_sprites[i]
        if sprite.slave_name == name
          number = i
          break
        end
      end    
    end
    if number >= bias_list.size
      return [rand(16)*((-1)**rand(1)),rand(24)*((-1)**rand(1))]
    else
      bias = bias_list[number]
      x = bias[0]
      if bias[0] > 0
        x+=self.bitmap.width/2
      else
        x-=self.bitmap.width/2
      end
      return [x,bias[1]]
    end
  end
  #--------------------------------------------------------------------------
  # ● 刷新画面
  #--------------------------------------------------------------------------
  def update_ko    
    unless @slave_flag ## 作为主战斗图
      
      # 战斗者为 nil 的情况下
      if @battler == nil
        self.bitmap = nil
        loop_animation(nil)
        return
      end
      
      # 文件名和色相与当前情况有差异的情况下
      if @battler.battler_name != @battler_name or
         @battler.battler_hue != @battler_hue
        # 获取、设置位图
        @battler_name = @battler.battler_name
        @battler_hue = @battler.battler_hue
        begin
          self.bitmap = RPG::Cache.battler_ko(@battler_name,@battler_hue)
        rescue
          self.bitmap = nil
          loop_animation(nil)
          @active_flag = false
          return
        end
        @width = bitmap.width
        @height = bitmap.height
        self.ox = @width / 2
        self.oy = @height
        @active_flag = true     
      end  
      
    else ## 作为使魔战斗图
    
      # 战斗者为 nil 的情况下
      if @battler == nil or @battler_set == nil
        self.bitmap = nil
        loop_animation(nil)
        return
      end
    
      # 文件名和色相与当前情况有差异的情况下
      if @battler_name != @battler_set[0] or @battler_hue != @battler_set[1]
        # 获取、设置位图
        @battler_name = @battler_set[0]
        @battler_hue = @battler_set[1]
        begin
          self.bitmap = RPG::Cache.battler_ko(@battler_name,@battler_hue)
        rescue
          self.bitmap = nil
          loop_animation(nil)
          @active_flag = false
          return
        end
        @width = bitmap.width
        @height = bitmap.height
        self.ox = @width / 2
        self.oy = @height
        @active_flag = true     
      end  
    end
    
    return unless $scene.action_battlers.empty? or @battler_visible # 等行动结束再处理
    return if @active_flag == false
    
    # 如果是隐藏状态或者角色未死就把透明度设置成 0
    if @battler.hidden or not @battler.dead?
        self.opacity = 0
    end
    
    # 动画 ID 与当前的情况有差异的情况下
    #if @battler.damage == nil and @battler.state_animation_id != @state_animation_id
    #  @state_animation_id = @battler.state_animation_id
    #  loop_animation($data_animations[@state_animation_id])
    #end
    # 应该被显示的角色的情况下
    if @battler.is_a?(Game_Actor) and @battler_visible
      # 不是主状态的时候稍稍降低点透明度
      if $game_temp.battle_main_phase
        self.opacity += 3 if self.opacity < 255
      else
        self.opacity -= 3 if self.opacity > 207
      end
    end
    # 明灭
    if @battler.blink
      blink_on
    else
      blink_off
    end
    # 不可见的情况下
    unless @battler_visible
      # 出现
      if not @battler.hidden and @battler.dead? == true
        if $scene.dead_ok?(@battler)
          appear
          @battler_visible = true
        end
      end
    end
    # 可见的情况下
    if @battler_visible
      # 逃跑
      if @battler.hidden
        unless @battler.no_escape_ani == true
          escape 
        else
          self.opacity = 0
        end
        @battler_visible = false
      end
      # 白色闪烁
      if @battler.white_flash
        whiten
        @battler.white_flash = false
      end
      # アニメーション
      unless @battler.animation.empty? or not @battler.dead?
        for animation in @battler.animation.reverse
          animation($data_animations[animation[0]], animation[1])
          @battler.animation.delete(animation)
        end
      end
      if not @battler.dead?
        self.opacity = 0
        @battler_visible = false
      end
    end
    
    # 设置活动块的坐标
    self.x = @battler.screen_x+bias[0]
    self.y = @battler.screen_y+bias[1]
    self.z = @battler.screen_z+bias[1]
    if @battler.is_a?(Game_Enemy)
      self.zoom_x = @battler.real_zoom * @battler.zoom
      self.zoom_y = @battler.real_zoom * @battler.zoom
    end
  end
  #--------------------------------------------------------------------------
  #--------------------------------------------------------------------------
  def x=(value)
    if !@battler_ko.nil?
      @battler_ko.x = value
    end
    super(value)
  end
  #--------------------------------------------------------------------------
  #--------------------------------------------------------------------------
  def y=(value)
    if !@battler_ko.nil?
      @battler_ko.y = value
    end
    super(value)
  end
  #--------------------------------------------------------------------------
  #--------------------------------------------------------------------------
  def z=(value)
    if !@battler_ko.nil?
      @battler_ko.z = value
    end
    super(value)
  end  #--------------------------------------------------------------------------
  # ● フレーム更新
  #--------------------------------------------------------------------------
  alias ko_update_zunk20103012 update
  def update
    for sprite in @sub_sprites
      sprite.update unless sprite.nil?
    end
    @petrified = false
    @force_tone = nil
    if @battler != nil
      for state_id in $石化效果状态ID
        if @battler.state?(state_id)
          @petrified = true
          break
        end
      end
      ###色调变更
      for state_id in $黑化效果状态.keys
        if @battler.state?(state_id)
          @force_tone = $黑化效果状态[state_id]
          break
        end
      end
    end
    ###色调改变
    unless @force_tone.nil?
      self.tone.red = @force_tone[0]
      self.tone.green = @force_tone[1]
      self.tone.blue = @force_tone[2]
    else
      self.tone.red = 0
      self.tone.green = 0
      self.tone.blue = 0
    end
    if @ko_flag
      ###
      super
      update_ko
    else
      # バトラーが nil の場合
      if @battler != nil and $scene.is_a?(Scene_Battle)
        @battler_ko.battler = @battler #设置KO图像
        @battler_ko.update      
      end
       ###冻结
      if ($game_temp.freeze_flag and self.battler != $scene.time_stop_battler) or @petrified
        if self.tone.gray != 255
          self.tone.gray = 255
        end
      else
        if self.tone.gray != 0
          self.tone.gray = 0
        end
      end
      ###
      ko_update_zunk20103012
    end
  end
  
  alias ko_dispose_zunk20103012 dispose
  def dispose # 把角色图连同KO图一起删除
    if @battler_ko != nil
      if @battler_ko.disposed? == false
        @battler_ko.dispose
      end
    end
    for sprite in @sub_sprites
      sprite.dispose unless sprite.nil?
    end    
    for sprite in @state_sprites
      sprite.dispose unless sprite.nil?
    end
    ko_dispose_zunk20103012
  end
  
end