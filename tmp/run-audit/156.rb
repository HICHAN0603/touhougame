# 增加了可以根据技能来进行反转的方式 Zunk 2010 06 27

# 增加了配合纵横版转换的内容 2010 08 14

# 把技能动画图的高清晰版储存为"文件名_hi_res"就可以自动载入高分辨率版的图像 2010 09 22

# 动画Y坐标修正属性 2011 03 16
ANIMATION_Y_CORRECTION_ELEMENT = 55 
#带有此属性的技能或者对属性有效度为A的人物使用的全屏幕动画将对准屏幕中心

# 状态动画Z坐标修正 2011 05 28
ANIMATION_Z_CORRECTION_LIST = [484,1130,1220,1050,1277,1318,1330,1331,1291,1292,1411,1424,1432,1483]
#列表的状态动画将会低于所有角色的战斗图

#==============================================================================
# ■ Game_Temp
#------------------------------------------------------------------------------
# 　在沒有存檔的情況下，處理臨時資料的類別。
# 　這個類別的實例請參考 $game_temp 。
#==============================================================================
class Game_Temp
  attr_accessor     :skillhue_list       #特定技能的动画色调变更列表
  attr_accessor    :animeturn                #動畫反轉標誌
  attr_accessor    :animeuser             #动画发动者id
  attr_accessor    :can_animeturn_list           #允许反转动画ID列表
  attr_accessor    :e_can_animeturn_list           #敌人的允许反转动画ID列表
  attr_accessor    :must_animeturn_list      #必然进行反转的动画ID列表
  
  #--------------------------------------------------------------------------
  # ● 初始化物件
  #--------------------------------------------------------------------------
  alias initialize_animeturn initialize
  def initialize
    initialize_animeturn
     #@preloaded_animation_bitmap = {}
     @animeturn = false 
     
     #############################################################################  
     ############################指定技能动画色调变更###################################
     
     #########特定技能的动画色调变更列表，会叠加原动画指定的色调,值为0到360
     @skillhue_list = {}
     #格式：@skillhue_list[技能id] = [[色调偏移量,发动者id,是否以发动者色调为基础],[色调偏移量2,发动者id2,是否以发动者色调为基础2]....]
     # 负数id表示敌人，正数id表示自机,id==0时表示发动者任意
     # 技能id为0可以代表普通攻击
     # 如 @skillhue_list[382] = [[123,1,false]] #1号玩家使用382号技能动画里色调偏移123
=begin
      @skillhue_list[0] = [
                          [0,-79,true],#针对33号敌人的普攻，true表示以技能发动者色调为基础，0表示技能色调直接等于发动者的战斗图色调
                          [0,-85,true],
                           [0,-6,true],
                          [0,-96,true],
                          [0,-97,true],
                          [0,-85,true],
                         [0,-102,true],
                          [0,-213,true],
                          [0,-222,true],
                           [0,-264,true],
                          [0,-272,true],
                          [0,-299,true],
                          [0,-303,true],
                          [0,-306,true],
                          [0,-335,true],
                          [0,-173,true]
                             ]                 
      @skillhue_list[399] = [[0,-65,true]]
      @skillhue_list[400] = [[0,-65,true]]
      @skillhue_list[401] = [[0,-65,true]]
      @skillhue_list[402] = [[0,-65,true]]
      @skillhue_list[408] = [[0,-65,true]]
      @skillhue_list[454] = [[0,-96,true]]
      @skillhue_list[455] = [[0,-97,true]]
      @skillhue_list[467] = [[0,-102,true]]
      @skillhue_list[593] = [[0,-162,true]] 
      @skillhue_list[594] = [[0,-162,true]]  
      @skillhue_list[595] = [[0,-163,true]] 
      @skillhue_list[596] = [[0,-164,true]] 
      @skillhue_list[433] = [[0,-173,true]] 
      @skillhue_list[597] = [[0,-213,true]] 
      @skillhue_list[730] = [[0,-222,true]] 
      @skillhue_list[785] = [[0,-247,true]] 
      @skillhue_list[786] = [[0,-247,true]] 
      @skillhue_list[787] = [[0,-247,true]] 
      @skillhue_list[788] = [[0,-247,true]] 
      @skillhue_list[819] = [[0,-264,true]] 
      @skillhue_list[820] = [[0,-264,true]] 
      @skillhue_list[860] = [[0,-264,true]] 
      @skillhue_list[877] = [[0,-272,true]] 
      @skillhue_list[914] = [[0,-287,true]] 
      @skillhue_list[915] = [[0,-287,true]] 
      @skillhue_list[916] = [[0,-288,true]] 
      @skillhue_list[917] = [[0,-288,true]] 
      @skillhue_list[918] = [[0,-289,true]] 
      @skillhue_list[919] = [[0,-289,true]]
      @skillhue_list[920] = [[0,-289,true]]
      @skillhue_list[921] = [[0,-299,true]]
      @skillhue_list[1008] = [[0,-303,true]]
      @skillhue_list[1018] = [[0,-306,true]]
      @skillhue_list[1009] = [[0,-303,true]]
      @skillhue_list[1131] = [[0,-335,true]]
      @skillhue_list[1132] = [[0,-335,true]]
