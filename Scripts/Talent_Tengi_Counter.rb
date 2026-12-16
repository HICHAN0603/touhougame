# encoding: UTF-8
#==============================================================================
# ■ 奥尔特云反击扩展
# 本段追加在「|-RTAB 反击、格挡、致伤效果」末尾，使用原有反击队列和行动恢复。
# 16号技能由用户在数据库填写；此处不改技能内容，也不叠加受伤量反弹伤害。
#==============================================================================
module Talent
  module_function
  def 奥尔特云反击记录(target,attacker,item,skill)
    return unless 天赋已学习?(target,5) && target.state?(MARISA_TENGI_STATE)
    return if item == 2 || !attacker.is_a?(Game_Enemy)
    damage = target.damage[attacker]
    return unless damage.is_a?(Numeric) && damage > 0 && target.exist?
    return if target.rtp.to_f > 0 || target.counter_flag || attacker.counter_flag
    return if target.is_counter_penetrative(attacker,skill)
    target.counter_flag = true
    target.counter_target = [attacker,skill]
    target.counter_damage = 0
    target.counter_times = 0
    target.counter_animation_id = nil
    target.instance_variable_set(:@counter_rate,MARISA_COUNTER_RATE)
    target.instance_variable_set(:@counter_skill,MARISA_COUNTER_SKILL)
    target.instance_variable_set(:@counter_old_action,target.current_action.clone)
    target.instance_variable_set(:@counter_rt,[target.rt,target.rtp])
  end
end

class Game_Battler
  alias marisa_tengi_original_damage_effect damage_effect
  def damage_effect(attacker,item,skill)
    result = marisa_tengi_original_damage_effect(attacker,item,skill)
    Talent.奥尔特云反击记录(self,attacker,item,skill)
    return result
  end
end
