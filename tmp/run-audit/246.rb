# encoding: UTF-8
#==============================================================================
# ■ 魔理沙天赋实现：一次行动记录、射击回声与彗星暴击连动
# 连动按“整次行动是否有暴击”判定，不按动画伤害段分别追加。
# 每次追加正常耗MP；只降低暴击率，不降低暴击倍率；原目标死亡即停止。
#==============================================================================
class Game_Battler
  attr_accessor :marisa_action, :marisa_combo_count, :marisa_combo_active
  attr_accessor :marisa_combo_pending, :marisa_combo_target

  alias marisa_talent_record_skill_effect skill_effect
  def skill_effect(user,skill)
    result = marisa_talent_record_skill_effect(user,skill)
    if Talent.天赋已学习?(user,6) && Talent.魔理沙彗星?(skill) && user.marisa_action &&
        self.damage[user].is_a?(Numeric) && self.damage[user] > 0 && self.critical[user]
      user.marisa_action["critical"] = true
    end
    return result
  end
end

module Talent
  module_function
  def 彗星连动清理(actor)
    actor.marisa_combo_count = 0
    actor.marisa_combo_active = false
    actor.marisa_combo_pending = false
    actor.marisa_combo_target = nil
  end

  def 天赋战斗开始初始化
    $game_party.actors.each do |actor|
      actor.marisa_action = nil
      彗星连动清理(actor)
    end
  end

  def 天赋战斗解除处理
    天赋战斗开始初始化
  end

  def 天赋角色行动后处理(actor,record,scene)
    return unless record && actor.can_use_talent?
    skill = $data_skills[record["skill_id"]]
    if 天赋已学习?(actor,12) && 魔理沙镭射技能?(skill)
      # 只在整次技能完成后返还一次，以本次实际扣除的MP为基数。
      actor.sp += (record["cost"]*0.20).round
      scene.status_refresh(actor)
    end
    unless 天赋已学习?(actor,6) && 魔理沙彗星?(skill) && record["critical"]
      彗星连动清理(actor)
      return
    end
    target = record["target"]
    unless actor.exist? && actor.movable? && target && target.exist? && target.hp > 0
      彗星连动清理(actor)
      return
    end
    index = $game_troop.enemies.index(target)
    if index.nil?
      彗星连动清理(actor)
      return
    end
    actor.marisa_combo_active = true
    unless actor.sp >= skill.sp_cost(actor,false) && actor.skill_can_use?(skill.id)
      彗星连动清理(actor)
      return
    end
    actor.marisa_combo_count = actor.marisa_combo_count.to_i+1
    actor.marisa_combo_pending = true
    actor.marisa_combo_target = target
    actor.force_action(1,0,skill.id,index,1)
    彗星连动清理(actor) unless actor.current_action.forcing
  end
end

class Scene_Battle
  alias marisa_talent_atb_setup atb_setup
  def atb_setup
    Talent.天赋战斗开始初始化
    marisa_talent_atb_setup
  end

  alias marisa_talent_skill_preparation make_skill_action_preparation
  def make_skill_action_preparation(battler)
    return marisa_talent_skill_preparation(battler) unless battler.can_use_talent?
    skill = $data_skills[battler.current_action.skill_id]
    if battler.marisa_combo_pending && Talent.魔理沙彗星?(skill)
      target = battler.marisa_combo_target
      unless target && target.exist? && target.hp > 0 && battler.movable? &&
          battler.sp >= skill.sp_cost(battler,false) && battler.skill_can_use?(skill.id)
        Talent.彗星连动清理(battler)
        battler.marisa_action = nil
        battler.phase = 6
        return false
      end
      battler.marisa_combo_pending = false
    else
      Talent.彗星连动清理(battler)
    end
    battler.marisa_action = nil
    before_sp = battler.sp
    result = marisa_talent_skill_preparation(battler)
    if result
      battler.marisa_action = {"skill_id"=>skill.id,"cost"=>[before_sp-battler.sp,0].max,
        "critical"=>false,"target"=>battler.target[0]}
    else
      Talent.彗星连动清理(battler)
    end
    return result
  end

  alias marisa_talent_action_end update_phase4_step6
  def update_phase4_step6(battler)
    record = battler.marisa_action
    battler.marisa_action = nil
    # 先完成原引擎的状态、反击、公共事件和AT结算，再调度后续彗星。
    marisa_talent_action_end(battler)
    Talent.天赋角色行动后处理(battler,record,self)
  end

  alias marisa_talent_battle_end battle_end
  def battle_end(result)
    Talent.天赋战斗解除处理
    marisa_talent_battle_end(result)
  end
end
