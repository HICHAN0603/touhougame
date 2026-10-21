#RATB横纵版战斗切换
#请放在RTAB连击+连击数-计算部分脚本之后其它脚本之前
#要和修改的动画处理脚本配合使用

# 使用方式：
# 运行脚本 $纵版战斗 = true 启动纵版战斗
# 运行脚本 $纵版战斗 = false 启动横版战斗
# 默认为横版战斗

# 敌人的图像、位置配备均不变
# 使用纵版时使用战斗图变为"角色名_纵版.png"
# 如果没有特别指定纵版战斗图，则使用行走图代替

# 角色或敌人的横版战斗图若未指定也会自动使用行走图代替

# 增加了行动结束后自动恢复角色战斗图功能 Zunk 2010 09 13

$不死鸟真态状态编号 = 1000000000

class Sprite_Battler < RPG::Sprite
  ANIMATION_MAX_WAIT = 15 # 行动结束后最大消除对象帧数，超过这个帧目自动恢复角色战斗图
  $特殊状态下不恢复战斗图 = [160] # 角色拥有指定的状态(以ID表示)时行动后将不恢复战斗图
  $特殊角色不恢复战斗图 = [] # 指定的角色(以ID表示)行动后不恢复战斗图，敌人以负数ID表示
  $不死鸟真态类似状态 = [$不死鸟真态状态编号] #和不死鸟真态一样要隐藏战斗图的状态
  $行动中不隐藏状态动画 = [] ##角色行动中不会隐藏的状态动画ID
  
end

#==============================================================================
# ■ Game_Actor
#------------------------------------------------------------------------------
# 　アクターを扱うクラスです。このクラスは Game_Actors クラス ($game_actors)
# の内部で使用され、Game_Party クラス ($game_party) からも参照されます。
#==============================================================================
 
