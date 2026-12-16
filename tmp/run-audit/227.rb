#==============================================================================
# ■ Game_Party 阵型战斗扩展
#==============================================================================

class Game_Party
  #--------------------------------------------------------------------------
  # ● 战斗开始时附加阵法状态
  #--------------------------------------------------------------------------
  def apply_formation_states_in_battle
    id = $game_variables[FORMATION_VARIABLE_ID] || 0
    data = get_formation_data(id)
    return if data.nil? || data[3].nil?  # 自由阵跳过
    
    state_id = data[4]
    if state_id != nil
      for actor in $game_party.actors
        actor.add_state(state_id, true, -4)  # -4 = 战斗结束清除
      end
    end
  end
end