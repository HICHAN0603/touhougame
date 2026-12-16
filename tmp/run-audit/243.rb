# encoding: UTF-8
#==============================================================================
# ■ 魔理沙天赋定义：技能分类与可调整数值
# 星星按处理后的名称识别；镭射以指定ID为主，并兼容同名强化版本。
#==============================================================================
module Talent
  MARISA_STAR_NAMES = ["魔星「烈火星」","魔星「寒霜星」","魔星「极电星」",
    "魔符「星尘幻想」","恋风「星光台风」","「彗星」"]
  MARISA_BASIC_STAR_NAMES = MARISA_STAR_NAMES[0,3]
  MARISA_LASER_IDS = [5,7,13,17]
  MARISA_LASER_NAMES = ["魔符「银河」","恋符「非定向光线」","光符「地球光」",
    "「大十字」","魔十字「大十字」"]
  MARISA_TENGI_STATE = 26
  MARISA_COUNTER_SKILL = 16
  MARISA_COUNTER_RATE = 30
  MARISA_COMBO_CRITICAL_PENALTY = 8.0
  MARISA_MULT_TARGET_ELEMENT = 47

  module_function
  def 魔理沙星星技能?(skill)
    return skill && MARISA_STAR_NAMES.include?(skill.name.strip)
  end
  def 魔理沙三属性星星?(skill)
    return skill && MARISA_BASIC_STAR_NAMES.include?(skill.name.strip)
  end
  def 魔理沙镭射技能?(skill)
    return skill && (MARISA_LASER_IDS.include?(skill.id) || MARISA_LASER_NAMES.include?(skill.name.strip))
  end
  def 魔理沙彗星?(skill)
    return skill && skill.name.strip == "「彗星」"
  end
end