=end
     #############################################################################  
     ############################指定技能ID反转###################################
     
    
     #########允许进行自动反转的技能ID列表，敌方使用该技能时动画会反转
     @can_skillturn_list = []
     
     #########敌人的允许进行自动反转的技能ID列表，我方使用该技能时动画会反转
     @e_can_skillturn_list = []
     
     
     #############################################################################
     ############################直接手动指定动画ID反转###########################
  
     #########允许进行自动反转的动画ID列表，该动画应用在敌人身上时会自动反转
     #########（作为敌人的起手动画与我方的收手动画时）
     @can_animeturn_list = [761,1108,1399,1516]
    
     #########敌人的允许进行自动反转的动画ID列表，该动画应用在我方身上时会自动反转
     #########（作为我方的起手动画与敌方的收手动画时）
     @e_can_animeturn_list = []
  
    
     ######必然进行反转的动画ID列表，该动画应用在敌我身上都会反转
     @must_animeturn_list = [76,1563,1879,1880,1881,1882,1883,1910,1911,1912,1516]
    
     ##########默认不进行任何反转
    
    
     #将技能对应的ID加入动画列表中
     for skill_id in @can_skillturn_list
       @can_animeturn_list.push($data_skills[skill_id].animation1_id) unless @can_animeturn_list.include?($data_skills[skill_id].animation1_id)
       @e_can_animeturn_list.push($data_skills[skill_id].animation2_id) unless @e_can_animeturn_list.include?($data_skills[skill_id].animation2_id)
     end
     for skill_id in @e_can_skillturn_list
       @can_animeturn_list.push($data_skills[skill_id].animation2_id) unless @can_animeturn_list.include?($data_skills[skill_id].animation2_id)
       @e_can_animeturn_list.push($data_skills[skill_id].animation1_id) unless @e_can_animeturn_list.include?($data_skills[skill_id].animation1_id)
     end
   end
end

