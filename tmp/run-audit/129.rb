# ダメージ表示改造(RTAB用) ver 1.02
# 配布元?サポートURL
# http://members.jcom.home.ne.jp/cogwheel/

# 增加总伤害统计
# Zunk 2010 02 20

# 修正问题并整合受攻击时跳动
# zunk 2010 03 12

# 针对兼容性做出更新 Zunk 2010 03 12

class Scene_Battle
  alias :atb_setup_original :atb_setup
  def atb_setup
    for path in ["num", "critical", "miss", "levelup", "newskill", "learning"]
      RPG::Cache.numeric(path)
    end
    atb_setup_original
  end
end

module RPG
  
   # 角色受攻击时是否跳一下
   BATTLER_JUMP = false
   
  class Sprite < ::Sprite
    
#--------------------------------------------------------------------------
# ● 常量设定
#--------------------------------------------------------------------------

    WIDTH = 18                  # 文字幅
    HEIGHT = 20                 # クリティカルの文字?高さ
    $combo_duration = 10       #暂时没用了# 被算作同一次Combo之间的连击间隔帧数,对于特殊技能可以在外部更改这个值
    $combo_display_duration = 320  # 攻击过后继续显示Combo总伤害的帧数
    SHOW_TOTAL_DAMAGE = true
    MIN_COMBO = 1              # 显示的最低combo数目
    MIN_SP_COMBO = 1           # 显示的SP最低combo数目
    TOTAL_DAMAGE_BIAS = 0      # 弹出总伤害数字往上偏移的坐标
    
    CRITICAL_FLASH_DURATION = 100 #暴击闪烁间隔
    
   def damage(value, critical, type = 0)
     
     #各计数器初始化
     ################################################### 
      if  @_critical_count == nil
        @_critical_count = 0 #暴击计时器初始化
      end
      if  @_combo_timing == nil
        @_combo_timing = 0 #连击计时器初始化
      end
      if  @_combo_last_turn == nil
        if $game_temp.action_turn == nil
          $game_temp.action_turn = 0
        end
        @_combo_last_turn = -1 #连击回合计数器初始化
      end
      if @_combo_damage == nil #假设总伤害尚未初始化
            @_combo_damage = 0 #初始化总伤害
      end
      if @_combo_sp_damage == nil #假设总SP伤害尚未初始化
            @_combo_sp_damage = 0 #初始化总SP伤害
      end    
      if @_combo_flag == nil  #假设连击标记未定义
          @_combo_flag = false #定义连击标记
      end
      if @_combo_count == nil #假设连击记录器未定义
          @_combo_count = 0 #定义连击数记录器
      end
      if @_combo_sp_count == nil #假设SP连击记录器未定义
          @_combo_sp_count = 0 #定义连击数记录器
      end        
      ###################################################
      #初始化完毕
      
      if value.is_a?(Numeric)# 如果这是一次攻击
        damage_string = value.round.abs.to_s                    
      else
        damage_string = value.to_s
      end
      
      #if @_combo_timing < $combo_duration && @_combo_count >= MIN_COMBO #如果不是单次攻击
      if @_combo_last_turn == $game_temp.action_turn #如果上一次攻击和这一次攻击是在同一个回合里实现的
           @_combo_flag = true #进入连击状态
      end
        
      #if @_combo_timing >= $combo_duration #判断是否处于连击状态,若时间超过，则退出连击
      if @_combo_last_turn != $game_temp.action_turn #如果上一次攻击不是来自当前回合
            @_combo_flag = false #退出连击状态
            @_critical_count = 0
            @_combo_damage = 0
            @_combo_sp_damage = 0
            @_combo_count = 0
            @_combo_sp_count = 0
            @_total_damage_sprite.bitmap.clear if @_total_damage_sprite != nil
      end
      @_combo_last_turn = $game_temp.action_turn        
      @_combo_timing = 0 #从本次行动开始继续计算连击
      
      if value.is_a?(Numeric) and value >= 0 # 如果这是一次伤害攻击
          if value.to_i != 0    
            if type == 0 #如果是HP伤害
              @_combo_damage += value.to_i #累计伤害 
              @_combo_count += 1 #连击数+1
              @flash_shake_switch = true
              @flash_shake = 10
            else #如果是SP伤害
              @_combo_sp_damage += value.to_i #累计SP伤害
              @_combo_sp_count += 1 #SP连击数+1
            end
          end
        if type == 0
          if critical
            d_bitmap = draw_damage(value, 1) #会心一击
          else
            d_bitmap = draw_damage(value, 0) #普通攻击
          end
        else
          d_bitmap = draw_damage(value, 2) #燃烧SP
        end
      else #如果不是一次伤害攻击
        if type == 0 #如果是回复
           if value.to_i != 0
             @_combo_damage += value.to_i #累计补血
             @_combo_count += 1 #连击数+1
           end
           d_bitmap = draw_damage(value, 3) #补血
         else
           if value.to_i != 0
             @_combo_sp_damage += value.to_i #累计补魔
             @_combo_sp_count += 1 #SP连击数+1
           end
           d_bitmap = draw_damage(value, 4) #补魔
        end
      end
      if type == 2 #如果连回复都不是
        d_bitmap = draw_damage(value, 5) #Miss、Level up之类的事件
      end
      num = @_damage.size
      if type != 2
        @_damage.push([::Sprite.new, 40, 0, rand(40) - 20, rand(30) + 50])
      else
        @_damage.push([::Sprite.new, 40, 0, rand(20) - 10, rand(20) + 60])
      end
      @_damage[num][0].bitmap = d_bitmap
      @_damage[num][0].ox = d_bitmap.width / 2
      @_damage[num][0].oy = d_bitmap.height / 2
      if self.battler.is_a?(Game_Actor)
        @_damage[num][0].x = self.x + self.viewport.ox
        @_damage[num][0].y = self.y - self.oy / 2
      else
        @_damage[num][0].x = self.x + self.viewport.rect.x -
                            self.ox + self.src_rect.width / 2
        @_damage[num][0].y = self.y - self.oy * self.zoom_y / 2 +
                            self.viewport.rect.y
        @_damage[num][0].zoom_x = self.zoom_x
        @_damage[num][0].zoom_y = self.zoom_y
        @_damage[num][0].z = 3002
      end
    end

    
