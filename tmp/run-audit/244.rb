# encoding: UTF-8
#==============================================================================
# ■ 魔理沙天赋实现：能力、威力、命中、穿透、暴击、咏唱与消耗
# 参考东方年代记的Talent模块接口；只在使用者为1号角色且对应天赋已学习时生效。
#==============================================================================
module Talent
  module_function
  def 天赋基础能力修正(user,ability,value)
    return value unless user.can_use_talent?
    rate = 1.0
    rate *= 1.10 if ability == "agi" && 天赋已学习?(user,1)
    rate *= 1.10 if ability == "int" && 天赋已学习?(user,10)
    if ["agi","dex"].include?(ability) && 天赋已学习?(user,5) && user.state?(MARISA_TENGI_STATE)
      rate *= 1.15
    end
    # 沿用当前工程能力值999上限，不因天赋包装而意外突破上限。
    return [(value*rate).to_i,999].min
  end

  def 天赋基础威力修正(user,skill,value)
    value += 100 if 天赋已学习?(user,6) && 魔理沙彗星?(skill)
    value *= 1.25 if 天赋已学习?(user,2) && 魔理沙星星技能?(skill)
    return value.to_i
  end

  def 天赋命中率修正(user,target,skill,value)
    # 开放宇宙已改为直接修正技能数据库hit，不再给最终命中重复加10。
    return value
  end

  def 天赋防御力修正(user,target)
    # 开放宇宙已改为直接修正技能数据库mdef_f，不再降低目标魔防。
    return [target.pdef,target.mdef]
  end

  def 天赋宣言速度修正(user,skill_id,rtp)
    return rtp unless user.can_use_talent?
    return rtp unless 天赋已学习?(user,4) && 魔理沙星星技能?($data_skills[skill_id])
    return rtp*0.5
  end

  def 天赋伤害修正(user,target,skill,damage)
    return damage unless damage.is_a?(Numeric) && damage > 0 && user.can_use_talent?
    rate = 1.0
    elements = skill ? skill.element_set : user.element_set
    rate *= 1.20 if 天赋已学习?(user,7) && elements.include?(14)
    rate *= 1.20 if 天赋已学习?(user,14) && 魔理沙镭射技能?(skill)
    return (damage*rate).round
  end
end

class Game_Battler
  alias marisa_talent_agi agi
  def agi
    return Talent.天赋基础能力修正(self,"agi",marisa_talent_agi)
  end
  alias marisa_talent_dex dex
  def dex
    return Talent.天赋基础能力修正(self,"dex",marisa_talent_dex)
  end
  alias marisa_talent_int int
  def int
    return Talent.天赋基础能力修正(self,"int",marisa_talent_int)
  end

  alias marisa_talent_base_critical_rate base_critical_rate
  def base_critical_rate(user=self)
    result = marisa_talent_base_critical_rate(user)
    if Talent.天赋已学习?(user,6) && user.marisa_combo_count.to_i > 0
      # 与参考工程相同：只扣灵巧贡献，归零后仍保留基础暴击率。
      floor = BASE_CRITICAL_RATE
      floor += FRIEND_CRITICAL_BONUS unless PLAYER_SET.include?(user.id)
      result = [result-floor-user.marisa_combo_count*Talent::MARISA_COMBO_CRITICAL_PENALTY,0].max+floor
    end
    result += 5 if Talent.天赋已学习?(user,13)
    return result
  end

  alias marisa_talent_power_bonus get_power_bonus
  def get_power_bonus(user=self)
    return marisa_talent_power_bonus(user)+(Talent.天赋已学习?(user,13) ? 0.2 : 0)
  end

  alias marisa_talent_skill_elements skill_element_set
  def skill_element_set(skill)
    elements = marisa_talent_skill_elements(skill)
    if Talent.天赋已学习?(self,3) && Talent.魔理沙三属性星星?(skill)
      elements = elements.dup
      elements << Talent::MARISA_MULT_TARGET_ELEMENT unless elements.include?(Talent::MARISA_MULT_TARGET_ELEMENT)
    end
    return elements
  end

  alias marisa_talent_prerequisite prerequisite
  def prerequisite(skill_id)
    result = marisa_talent_prerequisite(skill_id)
    if self.can_use_talent? && Talent.魔理沙彗星?($data_skills[skill_id]) &&
        (Talent.天赋已学习?(self,4) || self.marisa_combo_active)
      return false if result == false
      # 只豁免冷却壹～陆，不绕过封技、MP、目标、道具等其他限制。
      return result.reject {|entry| (59..64).include?(entry[0]) && entry[1].nil?}
    end
    return result
  end
end

# 超究极火花不再无条件耗尽MP；学习8号后按当前使用者动态启用。
SPEND_ALL_SP_SKILL.delete(14)
module RPG
  class Skill
    alias marisa_talent_power power
    def power(user)
      return Talent.天赋基础威力修正(user,self,marisa_talent_power(user))
    end
    alias marisa_talent_sp_cost sp_cost
    def sp_cost(user,record_as_last=true)
      value = marisa_talent_sp_cost(user,false)
      value = [value,user.sp].max if self.id == 14 && Talent.天赋已学习?(user,8)
      @last_sp_cost = value if record_as_last
      return value
    end
  end
end