class Game_Actor < Game_Battler
  attr_accessor :no_escape_ani # 不显示逃跑动画
   
  #--------------------------------------------------------------------------
  # ● 取得战斗画面的 Y 坐标
  #--------------------------------------------------------------------------
  def screen_y
    if $纵版战斗
      case self.index
      when 0
        return 300
      when 1
        return 300
      when 2
        return 300
      when 3
        return 300
      else
        return 1000
      end
    end
    case self.index
    when 0
      return 260
    when 1
      return 215
    when 2
      return 305
    when 3
      return 260
    else
      return 1000
    end
  end  

  #--------------------------------------------------------------------------
  # ● バトル画面 X 座標の取得
  #--------------------------------------------------------------------------
 
  def screen_x
    if $纵版战斗
      # パーティ内の並び順から X 座標を計算して返す
      if self.index != nil
        return self.index * 160 + (4 - $game_party.actors.size) * 80 + 80
      else
        return 0
      end
    end
    
    # パーティ内の並び順から X 座標を計算して返す
    case self.index
    when 0
      return 410 if self.id == 9 #汽车特殊处理
      return 460
    when 1
      return 525
    when 2
      return 525
    when 3
      return 590
    else
      return 640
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
  # ● フレーム更新
  #--------------------------------------------------------------------------
  def update
    super
    
    unless @slave_flag ## 作为主战斗图

      # バトラーが nil の場合
      if @battler == nil
        self.bitmap = nil
        loop_animation(nil)
        return
      end
      # ファイル名か色相が現在のものと異なる場合
      if @battler.battler_name != @battler_name or
         @battler.battler_hue != @battler_hue
        # ビットマップを取得、設定
        @battler_name = @battler.battler_name
        @battler_hue = @battler.battler_hue
        
        ########################################################
        # 对于没有指定战斗图的角色，用其行走图代替
        unless @battler_name == ""
          battler_file_name = @battler_name
        else
          battler_file_name = @battler.name
        end
        begin #有战斗图的情况
          unless $纵版战斗 #and @battler.is_a?(Game_Actor)
            self.bitmap = RPG::Cache.battler(battler_file_name, @battler_hue)
          else
            self.bitmap = RPG::Cache.battler(battler_file_name+"_纵版", @battler_hue)
          end
          @width = bitmap.width
          @height = bitmap.height
          self.ox = @width / 2
          self.oy = @height     
          
        rescue #未指定战斗图的情况使用行走图代替
          begin
            if @battler.is_a?(Game_Actor)
              self.bitmap = RPG::Cache.character(@battler.character_name,@battler.character_hue)
            else
              self.bitmap = RPG::Cache.character(battler_file_name,@battler_hue)
            end
          rescue
            self.bitmap = RPG::Cache.battler("", @battler_hue)
          end
          @width = bitmap.width / 4
          @height = bitmap.height / 4
          self.ox = @width / 2
          self.oy = @height  
                
          # 设置传送目标的矩形
          sx = 0
          y = 0
          if $纵版战斗
            y = 3 if @battler.is_a?(Game_Actor)
            y = 0 if @battler.is_a?(Game_Enemy)
          else
            y = 1 if @battler.is_a?(Game_Actor)
            y = 2 if @battler.is_a?(Game_Enemy)
          end
          sy = y * @height
          self.src_rect.set(sx, sy, @width, @height)
        ensure
      end
      
      ###处理状态图
      state_dummy = Bitmap.new(@width,@height)
      for sprite in @state_sprites
        unless sprite.bitmap.nil?
          sprite.bitmap.dispose unless sprite.bitmap.disposed?
        end
        sprite.bitmap = state_dummy
        sprite.ox = self.ox
        sprite.oy = self.oy
      end
      
      ##################################################
    
        if @battler.is_a?(Game_Enemy)
          @battler.height = @height
        end
        # 戦闘不能または隠れ状態なら不透明度を 0 にする
        if @battler.dead? or @battler.hidden
          self.opacity = 0
        end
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
        unless $纵版战斗 #and @battler.is_a?(Game_Actor)
          self.bitmap = RPG::Cache.battler(@battler_name,@battler_hue)
        else
          self.bitmap = RPG::Cache.battler(@battler_name+"_纵版", @battler_hue)
        end
        @width = bitmap.width
        @height = bitmap.height
        self.ox = @width / 2
        self.oy = @height        
      end        
      
      if @battler.is_a?(Game_Enemy)
        @battler.height = @height
      end
      # 戦闘不能または隠れ状態なら不透明度を 0 にする
      if @battler.dead? or @battler.hidden
        self.opacity = 0
      end
      
    end

    # アニメーション ID が現在のものと異なる場合
    
    @state_animation_display_flag = false if @state_animation_display_flag.nil?
    
    unless @slave_flag ## 作为主战斗图
    
      ###################################
      # 不死鸟真态处理
      hide_state_id = nil
      for state_id in $不死鸟真态类似状态
        if @battler.state?(state_id)
          hide_state_id = state_id
          break
        end
      end
      if !hide_state_id.nil?
        if $scene.action_battlers.empty? # or @battler.is_a?(Game_Enemy)
          #if $scene.is_a?(Scene_Battle) and not $scene.action_battlers.include?(@battler)
          if @battler.state_animation_id != @state_animation_id or @state_animation_display_flag == false
            @state_animation_id = @battler.state_animation_id
            loop_animation($data_animations[@state_animation_id[0]])
            for i in 0...@state_sprites.size
              sprite = @state_sprites[i]
              unless sprite.nil? or @state_animation_id[i+1].nil?
                sprite.available = true
                sprite.loop_animation($data_animations[@state_animation_id[i+1]])
              end
            end
            @state_animation_display_flag = true
          end
          self.bitmap = nil if not self.bitmap.nil? #不死鸟真态中隐藏图像
        end
      else
      ######################################
        @battler_name = nil if self.bitmap.nil? #不死鸟真态结束后的图像恢复
        if $scene.action_battlers.empty? # or @battler.is_a?(Game_Enemy)
        #if $scene.is_a?(Scene_Battle) and not $scene.action_battlers.include?(@battler)
          if @battler.state_animation_id != @state_animation_id or @state_animation_display_flag == false
            @state_animation_id = @battler.state_animation_id
            loop_animation($data_animations[@state_animation_id[0]])
            for i in 0...@state_sprites.size
              sprite = @state_sprites[i]
              unless sprite.nil? or @state_animation_id[i+1].nil?
                sprite.available = true
                sprite.loop_animation($data_animations[@state_animation_id[i+1]])
              end
            end
            @state_animation_display_flag = true
          end
        else      
          @state_animation_display_flag = false
          loop_animation(nil) unless $行动中不隐藏状态动画.include?(self._loop_animation.id) 
          for i in 0...@state_sprites.size
            sprite = @state_sprites[i]
            unless sprite.nil?
              if sprite.available
                next if $行动中不隐藏状态动画.include?(sprite._loop_animation.id)
                sprite.loop_animation(nil)
                sprite.available = false
              end
            end
          end
        end
      end # 不死鸟真态处理
      ###################################
      
    end
    
    # 表示されるべきアクターの場合
    if @battler.is_a?(Game_Actor) and @battler_visible
      # メインフェーズでないときは不透明度をやや下げる
      if $game_temp.battle_main_phase
        self.opacity += 3 if self.opacity < 255
      else
        self.opacity -= 3 if self.opacity > 207
      end
    end
    # 明滅
    if @battler.blink
      blink_on
    else
      blink_off
    end
    # 不可視の場合
    unless @battler_visible
      # 出現
      if not @battler.hidden and not @battler.dead? and
         (@battler.damage.size < 2 or @battler.damage_pop.size < 2)
        appear
        @battler_visible = true
      end
    end
    # ダメージ
    unless @slave_flag ## 作为主战斗图
      for battler in @battler.damage_pop
        if battler[0].class == Array
          if battler[0][1] >= 0
            $scene.skill_se
          else
            $scene.levelup_se
          end
          damage(@battler.damage[battler[0]], false, 2)
        else
          damage(@battler.damage[battler[0]], @battler.critical[battler[0]])
        end
        if @battler.damage_sp.include?(battler[0])
          damage(@battler.damage_sp[battler[0]],
                  @battler.critical[battler[0]], 1)
          @battler.damage_sp.delete(battler[0])
        end