def draw_damage(value, element)
      width = 0
      if value.is_a?(Numeric)
        value = value.round.abs
        fig = value.to_s.size - 1
        file = RPG::Cache.numeric("num")
        d_width = WIDTH * fig + file.rect.width / 10
        if element == 1 # 如果是一次会心一击
          critical = RPG::Cache.numeric("critical")
          d_width = [d_width, critical.rect.width].max
          d_bitmap = Bitmap.new(d_width+36, HEIGHT + file.rect.height / 5)
          d_x = 0#(width - critical.rect.width / 10) / 2
          d_bitmap.blt(d_x+fig*(fig/1.6), 0, critical, critical.rect)
         # 会心一击表现效果强化
          Audio.se_play("Audio/SE/"+"Clip10",80,100)
       if @_critical_count <= 0
      #   $game_screen.start_flash(Color.new(255,255,255),20)
         @_critical_count = CRITICAL_FLASH_DURATION
       else
         @_critical_count -= 1
       end
       $game_screen.start_shake(3,1,0)
        else
          d_bitmap = Bitmap.new(d_width, HEIGHT + file.rect.height / 5)
        end
        d_x = ((d_width) - (WIDTH * fig + file.rect.width / 10)) / 2
        while fig >= 0
          d_bitmap.blt(d_x, HEIGHT, file, Rect.new((value / (10 ** fig)) *
            file.rect.width / 10, element * file.rect.height / 5,
            file.rect.width / 10, file.rect.height / 5))
          d_x += WIDTH
          value %= 10 ** fig
          fig -= 1
        end
        
        # 绘制总伤害
        if @_combo_flag == true && SHOW_TOTAL_DAMAGE and 
             not (@_combo_count == 0 and @_combo_sp_count == 1) #专门针对补蓝药品的修正
           
        #直接draw_text显示
        #  combo_bitmap = Bitmap.new(320, 160) 
          #combo_bitmap = d_bitmap
        #  combo_bitmap.font.name = "Arial Black" 
        #  combo_bitmap.font.size = 50 
        #  combo_bitmap.font.color.set(0, 0, 0) 
          #combo_bitmap.draw_text(+2, 12+2, 320, 80,@_combo_count.abs.to_s+"Hits", 1) 
        #  combo_bitmap.draw_text(+2, 12+2, 320, 80,@_combo_damage.abs.to_s, 1) 
        #  if @_combo_damage < 0 
        #  combo_bitmap.font.color.set(80, 255, 00) 
        #  else 
        #  combo_bitmap.font.color.set(255, 140, 0) 
        #  end 
          #combo_bitmap.draw_text(0, 12, 320, 80,@_combo_count.abs.to_s+"Hits", 1) 
        #  combo_bitmap.draw_text(0, 12, 320, 80,@_combo_damage.abs.to_s, 1) 
        #  combo_bitmap.font.color.set(55, 55,255) 
        
        #图片显示伤害
        file = RPG::Cache.numeric("numT") 
        fig_hp = @_combo_damage.to_s.size - 1 #总hp伤害的位数
        fig_sp = @_combo_sp_damage.to_s.size - 1 #总sp伤害的位数
        fig = [fig_hp, fig_sp].max #取较大的位数建立位图
        d_width = WIDTH * fig + (WIDTH-file.rect.width / 10)
        if @_combo_bitmap != nil
          @_combo_bitmap.dispose
        end
        @_combo_bitmap = Bitmap.new(d_width+36, 2*(HEIGHT + file.rect.height / 5))
        d_x = 0#((d_width) - (WIDTH * fig + file.rect.width / 10)) / 2
        bias_y = 0 #绘制数字时的y偏移
        bias_y = -HEIGHT + 4  if @_combo_sp_count >= MIN_SP_COMBO and @_combo_count >= MIN_COMBO
        
        if @_combo_count >= MIN_COMBO #如果HP进入连击状态
          if @_combo_damage > 0 #如果总伤害大于0
            element = 0 #使用普通攻击的数字
          else
            element = 3 #否则使用补血的数字
            fig_hp -= 1 #去掉负号所占用的一个size
          end
          value = @_combo_damage.round.abs
          while fig_hp >= 0 #绘制HP伤害
            @_combo_bitmap.blt(d_x, HEIGHT+bias_y, file, Rect.new((value / (10 ** fig_hp)) *
              file.rect.width / 10, element * file.rect.height / 5,
              file.rect.width / 10, file.rect.height / 5))
            d_x += WIDTH
            value %= 10 ** fig_hp
            fig_hp -= 1
          end
          bias_y += file.rect.height / 5 - 8 #把可能要绘制的SP伤害位置往下移动
        end
        
        if @_combo_sp_count >= MIN_SP_COMBO #如果SP进入连击状态    
          d_x = 0#((d_width) - (WIDTH * fig + file.rect.width / 10)) / 2 
          if @_combo_sp_damage > 0 #如果总SP伤害大于0
            element = 2 #使用烧SP的数字
          else
            element = 4 #否则使用补SP的数字
            fig_sp -= 1 #去掉负号所占用的一个size
          end
          value = @_combo_sp_damage.round.abs
          while fig_sp >= 0 #绘制SP伤害
            @_combo_bitmap.blt(d_x, HEIGHT+bias_y, file, Rect.new((value / (10 ** fig_sp)) *
              file.rect.width / 10, element * file.rect.height / 5,
              file.rect.width / 10, file.rect.height / 5))
            d_x += WIDTH
            value %= 10 ** fig_sp
            fig_sp -= 1
          end
        end
          if @_total_damage_sprite.nil? or @_total_damage_sprite.disposed?
            @_total_damage_sprite = ::Sprite.new(self.viewport) 
            #@_total_damage_sprite.z = 1000 
          end 
            @_total_damage_sprite.ox = d_width / 2 + 16
            @_total_damage_sprite.oy = HEIGHT + file.rect.height / 5 
            @_total_damage_sprite.bitmap = @_combo_bitmap
            @_total_damage_sprite.zoom_x = 0.8 
            @_total_damage_sprite.zoom_y = 0.8 
            @_total_damage_sprite.x = [[self.x,(@_total_damage_sprite.bitmap.width/2-14)].max,640-(@_total_damage_sprite.bitmap.width/2)].min
            @_total_damage_sprite.y = self.y - (self.oy - TOTAL_DAMAGE_BIAS) * self.zoom_y #把攻击值显示在单位靠上的位置
            #龙神总伤害坐标修正