#==============================================================================
# ■ Scene_Battle (分割定義 1)
#------------------------------------------------------------------------------
# 　處理戰鬥畫面的類別。
#==============================================================================
class Scene_Battle
#------------------------------------------------------------------------------
# ●主處理
#------------------------------------------------------------------------------
  alias main_animeturn main
  def main
    main_animeturn
     $game_temp.animeturn = false #動畫反轉標誌關閉
     $game_temp.animeuser = nil #动画发动者id
  end  
  #--------------------------------------------------------------------------
  # ● ????更新 (??????? ???? 3 : 行動側???????)
  #--------------------------------------------------------------------------
  alias update_phase4_step3_animeturn  update_phase4_step3
  def update_phase4_step3(battler)
   
    #如果行動者是敵人，反轉戰鬥動畫
    #if battler.is_a?(Game_Enemy)
    #  $game_temp.animeturn = true
    #else
    #  $game_temp.animeturn = false
    #end
    $game_temp.animeuser = battler
    #調用原方法
    update_phase4_step3_animeturn(battler)
  end

  #--------------------------------------------------------------------------
  # ● ????更新 (??????? ???? 4 : 行動側???????)
  #--------------------------------------------------------------------------
  #alias animeturn_update_phase4_step1_zunk20100909 update_phase4_step4
  #def update_phase4_step4(battler)
    #調用原方法
  #  $game_temp.animeuser = battler
  #  animeturn_update_phase4_step1_zunk20100909(battler)   
  #end
  
  #--------------------------------------------------------------------------
  # ● ????更新 (??????? ???? 6 : ??????)
  #--------------------------------------------------------------------------
 alias update_phase4_step6_animeturn  update_phase4_step6
  def update_phase4_step6(battler)
    #調用原方法
    update_phase4_step6_animeturn(battler)
    #反轉標記為false
    $game_temp.animeturn = false
    $game_temp.animeuser = nil
  end    
end


#============================================================================
# ■ Sprite
#----------------------------------------------------------------------------
#============================================================================
class Sprite
  attr_accessor :state_animation_display_below_actor
end

#============================================================================
# ■ module  RPG
#----------------------------------------------------------------------------
# 　RPG模塊
#============================================================================

