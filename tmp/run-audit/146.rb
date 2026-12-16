#==============================================================================
# ■ Game_Battler (分割定义 2)
#------------------------------------------------------------------------------
# 　处理战斗者的类。这个类作为 Game_Actor 类与 Game_Enemy 类的
# 超级类来使用。
#==============================================================================

class Game_Battler
#--------------------------------------------------------------------------
  # ● 强制行动
  #--------------------------------------------------------------------------
  def force_action(kind = 0,basic = 0,skill_id = 0,target = -2,immediate = 1, force_scope = false)
    # 戦闘中でなければ無視
    unless $game_temp.in_battle
      return true
    end
    # ターン数が 0 なら無視
    if $game_temp.battle_turn == 0
      return true
    end
    # イテレータで処理 (便宜的なもので、複数になることはない)
    battler = self
      # バトラーが存在する場合
      if battler.exist?
        # アクションを設定
        battler.current_action.force_kind = kind 
        if battler.current_action.force_kind == 0 # 0为普通行动,1为技能
          battler.current_action.force_basic = basic # 0为攻击，1为防御，2为逃跑，3为无动作
          battler.set_xrxs19_special_scope(battler.equip_element_set)
         else
          battler.current_action.force_skill_id = skill_id # 否则使用技能并设定技能id
          battler.skill_can_use?(skill_id)
          battler.current_action.scope_force = $data_skills[skill_id].scope
        end
        # 行動対象を設定
        if target == -2 #最后敌人
          if battler.is_a?(Game_Enemy)
            battler.current_action.decide_last_target_for_enemy
          else
            battler.current_action.decide_last_target_for_actor
          end
        elsif target == -1 #随机敌人
          if battler.is_a?(Game_Enemy)
            battler.current_action.decide_random_target_for_enemy
          else
            battler.current_action.decide_random_target_for_actor
          end
        elsif target >= 0 #指定站位的敌人
          battler.current_action.target_index = target
        end
        # アクションが有効かつ [すぐに実行] の場合
        if battler.current_action.valid? and immediate == 1 #立刻执行
          # 強制対象のバトラーを設定
          #$game_temp.forcing_battler = battler
          # インデックスを進める
          #@index += 1
          battler.current_action.forcing = true
          battler.at += battler.maxat 
          battler.atp = 100 * battler.at / battler.maxat
          battler.current_action.script_forcing = true
          # 終了
          return false
        elsif battler.current_action.valid? and immediate == 0
          battler.current_action.forcing = true
          battler.current_action.script_forcing = true
        end
      end
    # 継続
    return true
  end
end
class Game_BattleAction
  #--------------------------------------------------------------------------
  # ● 定义实例变量
  #--------------------------------------------------------------------------
  attr_accessor :script_forcing 
  #--------------------------------------------------------------------------
  # ● 清除
  #--------------------------------------------------------------------------
  def forcing=(new_forcing)
    if new_forcing == false
      @script_forcing = false
      @forcing = false
    else
      @forcing = new_forcing
    end
  end
end
######################################################################