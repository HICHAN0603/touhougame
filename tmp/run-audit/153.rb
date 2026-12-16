# 固定范围技能提示
# 请放在RTAB-技能详细脚本之后并和群体指针配合使用
# Zunk 2010 05 01

# 增加普攻的提示
# 请放在RTAB战斗特效 Ver 1.03和★RTAB统一CP之后
# 2010 07 03

# 记录上次使用的技能 2012 06 15


#==============================================================================
# ■ Scene_Battle (分割定义 3)
#------------------------------------------------------------------------------
# 　处理战斗画面的类。
#==============================================================================

class Scene_Battle
  
  #--------------------------------------------------------------------------
  # ● 刷新画面 (角色命令回合)
  #--------------------------------------------------------------------------
  # Cancel invalid input once, without shifting another actor's queue entry.
  def cancel_invalid_actor_input
    actor = @active_actor
    return false if actor && actor.hp > 0 && actor.inputable?
    if @arrows_set
      @arrows_set.dispose
      @arrows_set = nil
    end
    # Plural selection may already have disposed the single-target cursor.
    [:@enemy_arrow, :@actor_arrow].each do |key|
      arrow = instance_variable_get(key)
      instance_variable_set(key, nil) if arrow && arrow.disposed?
    end
    end_enemy_select if @enemy_arrow
    end_actor_select if @actor_arrow
    end_skill_select if @skill_window
    end_item_select if @item_window
    @actor_command_window.active = false
    @actor_command_window.visible = false
    @help_window.visible = false if @help_window
    @battle_item_help_window.visible = false if @battle_item_help_window
    actor.blink = false if actor
    actor.current_action.clear if actor
    @command.delete(actor) if @command && actor
    @command_a = false
    @active_actor = nil
    @selected_enemy = nil
    @selected_actor = nil
    @enemy_select_camera_target = nil
    @cp_meters.refresh(nil, true) if @cp_meters
    if @spriteset && ['command', 'select'].include?(@camera)
      @spriteset.screen_target(0, 0, 1.0)
      @camera = nil
    end
    $game_temp.battle_main_phase = true
    return true
  end

  def update_phase3
    return if cancel_invalid_actor_input
    #全体技能范围提示
    if @arrows_set != nil
      update_phase3_plural_select
    # 敌人光标有效的情况下
    elsif @enemy_arrow != nil
      update_phase3_enemy_select
    # 角色光标有效的情况下
    elsif @actor_arrow != nil
      update_phase3_actor_select
    # 特技窗口有效的情况下
    elsif @skill_window != nil
      update_phase3_skill_select
    # 物品窗口有效的情况下
    elsif @item_window != nil
      update_phase3_item_select
    # 角色指令窗口有效的情况下
    elsif @actor_command_window.active
      update_phase3_basic_command
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 全体技能范围提示
  #--------------------------------------------------------------------------
  def start_plural_select(scope)
      @arrows_set.dispose if @arrows_set != nil
      @arrows_set = Arrows_Set.new
      
      # 关联帮助窗口
      @help_window.visible = false
  #    @actor_arrow.help_window = @help_window
  #    @actor_arrow.help_window.z = 9999
      # 无效化角色指令窗口
      @actor_command_window.active = false
      @actor_command_window.visible = false
     
      # 効果範囲で分岐
      battler = @active_actor
      case scope
      when 1  # 敵単体
        index = battler.current_action.target_index
        @arrows_set.add($game_troop.smooth_target_enemy(index),@spriteset.viewport2)
      when 2  # 敵全体
        for enemy in $game_troop.enemies
          if enemy.exist?
            @arrows_set.add(enemy,@spriteset.viewport2)
          end
        end
        @arrows_set.add(battler,@spriteset.viewport2) if battler.current_action.self_inclusion 
      when 3  # 味方単体
        index = battler.current_action.target_index
        @arrows_set.add($game_party.smooth_target_actor(index),@spriteset.viewport2)
      when 4  # 味方全体
        for actor in $game_party.actors
          if actor.exist?
             @arrows_set.add(actor,@spriteset.viewport2)
          end
        end
        @arrows_set.delete(battler) if battler.current_action.self_exclusion
      when 5  # 味方単体 (HP 0) 
        index = battler.current_action.target_index
        actor = $game_party.actors[index]
        if actor != nil # and actor.hp0? 复活
          @arrows_set.add(actor,@spriteset.viewport2)
        end
      when 6  # 味方全体 (HP 0) 
        for actor in $game_party.actors
          if actor != nil # and actor.hp0? 复活
            if !actor.hidden
              @arrows_set.add(actor,@spriteset.viewport2)
            end
          end
        end
      when 7  # 使用者
        @arrows_set.add(battler,@spriteset.viewport2)
      when 8  # 全域化
        for enemy in $game_troop.enemies
          if enemy.exist?
            @arrows_set.add(enemy,@spriteset.viewport2)
          end
        end
      for actor in $game_party.actors
          if actor.exist?
            @arrows_set.add(actor,@spriteset.viewport2)
          end
        end
        @arrows_set.delete(battler) if battler.current_action.self_exclusion
     when 9  # 敌方随机     
        if battler.current_action.self_inclusion
          @arrows_set.add(battler,@spriteset.viewport2)
          @arrows_set.lock(battler)
        end
        @arrows_set.random_flag = true
        for enemy in $game_troop.enemies
          if enemy.exist?
            @arrows_set.add(enemy,@spriteset.viewport2)
          end
        end
        
      when 10  # 己方随机
        @arrows_set.random_flag = true
        for actor in $game_party.actors
          if actor.exist?
            @arrows_set.add(actor,@spriteset.viewport2)
          end
        end       
        @arrows_set.delete(battler) if battler.current_action.self_exclusion 
        when 11 #对象随机
        @arrows_set.random_flag = true
        for enemy in $game_troop.enemies
          if enemy.exist?
            @arrows_set.add(enemy,@spriteset.viewport2)
          end
        end
        for actor in $game_party.actors
          if actor.exist?
            @arrows_set.add(actor,@spriteset.viewport2)
          end
        end
        @arrows_set.delete(battler) if battler.current_action.self_exclusion 
      end
    end
    
  def update_phase3_plural_select      
    @arrows_set.update
    # B ボタンが押された場合
    if Input.trigger?(Input::B)
      # キャンセル SE を演奏
      $game_system.se_play($data_system.cancel_se)
      @arrows_set.dispose unless @arrows_set.nil?
      @arrows_set = nil
      unless @enemy_arrow == nil
        @enemy_arrow = nil if @enemy_arrow.disposed?
        end_enemy_select
      end
     return
    end
    # C ボタンが押された場合
    if Input.trigger?(Input::C)
      # 決定 SE を演奏
      $game_system.se_play($data_system.decision_se)
      # アクションを設定
      # スキルウィンドウ表示中の場合
      if @skill_window != nil
        # アクションを再設定
        @active_actor.current_action.kind = 1
        # スキルの選択を終了
        end_skill_select
      #end
      # アイテムウィンドウ表示中の場合
      elsif @item_window != nil
        # アクションを再設定
        @active_actor.current_action.kind = 2
        # アイテムの選択を終了
        end_item_select
      #end
      else 
        @active_actor.current_action.kind = 0
        @active_actor.current_action.basic = 0
        end_enemy_select
      end
      # エネミーの選択を終了
      @arrows_set.dispose
      @arrows_set = nil
      # 次のアクターのコマンド入力へ
      phase3_next_actor
      return
    end
  end

  
