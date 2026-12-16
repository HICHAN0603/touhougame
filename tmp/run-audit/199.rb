# 基本上，这里的脚本要和★动画处理+动画预载同步

#==============================================================================
# ■ Sprite_Battler
#------------------------------------------------------------------------------
# 　バトラー表示用のスプライトです。Game_Battler クラスのインスタンスを監視し、
# スプライトの状態を自動的に変化させます。
#==============================================================================
class Sprite_State < RPG::Sprite
  attr_accessor :battler
  attr_accessor :available
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     viewport : 显示端口
  #     battler  : 战斗者 (Game_Battler)
  #--------------------------------------------------------------------------
  def initialize(viewport, battler)
    super(viewport)
    @available = false
    @battler = battler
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
      #unless $game_temp_data.is_animation_preloaded?(@_loop_animation.id)
      unless $game_temp_data && $game_temp_data.is_animation_preloaded?(@_loop_animation.id)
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
#        if !$scene.actor_command_window.active or $game_temp.freeze_flag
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
            if $game_temp.animeuser.current_action.skill_id != 0
              id = $game_temp.animeuser.current_action.skill_id
              if $data_skills[id].element_set.include?(ANIMATION_Y_CORRECTION_ELEMENT)
                skill_correction = true
              end
            end
            if $game_temp.animeuser.element_rate(ANIMATION_Y_CORRECTION_ELEMENT) == 200 or skill_correction == true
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
        #非全螢幕動畫的情況下(而且是戰鬥中)，動畫的Z軸等於作用對象的Z軸
          if position == 3 or not $game_temp.in_battle
            sprite.z = 2000
          else 
            sprite.z = self.battler.screen_z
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
     #     sprite.zoom_x *= self.zoom_x
     #     sprite.zoom_y *= self.zoom_y
     #   end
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
        sprite.opacity = cell_data[i, 6] * self.opacity / 255.0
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