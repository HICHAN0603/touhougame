# encoding: UTF-8
#==============================================================================
# ■ 天赋系统：角色记录、点数、前置条件与学习管理 / RGSS1
# 放在Scene_Talent后面。数据保存在角色对象，随现有存档保存；旧存档自动补空记录。
# 开关8只控制界面入口，不取消已经学会的天赋效果。
#==============================================================================
module Talent
  module_function

  def 天赋编号(value,actor_id=1)
    nodes = TouhouTalentUI.nodes(actor_id)
    return value if value.is_a?(Integer) && nodes.has_key?(value)
    nodes.each {|id,node| return id if node[0] == value}
    return nil
  end

  def 天赋已学习?(actor,id)
    return actor.is_a?(Game_Actor) && actor.id == 1 && actor.talent_lv(id) > 0
  end

  def 天赋技能习得管理(actor)
    return unless actor.is_a?(Game_Actor) && actor.id == 1
    actor.learn_external_skill(15) if 天赋已学习?(actor,9)
    actor.learn_external_skill(17) if 天赋已学习?(actor,15)
  end

  # 与原工程中保留的技能说明接口兼容；实际消耗仍以技能自身规则为准。
  def 天赋技能消耗修正(actor,skill)
    return skill.sp_cost(actor)
  end
end

class Game_Battler
  # 战斗效果入口仍仅开放魔理沙；爱丽丝的学习界面独立于此入口。
  def can_use_talent?
    return self.is_a?(Game_Actor) && self.id == 1
  end

  def talent_lv(value)
    return 0
  end
end

class Game_Actor
  # 名字沿用参考工程；当前魔理沙每项只有0/1两级。
  def marisa_talent_ids
    @marisa_talent_ids ||= []
    return @marisa_talent_ids
  end

  # 爱丽丝独立保存界面学习记录，不共用魔理沙编号，也不触发其战斗效果。
  def alice_talent_ids
    @alice_talent_ids ||= []
    return @alice_talent_ids
  end

  def interface_talent_ids
    return marisa_talent_ids if self.id == 1
    return alice_talent_ids if self.id == 2
    return []
  end

  def talent_lv(value)
    return 0 unless [1,2].include?(self.id)
    id = Talent.天赋编号(value,self.id)
    return id && interface_talent_ids.include?(id) ? 1 : 0
  end

  def tp
    variable = TouhouTalentUI::POINT_VARIABLES[self.id]
    return variable ? $game_variables[variable].to_i : 0
  end

  def tp=(value)
    variable = TouhouTalentUI::POINT_VARIABLES[self.id]
    $game_variables[variable] = [value.to_i,0].max if variable
  end

  def used_tp
    return interface_talent_ids.size
  end

  def can_learn_talent?(value)
    return false unless [1,2].include?(self.id)
    id = Talent.天赋编号(value,self.id)
    return false unless id && talent_lv(id) == 0 && tp > 0
    return TouhouTalentUI.nodes(self.id)[id][3].all? {|parent| talent_lv(parent) > 0}
  end

  def gain_talent(value,spend_point=true)
    return false unless [1,2].include?(self.id)
    id = Talent.天赋编号(value,self.id)
    return false unless id && talent_lv(id) == 0
    return false unless TouhouTalentUI.nodes(self.id)[id][3].all? {|parent| talent_lv(parent) > 0}
    return false if spend_point && tp <= 0
    interface_talent_ids << id
    self.tp -= 1 if spend_point
    reset_external_skills # 学习与撤销都同步当前角色的技能、状态及共享字段
    return true
  end

  def drop_talent(value,refund_point=true)
    id = Talent.天赋编号(value,self.id)
    return false unless [1,2].include?(self.id) && talent_lv(id) > 0
    # 不允许单独撤销仍有已学后续依赖的节点；界面按本次学习的逆序撤销。
    return false if interface_talent_ids.any? {|child| TouhouTalentUI.nodes(self.id)[child][3].include?(id)}
    interface_talent_ids.delete(id)
    self.tp += 1 if refund_point
    reset_external_skills # 学习与撤销都同步当前角色的技能、状态及共享字段
    return true
  end

  alias marisa_talent_initial_external_skills initial_external_skills
  def initial_external_skills
    marisa_talent_initial_external_skills
    Talent.天赋技能习得管理(self)
  end
end