#--------------------------------------------------------------------------
# ● 刷新画面 (角色命令回合 : 选择特技)
#--------------------------------------------------------------------------
def update_phase3_skill_select
    # コマンド選択中に行動不能になった場合
    unless @active_actor.inputable?
      @active_actor.current_action.clear
      command_delete
      # 次のアクターのコマンド入力へ
      phase3_next_actor
      return
    end
    @help_window.visible = true#false####隐藏显示敌人名称的帮助窗口★★★★★★★★★★★★★★★★★★★★★★★★★★★★
    # 设置特技窗口为可视状态 スキルウィンドウを可視状態にする
    unless @skill_window.visible
      @skill_window.visible = true
      @skill_window.update
    end
    
#==============================到此一游=======================================    
    # 刷新特技窗口 スキルウィンドウを更新
    #  @skill_window.update
    if Input.repeat?(Input::UP) or  Input.repeat?(Input::DOWN) or Input.repeat?(Input::L) or  Input.repeat?(Input::R) or Input.repeat?(Input::RIGHT) or Input.repeat?(Input::LEFT)
      @skill_window.update
    end
#=============================================================================

        
  #  if @skill_window.is_a?(Window_CompositeSkill)
#     @skill_window.status_window.update
  #    if Input.trigger?(Input::A) or Input.trigger?(Input::B)
  #      temp = @alter_skill_window
  #      @alter_skill_window = @skill_window
  #      @skill_window = temp
  #      @alter_skill_window.visible = false
  #      @skill_window.visible = true
   #     #@skill_window.index = 0
   #     @skill_window.update_help
    #    @alter_skill_window.status_window.visible = false
    #    @skill_window.help_window.actor = @active_actor
    #    @skill_window.update
    #    return
    #  end     
    #  return
    #else
    #  if $game_switches[COMPOSITE_SKILL_SWITCH] == true
    #    if Input.trigger?(Input::A)
    #      temp = @alter_skill_window
    #      @alter_skill_window = @skill_window
    #      @skill_window = temp
    #      @alter_skill_window.visible = false
    #      @skill_window.visible = true
   #       #@skill_window.index = 0
   #       @skill_window.status_window.visible = true
   #       @skill_window.update_help
   #       @skill_window.update
   #       return
   #     end
   #   end
   # end
     
    # B ボタンが押された場合
    if Input.trigger?(Input::B)
      # キャンセル SE を演奏
      $game_system.se_play($data_system.cancel_se)
      # スキルの選択を終了
      end_skill_select
      return
    end
    # C ボタンが押された場合
    if Input.trigger?(Input::C)
      # スキルウィンドウで現在選択されているデータを取得
      @skill = @skill_window.skill
      # 使用できない場合
      if @skill == nil or not @active_actor.skill_can_use?(@skill.id)
        # ブザー SE を演奏
        $game_system.se_play($data_system.buzzer_se)
        return
      end
      
      ###################################
      ### 不朽的蓬莱人天赋设定