#module RPG
  #class Sprite < ::Sprite
 class Sprite_Battler < RPG::Sprite
    attr_accessor :no_turn_flag   #禁止反转标记
    attr_accessor :must_turn_flag #必然反转标记，此标记优先度更高
    #attr_accessor :enemy_flag      #调用者是否为动画发动者标记

 #--------------------------------------------------------------------------
  # ●設定動畫
  #--------------------------------------------------------------------------     
    def animation(animation, hit)
      return if animation == nil
      #if @battler.is_a?(Game_Enemy)
      #  $game_temp.animeturn = true
      #else
      #  $game_temp.animeturn = false
      #end
      #if $game_temp.can_animeturn_list.include?(animation.id) and $game_temp.animeturn == true ####当前动画在允许反转列表内且调用者为敌人
      #  @no_turn_flag = false ####允许反转
      #else
      #  if $game_temp.e_can_animeturn_list.include?(animation.id) and $game_temp.animeturn == false ####当前动画在敌人的允许反转列表内且调用者为玩家
      #    @no_turn_flag = false ####允许反转
      #    $game_temp.animeturn = true
      #  else
      #    @no_turn_flag = true ####禁止反转
      #  end ####
      #end ####
      #if $game_temp.must_animeturn_list.include?(animation.id) ####当前动画在必然反转列表内
      #  @must_turn_flag = true
      #else
      #  @must_turn_flag = false
      #end ####
      turn_flag = turn_animation?(animation)
      
      num = @_animation.size
      ####################色调变更#################
      animation_hue = animation.animation_hue
      unless $game_temp.animeuser.nil?
        if $game_temp.animeuser.current_action.skill_id != nil
          id = nil
          id = $game_temp.animeuser.current_action.skill_id if $game_temp.animeuser.current_action.kind == 1
          id = 0 if $game_temp.animeuser.current_action.kind == 0
          hue_change = false
          new_skillhue = []
          if $game_temp.skillhue_list.has_key?(id)
            for skillhue in $game_temp.skillhue_list[id]
              #if ($game_temp.animeuser.is_a?(Game_Enemy) and $game_temp.skillhue_list[id][1] < 0) or ($game_temp.animeuser.is_a?(Game_Actor) and $game_temp.skillhue_list[id][1] > 0)   
              #  hue_change = true if $game_temp.skillhue_list[id][1].abs == $game_temp.animeuser.id
              #end
              #hue_change = true if $game_temp.skillhue_list[id][1] == 0
              if ($game_temp.animeuser.is_a?(Game_Enemy) and skillhue[1] < 0) or ($game_temp.animeuser.is_a?(Game_Actor) and skillhue[1] > 0)   
                if skillhue[1].abs == $game_temp.animeuser.id
                  hue_change = true 
                  new_skillhue = skillhue
                  break
                end
              else
                if skillhue[1] == 0
                  hue_change = true 
                  new_skillhue = skillhue
                  break
                end
              end
            end
          end    
          if hue_change == true          
            animation_hue = $game_temp.animeuser.battler_hue if new_skillhue[2] == true
            animation_hue += new_skillhue[0]
          end
        end      
      end
      #############################################
      @_animation.push([animation, hit, animation.frame_max, []])
      ###################################################
      #bitmap = RPG::Cache.animation(animation.animation_name,animation_hue)
      
                              #animation.animation_hue)
      #unless $game_temp_data.is_animation_preloaded?(animation.id)
      unless $game_temp_data && $game_temp_data.is_animation_preloaded?(animation.id)
        begin
          bitmap = RPG::Cache.animation(animation.animation_name+"_hi_res",animation_hue)
                                      #animation.animation_hue)
        rescue
          begin
          bitmap = RPG::Cache.animation(animation.animation_name,animation_hue)
                                      #animation.animation_hue)
          rescue
            p "找不到动画"+animation.animation_name
            bitmap = RPG::Cache.animation("",animation_hue)
          end
        end    
      else
        bitmap = $game_temp_data.get_preloaded_animation(animation.id)
      end
      ###################################################
      if @@_reference_count.include?(bitmap)
        @@_reference_count[bitmap] += 1
      else
        @@_reference_count[bitmap] = 1
      end
      if @_animation[num][0].position != 3 or
          not @@_animations.include?(animation)
        for i in 0..15
          #修正sprite的視口為空的問題(戰鬥時才指定)
          if   $game_temp.in_battle
             sprite = ::Sprite.new(self.viewport)
          else
             sprite = ::Sprite.new
           end
          sprite.visible = false #
          sprite.bitmap = bitmap #
          sprite.turn_flag = turn_flag
          sprite.tone = self.tone ###
          sprite.state_animation_display_below_actor = false
          @_animation[num][3].push(sprite)
        end
        unless @@_animations.include?(animation)
          @@_animations.push(animation)
        end
      end
      update_animation(@_animation[num])
    end
  #--------------------------------------------------------------------------
  # ●設置動畫
  #-------------------------------------------------------------------------- 
   def animation_process_timing(timing, hit)
      if (timing.condition == 0) or
         (timing.condition == 1 and hit == true) or
         (timing.condition == 2 and hit == false)
        if timing.se.name != ""
          se = timing.se
          Audio.se_play("Audio/SE/" + se.name, se.volume, se.pitch)
        end
        case timing.flash_scope
        when 1
          self.flash(timing.flash_color, timing.flash_duration * 2)
        when 2
          if self.viewport != nil
            self.viewport.flash(timing.flash_color, timing.flash_duration * 2)
          end
        when 3
          self.flash(nil, timing.flash_duration * 2)
        end
      end
    end

  #--------------------------------------------------------------------------
  # ●設置循環(狀態)動畫
  #-------------------------------------------------------------------------- 
    def loop_animation(animation)
      return if animation == @_loop_animation  
      dispose_loop_animation
      @frozen = false ###冻结
      @_loop_animation = animation
      return if @_loop_animation == nil
      @_loop_animation_index = 0
      animation_name = @_loop_animation.animation_name
      animation_hue = @_loop_animation.animation_hue
      ###################################################
      #bitmap = RPG::Cache.animation(animation_name, animation_hue)
      unless $game_temp_data && $game_temp_data.is_animation_preloaded?(@_loop_animation.id)
      #unless $game_temp_data.is_animation_preloaded?(@_loop_animation.id)
        begin
          bitmap = RPG::Cache.animation(animation_name+"_hi_res", animation_hue)
        rescue
          begin
            bitmap = RPG::Cache.animation(animation_name, animation_hue)
          rescue
            p "找不到动画"+animation_name
            bitmap = RPG::Cache.animation("",animation_hue)
          end
        end
      else
        bitmap = $game_temp_data.get_preloaded_animation(@_loop_animation.id)
      end
      ###################################################
      if @@_reference_count.include?(bitmap)
        @@_reference_count[bitmap] += 1
      else
        @@_reference_count[bitmap] = 1
      end
      @_loop_animation_sprites = []
      if ANIMATION_Z_CORRECTION_LIST.include?(@_loop_animation.id)
        state_animation_display_below_actor = true
      else
        state_animation_display_below_actor = false
      end
      for i in 0..15
         #修正sprite的視口為空的問題(戰鬥時才指定)
          if   $game_temp.in_battle
             sprite = ::Sprite.new(self.viewport)
          else
             sprite = ::Sprite.new
          end
        sprite.visible = false #
        sprite.bitmap = bitmap #
        sprite.state_animation_display_below_actor = state_animation_display_below_actor
        @_loop_animation_sprites.push(sprite)
      end
      # update_loop_animation
    end
  #--------------------------------------------------------------------------
  # ●更新循環(狀態)動畫
  #--------------------------------------------------------------------------     
  def update_loop_animation
      ###冻结
      if $game_temp.freeze_flag and self.battler != $scene.time_stop_battler
        unless @frozen
          for sprite in @_loop_animation_sprites
            if sprite.tone.gray != 255
              sprite.tone.gray = 255
            end
          end
          @old_loop_animation_index = @_loop_animation_index
          @frozen = true
        else
          @_loop_animation_index = @old_loop_animation_index
        end
      else
        if @frozen
          for sprite in @_loop_animation_sprites
            if sprite.tone.gray != 0
              sprite.tone.gray = 0
            end
          end
          @frozen = false
        end
      end
      ###
      ###命令回合不播放状态