#######################暴击加效果判定#######################
        critical = @battler.critical[battler[0]]
        if critical
          user = battler[0]
          for state_id in $暴击加效果.keys
            if user.state?(state_id)
              for effect_key in $暴击加效果[state_id]
                effect_name = effect_key[0]
                value = effect_key[1]
                case effect_name
                when "hp"
                  delta = (user.maxhp*value).round
                  $scene.get_battler_sprite(user).damage(-delta,false,0)
                  user.hp += delta
                when "maxhp"
                  # 增加最大HP，不额外回复当前HP；沿用现有属性写入规则。
                  delta = (user.maxhp * value).round
                  user.maxhp += delta
                when "sp"
                  delta = (user.maxsp*value).round
                  $scene.get_battler_sprite(user).damage(-delta,false,1)
                  user.sp += delta
                when "agi"
                  user.agi+=(user.agi*value).round
                when "str"
                  user.str+=(user.str*value).round
                when "dex"
                  user.dex+=(user.dex*value).round
                else
                  user.add_state(value) unless user.state?(value)
                end
              end
            end
          end
        end
        ############################################################   
        @battler.damage_pop.delete(battler[0])
        @battler.damage.delete(battler[0])  
        @battler.critical.delete(battler[0])
      end
    end
    # 可視の場合
    if @battler_visible
      # 逃走
      if @battler.hidden
        $game_system.se_play($data_system.escape_se)
        unless @battler.no_escape_ani == true
          escape 
        else
          self.opacity = 0
        end
        @battler_visible = false
      end
      # 白フラッシュ
      if @battler.white_flash
        whiten
        @battler.white_flash = false
      end
      # アニメーション
      unless @battler.animation.empty? or cannot_play_animation? ## 在可播放动画时
        for animation in @battler.animation.reverse
          animation($data_animations[animation[0]], animation[1])
          @battler.animation.delete(animation)
          @flash_on = true
          @flash_timing = ANIMATION_MAX_WAIT
        end
      else
        if @flash_on == true
          unless $特殊状态下不恢复战斗图.empty?
            for state_id in $特殊状态下不恢复战斗图
              if @battler.state?(state_id)
                @flash_on = false
                break
              end
            end
          end
          unless $特殊角色不恢复战斗图.empty?
            battler_id = @battler.id
            battler_id = - battler_id if @battler.is_a?(Game_Enemy)
            for actor_id in $特殊状态下不恢复战斗图
              if actor_id == battler_id
                @flash_on = false
                break
              end
            end
          end
        end
        if @flash_on == true
          if $scene.action_battlers.empty?
            @flash_timing -= 1
          end
          if @flash_timing <= 0
            self.flash(Color.new(255,255,255,0),0)
            @flash_on = false
          end
        end
      end