#      @skill.scope = Talent.不朽的蓬莱人作用范围改变(@active_actor,@skill,@skill.scope)
      ################################### 
      
      if @skill.scope == 1 or @skill.scope == 2
        if victory?
          # ブザー SE を演奏
          $game_system.se_play($data_system.buzzer_se)
          return
        end
      end        
      # 決定 SE を演奏
      $game_system.se_play($data_system.decision_se)
      # アクションを設定
      @active_actor.current_action.skill_id = @skill.id
      @active_actor.last_use_skill_index = @skill_window.index
      # スキルウィンドウを不可視状態にする
      @skill_window.visible = false
      @skill_window.help_window.visible=false#隐藏技能信息窗口★★★★★★★#########
      # 効果範囲が敵単体の場合
      if @skill.scope == 1
        # エネミーの選択を開始
        start_enemy_select
      # 効果範囲が味方単体の場合
      elsif @skill.scope == 3 or @skill.scope == 5
        # アクターの選択を開始
        start_actor_select
      # 効果範囲が単体ではない場合
      else
        # アクションを設定
        start_plural_select(@skill.scope)
      end
      return
    end
  end
  #--------------------------------------------------------------------------
  # ● フレーム更新 (アクターコマンドフェーズ : アイテム選択)
  #--------------------------------------------------------------------------
  def update_phase3_item_select
    # コマンド選択中に行動不能になった場合
    unless @active_actor.inputable?
      @active_actor.current_action.clear
      command_delete
      # 次のアクターのコマンド入力へ
      phase3_next_actor
      return
    end
    # アイテムウィンドウを可視状態にする
    @item_window.visible = true
    if @item_window.active
      # アイテムウィンドウを更新
      @item_window.update
      # B ボタンが押された場合
      if Input.trigger?(Input::B)
        # キャンセル SE を演奏
        $game_system.se_play($data_system.cancel_se)
      #  @item_command_window.active = true
      #  @item_command_window.visible = true
        @item_window.active = false
        @item_window.help_window.visible = false
        return
      end
      # C ボタンが押された場合
      if Input.trigger?(Input::C)
        # アイテムウィンドウで現在選択されているデータを取得
        @item = @item_window.item
        # 使用できない場合
        if @item.nil?
          $game_system.se_play($data_system.buzzer_se)
          return
        end
        unless $game_party.item_can_use?(@item.id)
          # ブザー SE を演奏
          $game_system.se_play($data_system.buzzer_se)
          return
        end
        if @item.scope == 1 or @item.scope == 2
          if victory?
            # ブザー SE を演奏
            $game_system.se_play($data_system.buzzer_se)
            return
          end
        end
        # 決定 SE を演奏
        $game_system.se_play($data_system.decision_se)
        # アクションを設定
        @active_actor.current_action.item_id = @item.id
        # アイテムウィンドウを不可視状態にする
        @item_window.visible = false
        # 効果範囲が敵単体の場合
        if @item.scope == 1
          # エネミーの選択を開始
          start_enemy_select
        # 効果範囲が味方単体の場合
        elsif @item.scope == 3 or @item.scope == 5
          # アクターの選択を開始
          start_actor_select
        # 効果範囲が単体ではない場合
        else        
          # アイテムの選択を終了
          start_plural_select(@item.scope)      
        end
        return
      end
    else