#      unless $game_temp.battle_main_phase
 #       if !$scene.actor_command_window.active or $game_temp.freeze_flag
#          return
#        end
#      end
      ####
      frame_index = @_loop_animation_index
      cell_data = @_loop_animation.frames[frame_index].cell_data
      position = @_loop_animation.position
      #animation_set_sprites(@_loop_animation_sprites, cell_data, position)
      animation_set_sprites(@_loop_animation_sprites, cell_data, position, true) 
      ###冻结
      unless @frozen
        for timing in @_loop_animation.timings
          if timing.frame == frame_index
            animation_process_timing(timing, true)
          end
        end
      end
      ###
    end
  #--------------------------------------------------------------------------
  # ●設定動畫圖像
  #--------------------------------------------------------------------------
 def animation_set_sprites(sprites, cell_data, position, state = false)
      for i in 0..15
        sprite = sprites[i]
        pattern = cell_data[i, 0]
        if sprite == nil or pattern == nil or pattern == -1
          sprite.visible = false if sprite != nil
          next
        end
        sprite.visible = true
        ##############################################
        #sprite.src_rect.set(pattern % 5 * 192, pattern / 5 * 192, 192, 192)   
        if sprite.bitmap.width > 192 * 5 
          sprite_size = sprite.bitmap.width / 5
          zoom = sprite_size / 192.0
        else
          sprite_size = 192
          zoom = 1.0
        end
        sprite.src_rect.set(pattern % 5 * sprite_size, pattern / 5 * sprite_size, sprite_size, sprite_size)
        ##############################################
        if position == 3  #全畫面攻擊動畫位置

          if self.viewport != nil
            sprite.x = self.viewport.rect.width / 2
            skill_correction = false