#           if !self.bitmap.nil?
#            @_total_damage_sprite.oy -= self.bitmap.height/2 if self.bitmap.width == 600 && self.bitmap.height == 600
#              end
            @_total_damage_sprite.z = 3001 
        end
        
      else
        case value
        when "Miss"
          file = RPG::Cache.numeric("miss")
        when "Level Up!"
          file = RPG::Cache.numeric("levelup")
        when "New Skill!"
          file = RPG::Cache.numeric("newskill")
        when "Learning!"
          file = RPG::Cache.numeric("learning")
        else
          return Bitmap.new(1, 1)
        end
        d_bitmap = file
      end
      return d_bitmap
    end
    
#-------------------------------------------------------------------------- 
# ● 增加了计时器的update方法
#-------------------------------------------------------------------------- 
  alias rtab_update_zunk20100312 update
  def update
      
      if  @_combo_timing == nil
        @_combo_timing = 0 #连击计时器初始化
      end
      if @_combo_timing < $combo_duration + $combo_display_duration 
        ###命令回合不播放
        if $scene.is_a?(Scene_Battle)
          if $game_temp.battle_main_phase #or $scene.actor_command_window.active
            @_combo_timing += 1 #为了统计连击而增加的一句
          end
        else
          @_combo_timing += 1
        end
        ####
      end
  
      if @_total_damage_sprite != nil
        
        if  @_total_damage_sprite.opacity > 0
          @_total_damage_sprite.opacity -= 1
        end
        
        if @_combo_flag == true
              @_total_damage_sprite.opacity = [510 - 510.0 / $combo_display_duration * @_combo_timing,0].max
        else
              @_total_damage_sprite.opacity = 0
        end
  
        @_total_damage_sprite.x = [[self.x,(@_total_damage_sprite.bitmap.width/2-14)].max,640-(@_total_damage_sprite.bitmap.width/2)].min
        @_total_damage_sprite.y = self.y - (self.oy - TOTAL_DAMAGE_BIAS) * self.zoom_y #把攻击值显示在单位靠上的位置     

        #@_total_damage_sprite.opacity -= 510 - self.opacity * 2 # 让统计图像透明度随着角色本身变化
       
      end
    
    rtab_update_zunk20100312
    
  end
  
