# encoding: UTF-8
#==============================================================================
# ■ 爱丽丝天赋：编号、状态、技能与战斗临时记录
# 使用独立的爱丽丝判断，避免同编号天赋误用魔理沙效果。
#==============================================================================
module Talent
  ALICE_ID = 2
  ALICE_WAR_SKILLS = [27,28,29,30,1032,1033]
  ALICE_GOLIATH = 257
  ALICE_SPEARS = 258
  ALICE_MARK = 259
  ALICE_LOW_HP = 504
  ALICE_FOLLOWUP = 1033

  module_function
  def 爱丽丝天赋?(actor,id)
    return actor.is_a?(Game_Actor) && actor.id == ALICE_ID && actor.talent_lv(id)>0
  end

  def 爱丽丝战斗中?
    return $game_temp && $game_temp.in_battle && $scene.is_a?(Scene_Battle)
  end

  def 爱丽丝千枪层数(actor)
    return 0 unless 爱丽丝天赋?(actor,10) && actor.state?(ALICE_SPEARS)
    return [[actor.states_turn[ALICE_SPEARS].to_i,1].max,5].min
  end

  def 爱丽丝行动记录(actor)
    return nil unless actor.is_a?(Game_Actor) && actor.id == ALICE_ID
    actor.alice_talent_action ||= {
      :critical => false, :kill => false, :had_spears => actor.state?(ALICE_SPEARS),
      :sub_turn => actor.is_sub_turn?}
    return actor.alice_talent_action
  end

  def 爱丽丝状态同步(actor)
    return unless actor.is_a?(Game_Actor) && actor.id == ALICE_ID
    if 爱丽丝天赋?(actor,3)
      actor.add_state(ALICE_GOLIATH,true,-3) unless actor.state?(ALICE_GOLIATH) && actor.states_turn[ALICE_GOLIATH]==-3
    elsif actor.state?(ALICE_GOLIATH)
      actor.remove_state(ALICE_GOLIATH,true)
    end
    actor.remove_state(ALICE_SPEARS,true) if !爱丽丝天赋?(actor,10) && actor.state?(ALICE_SPEARS)
    actor.remove_state(ALICE_LOW_HP,true) if !爱丽丝天赋?(actor,12) && actor.state?(ALICE_LOW_HP)
    # 修改最大MP／HP的天赋撤销时只截断超额，不利用刷新补满资源。
    actor.instance_variable_set(:@hp,[actor.hp,actor.maxhp].min)
    actor.instance_variable_set(:@sp,[actor.sp,actor.maxsp].min)
  end

  # 参考东方年代记热血斗志：低血线强制保留，回血越线后按数据库倒计时。
  def 爱丽丝热血修正(actor)
    return unless 爱丽丝战斗中? && 爱丽丝天赋?(actor,12)
    if actor.hp<=0
      actor.remove_state(ALICE_LOW_HP,true) if actor.state?(ALICE_LOW_HP)
    elsif actor.hp<=actor.maxhp*0.30
      actor.add_state(ALICE_LOW_HP,true,-3) unless actor.state?(ALICE_LOW_HP) && actor.states_turn[ALICE_LOW_HP]==-3
    elsif actor.state?(ALICE_LOW_HP) && actor.states_turn[ALICE_LOW_HP].to_i<0
      actor.states_turn[ALICE_LOW_HP]=$data_states[ALICE_LOW_HP].hold_turn
    end
  end

  def 爱丽丝死亡记录(actor,old_hp)
    return unless 爱丽丝战斗中? && 爱丽丝天赋?(actor,12)
    return unless old_hp>0 && actor.hp<=0
    # 先占用本场次数，再等待安全的结算位置发放，防止HP回调重入。
    unless $scene.alice_death_reward_used
      $scene.alice_death_reward_used=true
      $scene.alice_death_reward_pending=true
    end
  end
end

class Game_Battler
  attr_accessor :alice_talent_action
end
