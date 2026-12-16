# (临时脚本)任何时候在地图上按F2就能呼出天赋测试界面
# 不要此功能时删除本脚本即可
# 再也不是临时的了，永久保留

# 在游戏目录下放入script.txt即可按F10运行其内写的测试脚本

module Screen  
 
 module_function
 
 def update_panel
    $game_panel.update unless $game_panel.nil?
 end
 
 def check_input
   #update_panel
     
  
     if Kboard.keyboard($R_Key_SNAPSHOT)
       Screen::print
     end
    if $scene.is_a?(Scene_Map)
     if $game_switches[1977] == true#MC系统
       if Kboard.keyb($R_Key_Z) == 1
         $game_map.caseplayerfrontblock
       elsif Kboard.keyb($R_Key_Q) == 1
         $game_map.caseplayerupleftblock  
       elsif Kboard.keyb($R_Key_E) == 1
         $game_map.caseplayeruprightblock  
       else  
         $digevent.digparameter = 80 if $digevent != nil
         $digevent = nil
         $diganimenum = 0
       end  
     end  
    end #scene 
      if $scene.is_a?(Scene_Battle)
        @dsec = (Graphics.frame_count / 40)
        if (@dsec % 5) == 1
          for enemy in $game_troop.enemies
            if enemy.screen_moves > 0
              enemy.screen_moves -= 1
            elsif enemy.screen_moves < 0
              enemy.screen_moves += 1
            end  
          end  
        end
        if $game_party.actors.include?($game_actors[7])#恋恋无意识行动
          if $game_actors[7].hp > 0 and $game_switches[514] == true and $game_actors[7].rtp == 0 and $game_variables[145] == 0
          
           if (@dsec % 3) == 1 
             if (rand(2)+rand(2)+rand(2)+rand(2)+rand(2)+rand(2)+rand(2)+rand(2)+rand(2)+rand(2)+rand(2)+rand(2))<2
              $game_variables[145] = rand(7)+1 
              $game_variables[146] = 1 
              $game_switches[514] = false
             end
           end
          end
        end
        
        
       if Kboard.keyboard($R_Key_F3)
         $game_settings.doublespeed_battle = !$game_settings.doublespeed_battle
         if $game_settings.doublespeed_battle
           $game_system.se_play($data_system.decision_se) 
           Graphics.frame_rate = NORMAL_FRAME_RATE*3 if $scene.is_a?(Scene_Battle)
           $game_settings.save_settings
           p "战斗加速已启用"
         else
           $game_system.se_play($data_system.cancel_se) 
           Graphics.frame_rate = NORMAL_FRAME_RATE if $scene.is_a?(Scene_Battle)
           $game_settings.save_settings
           p "战斗加速已关闭"
         end
       end
      end
     #######################
    # if Kboard.keyboard($R_Key_SPACE) and $scene.is_a?(Scene_Map) and $game_switches[1977]==true#重力
    #   p "Jump"
    # end
   #  if Kboard.keyboard($R_Key_T) and $scene.is_a?(Scene_Map)#队伍编成
   #   if $game_switches[978] == true
   # Audio.se_play("Audio/SE/s系统-确定-中-001", 100, 100)
   # $scene = Scene_Team.new($game_party.team_id,false,false)
   #   else
   # $game_system.se_play($data_system.buzzer_se)
   #   end  
   # end
   unless $scene.is_a?(Scene_Battle)
     if Kboard.keyboard($R_Key_H) and $scene.is_a?(Scene_Map)#扩展界面
       
       $scene=Scene_MoreFunction.new
       Audio.se_play("Audio/SE/s系统-确定-中-001", 100, 100)
     end 
     # 2012 06 15 暂停菜单切换
   end 
   #####################
#    if $scene.is_a?(Scene_Battle) and $DEBUG
#     if Kboard.keyboard($R_Key_P)
#      $scene.subscene=SubScene_BattlePause.new
#     end
#    end
    

  #end
 end

 
end

##阻隔所有输入，避免串键用
def block_input
  #Input.trigger?(Input::A)
  #Input.trigger?(Input::C)
  Input.trigger?(Input::B)
  #Input.trigger?(Input::X)
  #Input.trigger?(Input::Y)
  #Input.trigger?(Input::Z)
  #Input.trigger?(Input::L)
  #Input.trigger?(Input::R)
  Input.trigger?(Input::F5)
  Input.trigger?(Input::F6)
  Input.trigger?(Input::F7)
  Input.trigger?(Input::F8)
  Input.trigger?(Input::F9)
  Input.trigger?(Input::UP)
  Input.trigger?(Input::DOWN)
  Input.trigger?(Input::LEFT)
  Input.trigger?(Input::RIGHT)
  #Input.trigger?(Input::SPACE)
  #Input.trigger?(Input::SHIFT)
  #Input.trigger?(Input::CTRL)
  #Input.trigger?(Input::ALT)
  Kboard.clear
end