=begin
      # コラプス
      if @battler.total_damage.empty? and @battler.dead?
        if $scene.dead_ok?(@battler)
          if @battler.is_a?(Game_Enemy)
            $game_system.se_play($data_system.enemy_collapse_se)
          else
            $game_system.se_play($data_system.actor_collapse_se)
          end
          collapse
          @battler_visible = false
        end
      end
=end
if @battler.damage.empty? and @battler.dead?
  if $scene.dead_ok?(@battler)
    if @battler.is_a?(Game_Enemy)
      # ★ 优先判断：是否为特殊BOSS ★
      #if $BOSS_死亡列表.include?(@battler.id)
       # process_boss_death
        #return  # ← BOSS 保留 return，跳过后面的 collapse
      # ★ 次优先：是否为爆炸型敌人 ★
      if $死亡会爆炸的人物.include?(@battler.id)
        Audio.se_play("Audio/SE/se_enep01", 100, 100)
        $game_screen.start_flash(Color.new(255,255,255,200),40)
        $game_screen.start_shake(10,8,30)
        # ← 这里不 return，继续执行下面的 collapse
      # ★ 普通敌人 ★
      else
        $game_system.se_play($data_system.enemy_collapse_se)
        # ← 这里不 return，继续执行下面的 collapse
      end
      # ★★★ 删掉这里的 return ★★★
      
    else  # ← 角色死亡处理
      if @battler.id == 13  # 灵梦
        if rand(2) == 1
          Audio.se_play("Audio/SE/02", 100, 100)
        else
          Audio.se_play("Audio/SE/03", 100, 100)
        end
      elsif @battler.id == 1  # 魔理沙
        Audio.se_play("Audio/SE/1_64", 100, 100)
      elsif @battler.id == 2  # 爱丽丝
        Audio.se_play("Audio/SE/3_64", 100, 100)
      elsif @battler.id == 4  # 帕秋莉
        Audio.se_play("Audio/SE/4_97", 100, 100)
      elsif @battler.id == 7  # 文文
        Audio.se_play("Audio/SE/11_64", 100, 100)
      elsif @battler.id == 8  # 早苗
        Audio.se_play("Audio/SE/15_63", 100, 100)
      elsif @battler.id == 9  # 小町
        Audio.se_play("Audio/SE/12_65", 100, 100)
      elsif @battler.id == 6  # 铃仙
        Audio.se_play("Audio/SE/10_65", 100, 100)
      elsif @battler.id == 12  # UUZ
        Audio.se_play("Audio/SE/7_65", 100, 100)
      elsif @battler.id == 14  # 恋恋
        Audio.se_play("Audio/SE/恋恋-被攻击3", 100, 100)
      elsif @battler.id == 15  # 八云紫
        Audio.se_play("Audio/SE/8_65", 100, 100)
      elsif @battler.id == 16  # 咲夜
        Audio.se_play("Audio/SE/2_65", 100, 100)
      elsif @battler.id == 10  # 天子
        Audio.se_play("Audio/SE/14_74", 100, 100)
      elsif @battler.id == 24  # ⑨
        Audio.se_play("Audio/SE/13_64", 100, 100)
      elsif @battler.id == 20  # 美铃
        Audio.se_play("Audio/SE/17_65", 100, 100)
      else
        $game_system.se_play($data_system.actor_collapse_se)
      end
    end  # ← 关闭 if @battler.is_a?(Game_Enemy)
    
    # ★★★ 所有非 BOSS 敌人和角色都会执行到这里 ★★★
    collapse
    @battler_visible = false
  end
