# 连击增加技能伤害
# 放在RTAB连击+连击数-显示与计算部分后面，其它脚本之前
# Zunk 2010 03 12
class Game_Battler
  DAMAGE_INCREASE_PER_HIT = 1
  DAMAGE_INCREASE_HIT_STEP = 2 #### 每多少下连击增加%DAMAGE_INCREASE_PER_HIT点的威力
  COMBO_HIT_INFO_ICON = 708     #### 处于被连击状态下的角色的状态提示动画编号
  
  COMBO_HIT_INFO_ICON_MIN_HIT = 2 #### 开始显示连击图标的最低连击数
  
  COMBO_HIT_INFO_ICON_BIAS_X = 12 #### 状态提示动画相对于角色的X偏移
  COMBO_HIT_INFO_ICON_BIAS_Y = 0 #### 状态提示动画相对于角色的Y偏移
  
  #--------------------------------------------------------------------------
  # ● スキルの効果適用
  #     user  : スキルの使用者 (バトラー)
  #     skill : スキル
  #-------------------------------------------------------------------------- 
  alias combo_skill_effect_zunk20100312 skill_effect
  def skill_effect(user, skill)
    @combohit = 0 if @combohit == nil ####
    if @combohit > 0    
     combo_skill = skill.clone
     combo_skill.base_power *= (1 + (@combohit / DAMAGE_INCREASE_HIT_STEP) * DAMAGE_INCREASE_PER_HIT * 0.01)
     combo_skill_effect_zunk20100312(user, combo_skill)
    else
     combo_skill_effect_zunk20100312(user, skill)
    end
  end
  
end
 
module RPG
  class Skill
    def base_power=(value)
      @power = value
    end
    def base_power
      return @power
    end
  end
end
  
class Sprite_Battler_Info < RPG::Sprite  #显示角色动画效果用的伪类
  #--------------------------------------------------------------------------
  # ● 定义实例变量
  #--------------------------------------------------------------------------
  attr_accessor :battler                  # 战斗者
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     viewport : 显示端口
  #     battler  : 战斗者 (Game_Battler)
    #--------------------------------------------------------------------------
    def initialize(viewport, battler = nil)
      super(viewport)
      @battler = battler    
      @info_update_flag = true
      @width = 0
      @height = 0
    end
    
  #--------------------------------------------------------------------------
  # ● 更改战斗者
  #--------------------------------------------------------------------------
  def set_battler(battler,width,height)
    @width = width if width != nil
    @height = height if height != nil
    @battler = battler
  end
  
    #--------------------------------------------------------------------------
    # ● 释放
    #--------------------------------------------------------------------------
    def dispose
      if self.bitmap != nil
        self.bitmap.dispose
      end
      super
    end
    
   #--------------------------------------------------------------------------
  # ●設置循環(狀態)動畫
  #-------------------------------------------------------------------------- 
    def loop_animation(animation)
      return if animation == @_loop_animation
      dispose_loop_animation
      @_loop_animation = animation
      return if @_loop_animation == nil
      @_loop_animation_index = 0
      animation_name = @_loop_animation.animation_name
      animation_hue = @_loop_animation.animation_hue
      bitmap = RPG::Cache.animation(animation_name, animation_hue)
      if @@_reference_count.include?(bitmap)
        @@_reference_count[bitmap] += 1
      else
        @@_reference_count[bitmap] = 1
      end
      @_loop_animation_sprites = []
      for i in 0..15
         #修正sprite的視口為空的問題(戰鬥時才指定)
          if   $game_temp.in_battle
             sprite = ::Sprite.new(self.viewport)
          else
             sprite = ::Sprite.new
          end
        sprite.bitmap = bitmap
        sprite.visible = false
        sprite.z = @battler.screen_z
        @_loop_animation_sprites.push(sprite)
      end
      # update_loop_animation
    end
   
    #--------------------------------------------------------------------------
    # ● 刷新画面
    #--------------------------------------------------------------------------
    def update
      
      # 战斗者为 nil 的情况下
      if @battler == nil || !($scene.is_a?(Scene_Battle))  #只考虑玩家角色的KO图
        self.bitmap = nil
        loop_animation(nil)
        return
      end 
      
      if @battler.combohit > Game_Battler::COMBO_HIT_INFO_ICON_MIN_HIT
        if $scene.action_battlers.empty?     
          loop_animation($data_animations[Game_Battler::COMBO_HIT_INFO_ICON])
          base_opacity = (@battler.combohit_duration.to_f / XRXS_BP19::COMBOHIT_DURATION.to_f)
          super
          self.opacity = 255 * base_opacity
        else                
          super
          self.opacity = 0 
          loop_animation(nil)
        end 
      else                
        super
        self.opacity = 0 
        loop_animation(nil)
      end
      
            
      if @battler.hidden or @battler.dead?
        self.opacity = 0
      end
      
      # 设置活动块的坐标
      if @battler.is_a?(Game_Actor)
        self.x = @battler.screen_x - @width/2 - Game_Battler::COMBO_HIT_INFO_ICON_BIAS_X
        self.y = @battler.screen_y - @height/3 + Game_Battler::COMBO_HIT_INFO_ICON_BIAS_Y
      else
        self.x = @battler.screen_x + @width/2 + Game_Battler::COMBO_HIT_INFO_ICON_BIAS_X
        self.y = @battler.screen_y - @height/3 + Game_Battler::COMBO_HIT_INFO_ICON_BIAS_Y
      end
      self.z = @battler.screen_z
      if @battler.is_a?(Game_Enemy)
        self.zoom_x = @battler.real_zoom * @battler.zoom
        self.zoom_y = @battler.real_zoom * @battler.zoom
      end
    end
    
  end

#==============================================================================
# ■ Sprite_Battler
#------------------------------------------------------------------------------
# 　バトラー表示用のスプライトです。Game_Battler クラスのインスタンスを監視し、
# スプライトの状態を自動的に変化させます。
#==============================================================================

class Sprite_Battler < RPG::Sprite
  
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     viewport : 显示端口
  #     battler  : 战斗者 (Game_Battler)
  #--------------------------------------------------------------------------
  alias combo_initialize_zunk20103012 initialize
  def initialize(viewport, battler = nil)
    combo_initialize_zunk20103012(viewport, battler)
    if not @slave_flag and not @ko_flag ## 只对主战斗图
      @battler_info = Sprite_Battler_Info.new(viewport) #同时创建连击图
    end
  end

  #--------------------------------------------------------------------------
  # ● フレーム更新
  #--------------------------------------------------------------------------
  alias combo_update_zunk20103012 update
  def update
    # バトラーが nil の場合
    if @battler != nil and !@battler_info.nil?
      @battler_info.set_battler(@battler,@width,@height)
      @battler_info.update      
    end
    combo_update_zunk20103012
  end
  
  alias combo_dispose_zunk20103012 dispose
  def dispose # 把角色图连同KO图一起删除
    
    if @battler_info != nil
      if @battler_info.disposed? == false
        @battler_info.dispose
      end
    end
    combo_dispose_zunk20103012
  end
  
end

  
class Scene_Battle
  attr_reader :action_battlers
end