#  alias rtab_dispose_zunk20100312 dispose
  def dispose #关闭时释放位图
      dispose_damage
      dispose_animation
      dispose_loop_animation
#      rtab_dispose_zunk20100312
      super
      if @_combo_bitmap != nil
          @_combo_bitmap.dispose
      end
      if @_total_damage_sprite != nil
          @_total_damage_sprite.dispose
      end 
  end
end

  module Cache
    def self.numeric(filename)
      self.load_bitmap("Graphics/String/", filename)
    end
  end
end

#==============================================================================
# ■ Scene_Battle (分割定義 4)
#------------------------------------------------------------------------------
# 　バトル画面の処理を行うクラスです。
#==============================================================================
# アニメに強さ０のフラッシュが存在した場合、
# 赤：倍率 緑：＋スキル?アイテムID でダメージ計算を行う。

class Scene_Battle
  #--------------------------------------------------------------------------
  # ● 战斗结束
  #     result : 結果 (0:胜利 1:失败 2:逃跑)
  #--------------------------------------------------------------------------
  alias rtab_battle_end_zunk20100227 battle_end
  def battle_end(result)
    $game_temp.action_turn = nil
    @result_window.dispose unless @result_window.nil?
    @result_window = nil
    rtab_battle_end_zunk20100227(result)
  end

  #--------------------------------------------------------------------------
  # ● アクション更新 (メインフェーズ)
  #--------------------------------------------------------------------------
  alias rtab_update_phase4_step1_zunk20100227 update_phase4_step1
  def update_phase4_step1(battler)
    if $game_temp.action_turn == nil
      $game_temp.action_turn = 0
    else
      $game_temp.action_turn += 1
    end
    rtab_update_phase4_step1_zunk20100227(battler)
  end
  
  #--------------------------------------------------------------------------
  # ● 死亡許可判定
  #--------------------------------------------------------------------------
  def dead_ok?(battler)
    speller = synthe?(battler)
    if speller == nil
      if @action_battlers.include?(battler)
        if battler.phase > 2
          return false
        end
      end
    else
      for battler in speller
        if @action_battlers.include?(battler)
          if battler.phase > 2
            return false
          end
        end
      end
    end
    return true
  end