end
end
    
=begin
    # スプライトの座標を設定
    self.x = @battler.screen_x+bias[0]
    self.y = @battler.screen_y+bias[1]+@hover_y
    self.z = @battler.screen_z+bias[1]
    if @battler.is_a?(Game_Enemy)
      self.zoom_x = @battler.real_zoom * @battler.zoom
      self.zoom_y = @battler.real_zoom * @battler.zoom
    end
    
    for sprite in @state_sprites #同步状态图像
      next if sprite.nil?
      if sprite.available
        sprite.battler = self.battler unless sprite.battler == self.battler
        sprite.x = self.x unless sprite.x == self.x
        sprite.y = self.y unless sprite.y == self.y
        sprite.z = self.z unless sprite.z == self.z
        sprite.visible = self.visible unless sprite.visible == self.visible
        sprite.opacity = self.opacity unless sprite.opacity == self.opacity      
        sprite.update
      else
        if sprite.visible
           sprite.visible = false
           sprite.update
        end
      end
    end
=end
      #=========================================================================
    # ★ 先设置默认坐标，再让运动代码覆盖 ★
    #=========================================================================
=begin
    # スプライトの座標を設定（默认值）
    self.x = @battler.screen_x + bias[0]
    self.y = @battler.screen_y + bias[1] + @hover_y
    self.z = @battler.screen_z + bias[1]
    if @battler.is_a?(Game_Enemy)
      self.zoom_x = @battler.real_zoom * @battler.zoom
      self.zoom_y = @battler.real_zoom * @battler.zoom
    end