=begin         
            if $game_temp.animeuser.current_action.skill_id != 0
              id = $game_temp.animeuser.current_action.skill_id
              if $data_skills[id].element_set.include?(ANIMATION_Y_CORRECTION_ELEMENT)
                skill_correction = true
              end
            end
=end
            if $game_temp.animeuser && $game_temp.animeuser.current_action && $game_temp.animeuser.current_action.skill_id != 0
              id = $game_temp.animeuser.current_action.skill_id
              if $data_skills[id] && $data_skills[id].element_set.include?(ANIMATION_Y_CORRECTION_ELEMENT)
                 skill_correction = true
              end
            end
            
            
            
            if ($game_temp.animeuser && $game_temp.animeuser.element_rate(ANIMATION_Y_CORRECTION_ELEMENT) == 200) or skill_correction == true
            #if $game_temp.animeuser.element_rate(ANIMATION_Y_CORRECTION_ELEMENT) == 200 or skill_correction == true
              #使用Y坐标修正
              sprite.y = self.viewport.rect.height/2
            else
              if $game_temp.in_battle and self.battler.is_a?(Game_Enemy)
                #sprite.y = self.viewport.rect.height - 320 #敵方動畫位置 
                sprite.y = self.viewport.rect.height - 240
              else
                #sprite.y = self.viewport.rect.height - 160  #我方動畫位置
                sprite.y = self.viewport.rect.height - 320
              end
            end
          else
            sprite.x = 320
            sprite.y = 240
          end
        else
          sprite.x = self.x + self.viewport.rect.x -
                      self.ox + self.src_rect.width / 2
          if $game_temp.in_battle and self.battler.is_a?(Game_Enemy)
            sprite.y = self.y - self.oy * self.zoom_y / 2 +
                        self.viewport.rect.y
            if position == 0
              sprite.y -= self.src_rect.height * self.zoom_y / 4
            elsif position == 2
              sprite.y += self.src_rect.height * self.zoom_y / 4
            end
          else
            sprite.y = self.y + self.viewport.rect.y -
                        self.oy + self.src_rect.height / 2
            sprite.y -= self.src_rect.height / 4 if position == 0
            sprite.y += self.src_rect.height / 4 if position == 2
          end
        end
        
         #如果是敵方使用戰鬥動畫，反轉位置

         
         #####配合纵横版战斗切换的修改#####################################
         #if $纵版战斗 and not $game_temp.animeuser.nil?
         #  if $game_temp.animeuser.is_a?(Game_Actor) and $game_temp.animeuser.index < ($game_party.actors.size/2)
             # 我方位于屏幕左侧的角色
         #    turn_again_flag = true
         #  else
         #    turn_again_flag = false 
             # 敌人攻击我方位于屏幕左侧的角色
         #    if $game_temp.animeuser.is_a?(Game_Enemy) and $game_temp.animeuser.current_action.target_index >= 0
         #      if $game_temp.animeuser.current_action.target_index < ($game_party.actors.size/2)
         #        turn_again_flag = true
         #      end
         #    end
         #  end
         #else
         #  turn_again_flag = false
         #end
         #################################################
         #if (($game_temp.animeturn && @no_turn_flag == false) || (@must_turn_flag == true)) ^ turn_again_flag
         if not state and sprite.turn_flag == true
              sprite.x -= cell_data[i, 1]
         else
              sprite.x += cell_data[i, 1]
         end
        sprite.y += cell_data[i, 2]
        
        ## 让玩家动画压在敌方动画上边
        if $game_temp.in_battle
          actor_correction = (self.battler.is_a?(Game_Actor) ? 0 : 480)
        else
          actor_correction = 0
        end
        #非全螢幕動畫的情況下(而且是戰鬥中)，動畫的Z軸等於作用對象的Z軸
          if position == 3 or not $game_temp.in_battle
            sprite.z = 2000 + actor_correction
          else 
            sprite.z = self.battler.screen_z + actor_correction
          end
          if sprite.state_animation_display_below_actor == true
            sprite.z = 0
          end
        ####################
        #sprite.ox = 96
        #sprite.oy = 96
        sprite.ox = sprite_size / 2
        sprite.oy = sprite_size / 2
        ####################
        #sprite.zoom_x = cell_data[i, 3] / 100.0
        #sprite.zoom_y = cell_data[i, 3] / 100.0
        sprite.zoom_x = cell_data[i, 3] / 100.0 / zoom
        sprite.zoom_y = cell_data[i, 3] / 100.0 / zoom
        ####################
      #  if position != 3
      #    sprite.zoom_x *= self.zoom_x
      #    sprite.zoom_y *= self.zoom_y
      #  end
       #如果是敵方使用戰鬥動畫而且非狀態動畫，反轉動畫與角度
         #if (($game_temp.animeturn  and not state and (@no_turn_flag == false)) || (@must_turn_flag == true)) ^ turn_again_flag
        if not state and sprite.turn_flag == true
             sprite.angle = (360 - cell_data[i, 4])
             sprite.mirror = (cell_data[i, 5] == 0)
           else
             sprite.angle = cell_data[i, 4]
             sprite.mirror = (cell_data[i, 5] == 1)
         end   
       #如果旋轉角度為360度就設為0度以免吃資源        
         if sprite.angle == 360
             sprite.angle = 0
          end
        # Skill effects remain visible after death; state loops and hidden targets keep fading.
        if !state && @battler && @battler.dead? && !@battler.hidden
          sprite.opacity = cell_data[i, 6]
        else
          sprite.opacity = cell_data[i, 6] * self.opacity / 255.0
        end
        sprite.blend_type = cell_data[i, 7]
      end
    end
    
  #--------------------------------------------------------------------------
  # ● 判断動畫圖像翻转
  #--------------------------------------------------------------------------
   def turn_animation?(animation)
      if @battler.is_a?(Game_Enemy)
        $game_temp.animeturn = true
      else
        $game_temp.animeturn = false
      end
      if $game_temp.can_animeturn_list.include?(animation.id) and $game_temp.animeturn == true ####当前动画在允许反转列表内且调用者为敌人
        no_turn_flag = false ####允许反转
      else
        if $game_temp.e_can_animeturn_list.include?(animation.id) and $game_temp.animeturn == false ####当前动画在敌人的允许反转列表内且调用者为玩家
          no_turn_flag = false ####允许反转
          $game_temp.animeturn = true
        else
          no_turn_flag = true ####禁止反转
        end ####
      end ####
      if $game_temp.must_animeturn_list.include?(animation.id) ####当前动画在必然反转列表内
        must_turn_flag = true
      else
        must_turn_flag = false
      end ####
      
      #####配合纵横版战斗切换的修改#####################################
         if $纵版战斗 and not $game_temp.animeuser.nil?
           if $game_temp.animeuser.is_a?(Game_Actor) and $game_temp.animeuser.index < ($game_party.actors.size/2)
             # 我方位于屏幕左侧的角色
             turn_again_flag = true
           else
             turn_again_flag = false 
             # 敌人攻击我方位于屏幕左侧的角色
             if $game_temp.animeuser.is_a?(Game_Enemy) and $game_temp.animeuser.current_action.target_index >= 0
               if $game_temp.animeuser.current_action.target_index < ($game_party.actors.size/2)
                 turn_again_flag = true
               end
             end
           end
         else
           turn_again_flag = false
         end
         #################################################
         
      if (($game_temp.animeturn and (no_turn_flag == false)) or (must_turn_flag == true)) ^ turn_again_flag
        return true
      else
        return false
      end
   end
 end
  
class Sprite
  attr_accessor :turn_flag
end