end

class Game_Temp
  attr_accessor :action_turn
end

# 针对RTAB进行修改的角色受攻击时跳一下脚本，基于彩虹神剑
# 请放在RTAB角色死亡后更换战斗图脚本的后面
# 20100311 Zunk

=begin
==============================================================================

彩虹神剑（伤害分段显示）显示总伤害版 v1.0b

==============================================================================

彩虹神剑 by 柳柳
显示总伤害修改 by 叶子

==============================================================================

6-20-2006 v1.0
在彩虹神剑的基础上增加了显示总伤害的功能，而且总伤害的数字是弹出伤害时逐渐增加的

v1.0a
修正了显示伤害和实际伤害有差别的问题
修正了miss的情况下显示miss混乱的问题
修正了对己方技能重复显示伤害的问题
未修正播放目标动画第一帧时目标有时无端跳动的BUG

v1.0b
修改了总伤害数字的位置和z坐标
未修正播放目标动画第一帧时目标有时无端跳动的BUG

==============================================================================
=end
# 核心的说明：
# damage_pop 不再附带damage()的功能，这个放到animation里面去了


module RPG

class Sprite < ::Sprite
   #==========================================
   # 修改说明：
   # @flash_shake用来制作挨打时候跳跃
   # @_damage    用来记录每次打击之后弹出数字
   # @_total_damage 记录总伤害
   # @_total_damage_duration 总伤害持续帧
   #==========================================
   alias RPG_rainbow_initialize initialize
   def initialize(viewport = nil)
     RPG_rainbow_initialize(viewport)
      # 挨打时候跳跃
      @flash_shake = 0
   end
  end
end

#==============================================================================
# ■ Sprite_Battler
#==============================================================================
class Sprite_Battler < RPG::Sprite 
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #    添加跳跃记录
  #--------------------------------------------------------------------------
  alias shake_initialize_zunk20100311 initialize
  def initialize(viewport, battler = nil)
    shake_initialize_zunk20100311(viewport, battler)
    @flash_shake_switch = true
    @fly_speed = (rand(40)+20) * (-1)^rand(2)
  end
  #--------------------------------------------------------------------------
  #--------------------------------------------------------------------------
  def can_ko?
    if @ko_flag == true
      return false if self.bitmap.nil?
    else
      return false if @battler_ko.nil?
      return @battler_ko.can_ko?
    end
    return true
  end
  #--------------------------------------------------------------------------
  # ● 刷新画面
  #    增添跳跃功能
  #--------------------------------------------------------------------------
  alias shake_update_zunk20100311 update
  def update
    unless @battler == nil
      # 设置活动块的坐标
      if @flash_shake_switch == true
        self.x = @battler.screen_x
        self.y = @battler.screen_y
        self.z = @battler.screen_z
        @flash_shake_switch = false
      end      
      if @flash_shake > 0 and @battler.damage != nil and RPG::BATTLER_JUMP
        case @flash_shake
        when 9..10
          self.x = @battler.screen_x
          self.y -= 8
          self.z = @battler.screen_z
        when 6..8
          self.x = @battler.screen_x
          self.y -= 4
          self.z = @battler.screen_z
        when 3..5
          self.x = @battler.screen_x
          self.y += 4
          self.z = @battler.screen_z
        when 2
          self.x = @battler.screen_x
          self.y += 8
          self.z = @battler.screen_z
        when 1
          self.x = @battler.screen_x
          self.y = @battler.screen_y
          self.z = @battler.screen_z
        end
        @flash_shake -= 1
      end
    
      ###击飞效果
      unless @battler.dead?
        #unless @flyed == false
          self.angle = 0
          @flyed = false
        #end
      end 
      if @battler.dead? and $scene.action_battlers.empty?
        unless @flyed == true or self.bitmap.nil? or self.can_ko? or $game_temp.battle_can_escape == false #or $scene.judge
          unless self.opacity < 10
            self.angle += @fly_speed
          else
            @flyed = true
          end
        else
          @flyed = true
        end
      end
      
    end
    shake_update_zunk20100311 
  end
end