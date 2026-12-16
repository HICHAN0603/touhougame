# encoding: UTF-8
#==============================================================================
# ■ 爱丽丝天赋：实际伤害、暴击、低血量和死亡
# 记录实际结算结果，避免预计算、多段或鞭尸重复触发奖励。
#==============================================================================
class Game_Battler
  alias alice_talent_original_hp_set hp=
  def hp=(value)
    old_hp=self.hp
    result=alice_talent_original_hp_set(value)
    if self.is_a?(Game_Actor) && self.id==Talent::ALICE_ID
      if old_hp>0 && self.hp<=0 && Talent.爱丽丝战斗中?
        # 死亡会取消尚未完成的强制追击，避免复活后仍被旧记录锁住。
        self.action_recorded=false
        self.alice_talent_action=nil
        $scene.爱丽丝追击死亡清理
      end
      Talent.爱丽丝死亡记录(self,old_hp)
      Talent.爱丽丝热血修正(self)
    end
    return result
  end

  alias alice_talent_original_recover recover_all
  def recover_all
    result=alice_talent_original_recover
    Talent.爱丽丝热血修正(self)
    return result
  end

  alias alice_talent_actual_damage damage_effect
  def damage_effect(user,kind,skill)
    old_hp=self.hp
    result=alice_talent_actual_damage(user,kind,skill)
    if Talent.爱丽丝战斗中? && [0,1].include?(kind) && old_hp>self.hp &&
       user.is_a?(Game_Actor) && user.id==Talent::ALICE_ID
      record=Talent.爱丽丝行动记录(user)
      record[:critical]=true if self.critical[user]
      record[:kill]=true if self.is_a?(Game_Enemy) && old_hp>0 && self.hp<=0
    end
    $scene.爱丽丝死亡奖励结算 if Talent.爱丽丝战斗中?
    return result
  end
end

#==============================================================================
# ■ 爱丽丝天赋：行动结束与战斗生命周期
#==============================================================================
class Scene_Battle
  attr_accessor :alice_death_reward_used, :alice_death_reward_pending

  def 爱丽丝死亡奖励结算
    return unless @alice_death_reward_pending
    @alice_death_reward_pending=false
    $game_party.actors.each do |member|
      next unless member.exist? && member.hp>0
      # 使用现有双防上升状态，持续时间、图标和倍率服从数据库配置。
      member.add_state(30)
      member.add_state(31)
      status_refresh(member)
    end
  end

  def 爱丽丝行动后天赋(actor,record)
    return unless record && actor.is_a?(Game_Actor) && actor.id==Talent::ALICE_ID
    if record[:critical] && !record[:had_spears] && Talent.爱丽丝天赋?(actor,10) && actor.hp>0 && !actor.state?(Talent::ALICE_SPEARS)
      actor.add_state(Talent::ALICE_SPEARS)
      actor.states_turn[Talent::ALICE_SPEARS]=1
    end
    if record[:kill] && Talent.爱丽丝天赋?(actor,13) && actor.hp>0
      # 正常AT消耗／追击恢复完成后再奖励，一次行动最多一次，AT不超过满槽。
      actor.at=[actor.at+actor.maxat*50/100,actor.maxat].min
      actor.atp=100*actor.at/actor.maxat
      actor.add_state(40)
      status_refresh(actor)
    end
  end

  alias alice_talent_setup atb_setup
  def atb_setup
    @alice_death_reward_used=false
    @alice_death_reward_pending=false
    @alice_followup_queue=[]
    result=alice_talent_setup
    actor=$game_actors[Talent::ALICE_ID]
    actor.alice_talent_action=nil
    actor.remove_state(Talent::ALICE_SPEARS,true) if actor.state?(Talent::ALICE_SPEARS)
    actor.remove_state(Talent::ALICE_LOW_HP,true) if actor.state?(Talent::ALICE_LOW_HP)
    Talent.同步爱丽丝数据库(actor)
    Talent.爱丽丝状态同步(actor)
    Talent.爱丽丝热血修正(actor)
    return result
  end

  alias alice_talent_skill_preparation make_skill_action_preparation
  def make_skill_action_preparation(actor)
    actor.alice_talent_action=nil if actor.is_a?(Game_Actor) && actor.id==Talent::ALICE_ID
    result=alice_talent_skill_preparation(actor)
    Talent.爱丽丝行动记录(actor) if result
    return result
  end

  alias alice_talent_basic_preparation make_basic_action_preparation
  def make_basic_action_preparation(actor)
    actor.alice_talent_action=nil if actor.is_a?(Game_Actor) && actor.id==Talent::ALICE_ID
    result=alice_talent_basic_preparation(actor)
    Talent.爱丽丝行动记录(actor) if result
    return result
  end

  alias alice_talent_action_finish update_phase4_step6
  def update_phase4_step6(actor)
    record=actor.alice_talent_action
    actor.alice_talent_action=nil
    result=alice_talent_action_finish(actor)
    爱丽丝行动后天赋(actor,record)
    爱丽丝死亡奖励结算
    爱丽丝追击队列处理
    return result
  end

  alias alice_talent_battle_update update
  def update
    result=alice_talent_battle_update
    if $scene.equal?(self) && $game_temp.in_battle
      Talent.爱丽丝热血修正($game_actors[Talent::ALICE_ID])
      爱丽丝死亡奖励结算
      爱丽丝追击队列处理
    end
    return result
  end

  alias alice_talent_battle_end battle_end
  def battle_end(result)
    @alice_followup_queue=[]
    @alice_death_reward_pending=false
    actor=$game_actors[Talent::ALICE_ID]
    actor.alice_talent_action=nil
    [Talent::ALICE_SPEARS,Talent::ALICE_LOW_HP].each {|id| actor.remove_state(id,true) if actor.state?(id)}
    return alice_talent_battle_end(result)
  end

  # 复用259→1033的状态触发接口。多名标记者同时行动时排队，避免覆盖强制目标。
  def 爱丽丝追击死亡清理
    @alice_followup_queue=[]
  end

  def 爱丽丝追击入队(user,target)
    return unless user.is_a?(Game_Actor) && user.id==Talent::ALICE_ID && target.is_a?(Game_Enemy)
    @alice_followup_queue ||= []
    @alice_followup_queue << [user,target]
  end

  def 爱丽丝追击队列处理
    @alice_followup_queue ||= []
    return if @alice_followup_queue.empty? || !$game_temp.in_battle || @phase==5
    user=@alice_followup_queue[0][0]
    # 沿用record_action／resume_action保存咏唱；原force_action已补偿一次AT消耗。
    return if user.action_recorded || user.counter_flag || user.current_action.forcing
    return if @action_battlers && @action_battlers.include?(user)
    return if @command_a && @active_actor==user
    pair=@alice_followup_queue.shift
    target=pair[1]
    return unless $game_party.actors.include?(user) && user.exist? && user.hp>0 && user.movable?
    return if OrinCorpseControl.zombie?(user)
    return unless target.exist? && target.hp>0
    user.record_action
    user.make_attack_against_enemy(target,Talent::ALICE_FOLLOWUP)
  end
end