=end
    # スプライトの座標を設定
    self.x = @battler.screen_x
    self.y = @battler.screen_y
    self.z = @battler.screen_z

    if @battler.is_a?(Game_Enemy)
      self.zoom_x = @battler.real_zoom * @battler.zoom
      self.zoom_y = @battler.real_zoom * @battler.zoom
    else
  # ★★★ 新增：角色跟随镜头缩放 ★★★
       s = $scene.spriteset rescue nil
        if s && s.real_zoom != 1.0
          self.zoom_x = s.real_zoom
          self.zoom_y = s.real_zoom
        else
          self.zoom_x = 1.0
          self.zoom_y = 1.0
        end
    end
    #=========================================================================
    # ★ 战斗图运动区（放在这里，覆盖上面的默认坐标） ★
    #=========================================================================
    
    #--- 平滑飞行组 ---
    if $平滑飞行组 != nil
      for j in $平滑飞行组
        if @battler.is_a?(Game_Enemy) and @battler.id == j
          self.x = @battler.screen_x # X坐标
          if self.move_step == nil
            self.move_step = 1 + rand(16)
          end
          self.move_step += 2
          if self.move_step > 16
            self.move_step = 2
          end
          
          for i in 1...3 
            if self.move_step == i * 2
              self.y = (@battler.screen_y + self.move_step / 2)
              self.y += 1
            end  
          end  
         
          for i in 3...6
            if self.move_step == i * 2
              self.y = (@battler.screen_y + (16 - self.move_step) / 2) 
              self.y -= 1
            end  
          end  
        end
      end
    end
    
    #--- 灵敏跳跃组 ---
    if $灵敏跳跃组 != nil
      for j in $灵敏跳跃组
        if @battler.is_a?(Game_Enemy) and @battler.id == j
          if self.move_step == nil
            self.move_step = 3 + rand(32)
          end
          self.move_step += 2
          if self.move_step > 32
            self.move_step = 2
          end
          if self.move_move == nil
            self.move_move = 0
          end
          for i in 1...8 
            if self.move_step == 2 * i      
              self.x = (@battler.screen_x + (self.move_step / 2))
            elsif self.move_step == 5 + 2 * i 
              self.x = (@battler.screen_x + ((10 - self.move_step) / 2))
            end
          end
          self.y = (@battler.screen_y + self.move_move)
          for i in 1...10
            if self.move_step == (i * 16 - 14) * 2
              self.move_move += 16
            elsif self.move_step == (i * 16 - 13) * 2
              self.move_move += 9
            elsif self.move_step == (i * 16 - 12) * 2
              self.move_move += 6
            elsif self.move_step == (i * 16 - 11) * 2
              self.move_move += 4
            elsif self.move_step == (i * 16 - 10) * 2
              self.move_move += 3
            elsif self.move_step == (i * 16 - 9) * 2
              self.move_move += 2
            elsif self.move_step == (i * 16 - 8) * 2
              self.move_move += 1
            elsif self.move_step == (i * 16 - 6) * 2
              self.move_move -= 1
            elsif self.move_step == (i * 16 - 5) * 2
              self.move_move -= 2
            elsif self.move_step == (i * 16 - 4) * 2
              self.move_move -= 3
            elsif self.move_step == (i * 16 - 3) * 2
              self.move_move -= 4
            elsif self.move_step == (i * 16 - 2) * 2
              self.move_move -= 6
            elsif self.move_step == (i * 16 - 1) * 2
              self.move_move -= 9 
            elsif self.move_step == i * 16 * 2 
              self.move_move -= 16  
            end
          end
        end
      end
    end
    
    #--- 神绮 (ID 239) ---
    if @battler.is_a?(Game_Enemy) and @battler.id == 239
      if self.move_step == nil
        self.move_step = 0 
      end
      if $game_switches[170] == false
        self.yfix = 0
      else
        if self.yfix > -480
          self.yfix -= 20
        end
      end  
      self.move_step += 1
      unless $game_switches[130] == true
        if self.move_step >= 180
          self.move_step = 0
        end 
        self.move_angle = self.move_step * (Math::PI) / 90
      else # 天意狂暴
        if self.move_step <= 90
          self.move_angle = self.move_step / 2 * (Math::PI) / 90 
        elsif self.move_step <= 180 
          self.move_angle = 90 * (Math::PI) / 180
        elsif self.move_step <= 270 
          self.move_angle = (self.move_step - 180) / 2 * (Math::PI) / 90
        elsif self.move_step <= 360
          self.move_angle = 180 * (Math::PI) / 180
        elsif self.move_step <= 450 
          self.move_angle = (self.move_step - 360) / 2 * (Math::PI) / 90
        elsif self.move_step <= 540
          self.move_angle = 270 * (Math::PI) / 180
        elsif self.move_step <= 630 
          self.move_angle = (self.move_step - 540) / 2 * (Math::PI) / 90
        elsif self.move_step <= 720
          self.move_angle = 360 * (Math::PI) / 180
        else
          self.move_step = 0
          self.move_angle = 0
        end  
      end
      self.x = @battler.screen_x + 90 * (Math.cos(self.move_angle))
      self.y = @battler.screen_y + 50 * (Math.sin(self.move_angle)) + self.yfix
      $tyX = self.x
      $tyY = self.y
      $tyangle = self.move_angle
      self.z = 11
    end
    
    #--- 魅魔 (ID 241) ---
    if @battler.is_a?(Game_Enemy) and @battler.id == 241
      if self.move_step == nil
        self.move_step = 0 
      end
      if $game_switches[170] == false
        self.yfix = 0
      else
        if self.yfix > -480
          self.yfix -= 20
        end
      end  
      self.move_step += 1
      unless $game_switches[130000] == true
        if self.move_step >= 360
          self.move_step = 0
        end 
        self.move_angle = self.move_step * (Math::PI) / 180
      else # 天意狂暴
        if self.move_step <= 180
          self.move_angle = self.move_step / 2 * (Math::PI) / 180  
        elsif self.move_step <= 360 
          self.move_angle = 90 * (Math::PI) / 180
        elsif self.move_step <= 540 
          self.move_angle = (self.move_step - 180) / 2 * (Math::PI) / 180
        elsif self.move_step <= 720
          self.move_angle = 180 * (Math::PI) / 180
        elsif self.move_step <= 900 
          self.move_angle = (self.move_step - 360) / 2 * (Math::PI) / 180
        elsif self.move_step <= 1080
          self.move_angle = 270 * (Math::PI) / 180
        elsif self.move_step <= 1260 
          self.move_angle = (self.move_step - 540) / 2 * (Math::PI) / 180
        elsif self.move_step <= 1440
          self.move_angle = 360 * (Math::PI) / 180
        else
          self.move_step = 0
          self.move_angle = 0
        end  
      end
      self.x = @battler.screen_x + 180 * (Math.cos(self.move_angle))
      self.y = @battler.screen_y + 100 * (Math.sin(self.move_angle)) + self.yfix
      $tyX = self.x
      $tyY = self.y
      $tyangle = self.move_angle
      self.z = 11
    end
    
    #--- 天仪组 (ID 242~245) ---
    for j in [242,243,244,245]
      if @battler.is_a?(Game_Enemy) and @battler.id == j
        if self.move_step == nil or ($game_switches[135] == true) or ($game_switches[136] == true) or ($game_switches[137] == true) or ($game_switches[138] == true)
          if j == 242
            self.move_step = 0
            $game_switches[135] = false
          elsif j == 243
            self.move_step = 90
            $game_switches[136] = false
          elsif j == 244
            self.move_step = 180
            $game_switches[137] = false
          elsif j == 245  
            self.move_step = 270  
            $game_switches[138] = false
          end
        end 
        
        if self.move_step <= 180
          self.z = 12
        elsif self.move_step <= 360
          self.z = 10
        end
        
        if $game_switches[130] == true  
          self.move_step += 2 + rand(22)
        else  
          self.move_step += 2
        end
      
        if self.move_step >= 360
          self.move_step = 0
        end 
        
        self.move_angle = self.move_step * (Math::PI) / 180
        if $game_switches[130] == true
          if self.move_step <= 100 and self.move_step >= 80 and $tyangle == 1.5 * (Math::PI)
            self.x = $tyX + 260 * (Math.cos(self.move_angle)) - 20
            self.y = $tyY + 260 * (Math.sin(self.move_angle)) - 60  
          else  
            self.x = $tyX + 160 * (Math.cos(self.move_angle)) - 20
            self.y = $tyY + 160 * (Math.sin(self.move_angle)) - 60
          end
          unless $game_party.easy_mode
            if self.move_step <= 91 and self.move_step >= 89 and $tyangle == 1.5 * (Math::PI)
              @battler.at += @battler.maxat
              @battler.atp = 100 * @battler.at / @battler.maxat
            end      
          end
        else
          self.x = $tyX + 80 * (Math.cos(self.move_angle)) - 20
          self.y = $tyY + 40 * (Math.sin(self.move_angle)) - 60
        end
      end
    end
    #--- 战斗图运动区结束 ---
    
    #=========================================================================
    # ★ 同步状态图像 ★
    #=========================================================================
    for sprite in @state_sprites
      next if sprite.nil?
      if sprite.available
        sprite.battler = self.battler unless sprite.battler == self.battler
        sprite.x = self.x unless sprite.x == self.x
        sprite.y = self.y unless sprite.y == self.y
        sprite.z = self.z unless sprite.z == self.z
        sprite.visible = self.visible unless sprite.visible == self.visible
        sprite.opacity = self.opacity unless sprite.opacity == self.opacity      
        sprite.update
      else
        if sprite.visible
           sprite.visible = false
           sprite.update
        end
      end
    end
  end
end

#============================================================================
# ■ Sprite
#----------------------------------------------------------------------------
#============================================================================
module RPG
  class Sprite
    attr_reader :_loop_animation
  end
end