# encoding: UTF-8
#==============================================================================
# ■ 爱丽丝天赋：共享数据库同步
# 保留本轮载入的原始值；每次按原值重算，不重复叠加，不改写磁盘数据库。
#==============================================================================
module Talent
  module_function
  def 同步爱丽丝数据库(actor=nil)
    return unless $data_skills && $data_states && $game_actors
    return if @alice_database_syncing
    @alice_database_syncing=true
    begin
      actor=$game_actors[ALICE_ID] if actor.nil?
      return unless actor.is_a?(Game_Actor) && actor.id==ALICE_ID
      unless @alice_skill_table.equal?($data_skills)
        @alice_skill_table=$data_skills
        @alice_skill_originals={}
      end
      ([21,23,25,1033]+ALICE_WAR_SKILLS).uniq.each do |id|
        sk=$data_skills[id]
        next unless sk
        old=@alice_skill_originals[id]
        if !old || !old[:object].equal?(sk)
          old={:object=>sk,:power=>sk.instance_variable_get(:@power),:scope=>sk.scope,
            :hit=>sk.hit,:elements=>sk.element_set.dup,:plus=>sk.plus_state_set.dup}
          @alice_skill_originals[id]=old
        end
        sk.power=old[:power]
        sk.scope=old[:scope]
        sk.hit=old[:hit]
        sk.element_set=old[:elements].dup
        sk.plus_state_set=old[:plus].dup
        sk.hit=[old[:hit]+5,100].min if ALICE_WAR_SKILLS.include?(id) && 爱丽丝天赋?(actor,9)
        if id==21 && 爱丽丝天赋?(actor,6)
          sk.scope=3
        elsif id==23 && 爱丽丝天赋?(actor,4)
          sk.power=-50
          sk.plus_state_set=(old[:plus]+[68,92]).uniq
        elsif id==25 && 爱丽丝天赋?(actor,5)
          sk.scope=4
          sk.element_set=old[:elements].reject {|element| element==17}
          element=$data_system.elements.index("AT伤害-20")
          sk.element_set << element if element && !sk.element_set.include?(element)
        elsif id==1033 && 爱丽丝天赋?(actor,11)
          sk.hit=100
          ["必杀","忽视躲闪","HP吸收5%"].each do |name|
            element=$data_system.elements.index(name)
            sk.element_set << element if element && !sk.element_set.include?(element)
          end
        end
      end
      # 按要求使用原共享状态及格挡表，作用于同状态的所有接受者。
      unless @alice_state_table.equal?($data_states)
        @alice_state_table=$data_states
        @alice_lucia_original=$data_states[11].dex_rate
      end
      $data_states[11].dex_rate=爱丽丝天赋?(actor,6) ? 100 : @alice_lucia_original
      @alice_parry_originals ||= {27=>Game_Battler::PARRY_STATES[27][1],28=>Game_Battler::PARRY_STATES[28][1]}
      [27,28].each {|id| Game_Battler::PARRY_STATES[id][1]=爱丽丝天赋?(actor,2) ? 76 : @alice_parry_originals[id]}
      # -a负责递增，层仅为显示单位；以1层开始，五次正常行动后自然解除。
      spears=$data_states[ALICE_SPEARS]
      spears.instance_variable_set(:@name,"千枪 -ah -层")
      spears.instance_variable_set(:@new_name,nil)
      spears.instance_variable_set(:@options,nil)
      spears.instance_variable_set(:@unit,nil)
      spears.hold_turn=5
      spears.auto_release_prob=100
    ensure
      @alice_database_syncing=false
    end
  end
end

#==============================================================================
# ■ 爱丽丝天赋：能力、暴击、咏唱与伤害
#==============================================================================
module RPG
  class Skill
    alias alice_talent_skill_power power
    def power(user)
      value=alice_talent_skill_power(user)
      if value>0 && Talent::ALICE_WAR_SKILLS.include?(self.id) && Talent.爱丽丝天赋?(user,9)
        value=(value*115/100.0).round
      end
      return value
    end
  end
end

class Game_Actor
  alias alice_talent_original_maxhp maxhp
  def maxhp
    value=alice_talent_original_maxhp
    return Talent.爱丽丝天赋?(self,1) ? [[(value*1.12).to_i,1].max,9999].min : value
  end

  alias alice_talent_original_maxsp maxsp
  def maxsp
    value=alice_talent_original_maxsp
    return Talent.爱丽丝天赋?(self,8) ? [[(value*0.88).to_i,0].max,9999].min : value
  end

  alias alice_talent_original_str str
  def str
    value=alice_talent_original_str
    return Talent.爱丽丝天赋?(self,8) ? [(value*1.06).to_i,999].min : value
  end

  alias alice_talent_original_agi agi
  def agi
    value=alice_talent_original_agi
    return Talent.爱丽丝天赋?(self,8) ? [(value*1.06).to_i,999].min : value
  end

  alias alice_talent_original_dex dex
  def dex
    value=alice_talent_original_dex
    return Talent.爱丽丝天赋?(self,8) ? [(value*1.06).to_i,999].min : value
  end

  alias alice_talent_initial_skills initial_external_skills
  def initial_external_skills
    alice_talent_initial_skills
    return unless self.id==Talent::ALICE_ID
    learn_external_skill(31) if Talent.爱丽丝天赋?(self,7)
    learn_external_skill(1032) if Talent.爱丽丝天赋?(self,14)
    Talent.同步爱丽丝数据库(self)
    Talent.爱丽丝状态同步(self)
  end

  alias alice_talent_initial_states initial_states
  def initial_states
    result=alice_talent_initial_states
    Talent.爱丽丝状态同步(self) if self.id==Talent::ALICE_ID
    return result
  end
end

class Game_Battler
  alias alice_talent_base_critical_rate base_critical_rate
  def base_critical_rate(user=self)
    return alice_talent_base_critical_rate(user)+Talent.爱丽丝千枪层数(user)
  end

  alias alice_talent_critical_power get_power_bonus
  def get_power_bonus(user=self)
    return alice_talent_critical_power(user)+Talent.爱丽丝千枪层数(user)*0.1
  end
end

module Talent
  module_function
  class << self
    alias alice_original_talent_damage 天赋伤害修正
    alias alice_original_talent_recite 天赋宣言速度修正
  end
  def 天赋伤害修正(user,target,skill,damage)
    return alice_original_talent_damage(user,target,skill,damage)
  end
  def 天赋宣言速度修正(user,skill_id,rtp)
    return 0 if [19,20].include?(skill_id) && 爱丽丝天赋?(user,2)
    return alice_original_talent_recite(user,skill_id,rtp)
  end
end

#==============================================================================
# ■ 读档、新游戏：共享字段与当前存档学习记录重新同步
#==============================================================================
class Scene_Load
  alias alice_talent_read_save read_save_data
  def read_save_data(file)
    result=alice_talent_read_save(file)
    actor=$game_actors[Talent::ALICE_ID]
    actor.reset_external_skills
    actor.initial_states
    return result
  end
end
class Scene_Title
  alias alice_talent_new_game command_new_game
  def command_new_game
    result=alice_talent_new_game
    $game_actors[Talent::ALICE_ID].reset_external_skills
    return result
  end
end