#      @item_command_window.update
      # B ボタンが押された場合
      if Input.trigger?(Input::B)
        # キャンセル SE を演奏
        $game_system.se_play($data_system.cancel_se)
        # アイテムの選択を終了
        end_item_select
        return
      end
      # C ボタンが押された場合
      if Input.trigger?(Input::C)
        $game_system.se_play($data_system.decision_se)
       # @item_command_window.active = false
      #  @item_command_window.visible = false
        @item_window.active = true
        return
      end
    end
  end  
  
  #--------------------------------------------------------------------------
# ● フレーム更新 (アクターコマンドフェーズ : エネミー選択)
#(武器范围定义必须)
#--------------------------------------------------------------------------
  def update_phase3_enemy_select
    # コマンド選択中に行動不能になった場合
    unless @active_actor.inputable?
      # カメラを元に戻す
      if @camera == "select"
        @spriteset.screen_target(0, 0, 1)
      end
      @active_actor.current_action.clear
      command_delete
      # 次のアクターのコマンド入力へ
      phase3_next_actor
      return
    end
    
    if @active_actor.current_action.skill_id != 0 and @skill_window != nil
      @active_actor.set_xrxs19_special_scope(@active_actor.skill_element_set(@skill)) if @skill_window != nil
    elsif @active_actor.current_action.item_id != 0 and @item_window != nil
      @active_actor.set_xrxs19_special_scope(@item.element_set)
    else  
      @active_actor.set_xrxs19_special_scope(@active_actor.equip_element_set)
    end
    
  case @active_actor.current_action.scope_force 
  when 2,4,6,7,8,9,10,11
        # アクションを設定
        #@active_actor.current_action.kind = 0
        #@active_actor.current_action.basic = 0
        # スキルの選択を終了
        $scene.cp_meters.refresh(nil,false)
        @enemy_arrow.dispose unless @enemy_arrow.nil? or @enemy_arrow.disposed?
        #@enemy_arrow = nil
        start_plural_select(@active_actor.current_action.scope_force)
        #end_enemy_select
        # 次のアクターのコマンド入力へ
        #phase3_next_actor
        #return
  when 3
    @actor_arrow.help_window = @help_window if @actor_arrow.help_window.nil?
        # アクターアローを更新
    #$scene.cp_meters.battler_sprite(@actor_arrow.actor).z = XRXS65A::Z+1 ####
    #$scene.cp_meters.battler_sprite(@actor_arrow.actor).y = (XRXS65A::CHA==true)?(XRXS65A::Y+32):(XRXS65A::Y)####
    #$scene.cp_meters.refresh(nil,false)    
    if Input.repeat?(Input::RIGHT) or Input.repeat?(Input::LEFT)
      @actor_arrow.update
    end
    # B ボタンが押された場合
    if Input.trigger?(Input::B)
      # キャンセル SE を演奏
      $game_system.se_play($data_system.cancel_se)
      # アクターの選択を終了
      end_enemy_select
      unless @selected_actor.nil?
        $scene.cp_meters.battler_sprite(@selected_actor).z = XRXS65A::Z+1 ####
        $scene.cp_meters.battler_sprite(@selected_actor).y = (XRXS65A::CHA==true)?(XRXS65A::Y+32):(XRXS65A::Y)####
        @selected_actor = nil
      end  
      return
    end
    # C ボタンが押された場合
    if Input.trigger?(Input::C)
    # 決定 SE を演奏
      $game_system.se_play($data_system.decision_se)
      # アクションを設定
      @active_actor.current_action.kind = 0
      @active_actor.current_action.basic = 0
      @active_actor.current_action.target_index = @actor_arrow.index
      # アクターの選択を終了
      end_enemy_select
      # 次のアクターのコマンド入力へ
      phase3_next_actor
      unless @selected_actor.nil?
        $scene.cp_meters.battler_sprite(@selected_actor).z = XRXS65A::Z+1 ####
        $scene.cp_meters.battler_sprite(@selected_actor).y = (XRXS65A::CHA==true)?(XRXS65A::Y+32):(XRXS65A::Y)####
        @selected_actor = nil
      end   
    end 
    
    if @selected_actor != @actor_arrow.actor
      $scene.cp_meters.refresh(nil,false)
      #@actor_arrow.update_help
      unless @selected_actor.nil?
        $scene.cp_meters.battler_sprite(@selected_actor).z = XRXS65A::Z+1 ####
        $scene.cp_meters.battler_sprite(@selected_actor).y = (XRXS65A::CHA==true)?(XRXS65A::Y+32):(XRXS65A::Y)####
      end     
      $scene.cp_meters.battler_sprite(@actor_arrow.actor).z = XRXS65A::Z+2 ###
      $scene.cp_meters.battler_sprite(@actor_arrow.actor).y = (XRXS65A::CHA)?(XRXS65A::Y+24):(XRXS65A::Y-8)
      $scene.cp_meters.battler_sprite(@actor_arrow.actor).color = COLOR_RED ####
      @selected_actor = @actor_arrow.actor
    end

  else
    @enemy_arrow.help_window = @help_window if @enemy_arrow.help_window.nil?
    # エネミーアローを更新
    #$scene.cp_meters.battler_sprite(@enemy_arrow.enemy).z = XRXS65A::Z+1 ####
    #$scene.cp_meters.battler_sprite(@enemy_arrow.enemy).y = (XRXS65A::CHA==true)?(XRXS65A::Y+32):(XRXS65A::Y)####
    #$scene.cp_meters.refresh(nil,false)
    if Input.repeat?(Input::RIGHT) or Input.repeat?(Input::LEFT)
      @enemy_arrow.update
    end
    # B ボタンが押された場合
    if Input.trigger?(Input::B)
      # キャンセル SE を演奏
      $game_system.se_play($data_system.cancel_se)
      end_enemy_select
      unless @selected_enemy.nil?
        $scene.cp_meters.battler_sprite(@selected_enemy).z = XRXS65A::Z+1 ####
        $scene.cp_meters.battler_sprite(@selected_enemy).y = (XRXS65A::CHA==true)?(XRXS65A::Y+32):(XRXS65A::Y)####
        @selected_enemy = nil
      end   
     return
    end
    # C ボタンが押された場合
    if Input.trigger?(Input::C)
      # 決定 SE を演奏
      $game_system.se_play($data_system.decision_se)
      # アクションを設定
      @active_actor.current_action.kind = 0
      @active_actor.current_action.basic = 0
      @active_actor.current_action.target_index = @enemy_arrow.index
      # スキルウィンドウ表示中の場合
      if @skill_window != nil
        # アクションを再設定
        @active_actor.current_action.kind = 1
        # スキルの選択を終了
        end_skill_select
      end
      # アイテムウィンドウ表示中の場合
      if @item_window != nil
        # アクションを再設定
        @active_actor.current_action.kind = 2
        # アイテムの選択を終了
        end_item_select
      end
      # エネミーの選択を終了
      end_enemy_select
      # 次のアクターのコマンド入力へ
      phase3_next_actor
      unless @selected_enemy.nil?
        $scene.cp_meters.battler_sprite(@selected_enemy).z = XRXS65A::Z+1 ####
        $scene.cp_meters.battler_sprite(@selected_enemy).y = (XRXS65A::CHA==true)?(XRXS65A::Y+32):(XRXS65A::Y)####
        @selected_enemy = nil
      end    
      return
    end
    
    if @selected_enemy != @enemy_arrow.enemy
      $scene.cp_meters.refresh(nil,false)
      #@enemy_arrow.update_help
      unless @selected_enemy.nil?
        $scene.cp_meters.battler_sprite(@selected_enemy).z = XRXS65A::Z+1 ####
        $scene.cp_meters.battler_sprite(@selected_enemy).y = (XRXS65A::CHA==true)?(XRXS65A::Y+32):(XRXS65A::Y)####
      end      
      $scene.cp_meters.battler_sprite(@enemy_arrow.enemy).z = XRXS65A::Z+2 ####
      $scene.cp_meters.battler_sprite(@enemy_arrow.enemy).y = (XRXS65A::CHA)?(XRXS65A::Y+24):(XRXS65A::Y-8)####
      $scene.cp_meters.battler_sprite(@enemy_arrow.enemy).color = COLOR_RED ####
      @selected_enemy = @enemy_arrow.enemy
    end    
  end
end

end
       

#==============================================================================
# ■ Game_Battler (分割定义 1)
#------------------------------------------------------------------------------
# 　处理战斗者的类。这个类作为 Game_Actor 类与 Game_Enemy 类的
# 超级类来使用。
#==============================================================================

class Game_Battler
  #--------------------------------------------------------------------------
  # ● 定义实例变量
  #--------------------------------------------------------------------------
  attr_accessor :last_use_skill_index
end