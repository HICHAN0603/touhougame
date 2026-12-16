#==============================================================================
# ■ 阿燐战：小恶灵操尸
#------------------------------------------------------------------------------
# 放在现有战斗扩展之后、Main之前。Ruby 1.8 / RPG Maker XP。
# 只在指定敌群生效；131号状态是操尸标志，不改变角色的队伍和站位。
#==============================================================================
module OrinCorpseControl
  TROOP_IDS = [72]                 # 启用操尸的敌群
  ENEMY_ID = 65                    # 阿燐
  STATE_ID = 131                   # 僵尸：唯一的操尸状态标志
  LEGACY_SKILL_ID = 334            # 停用旧版“全回复后操尸”的技能
  BLOCKED_SKILLS = []              # 可在这里排除不适合僵尸使用的技能编号
  SAFE_COMMON_EVENTS = [0]         # 其他公共事件须检查后才能加入白名单
  COOLDOWN_STATES = [59, 60, 61, 62, 63, 64]

  # 纯粹给角色添加冷却的公共事件可以复用，但应把冷却加给当前施法者。
  def self.event_cooldowns(skill)
    return [] if skill.common_event_id == 0
    event = $data_common_events[skill.common_event_id]
    return nil unless event
    commands = event.list.find_all { |command| command.code != 0 }
    return nil if commands.empty?
    return nil unless commands.all? do |command|
      command.code == 313 && command.parameters[1] == 0 &&
        COOLDOWN_STATES.include?(command.parameters[2])
    end
    return commands.map { |command| command.parameters[2] }.uniq
  end

  def self.scene
    return nil unless $scene.is_a?(Scene_Battle)
    return $scene if $scene.orin_corpse_active?
    return nil
  end

  def self.zombie?(actor)
    return false unless scene && actor.is_a?(Game_Actor)
    return actor.state?(STATE_ID)
  end

  def self.pending_revival?(actor)
    return actor.respond_to?(:reraised) && actor.reraised == true
  end

  def self.normal_actors(hp0 = false)
    return [] unless $game_party
    return $game_party.actors.find_all do |actor|
      !zombie?(actor) && (hp0 ? actor.hp0? :
        actor.exist? && actor.hp > 0 && !pending_revival?(actor))
    end
  end

  # 只探测能否使用，恢复旧脚本检查技能时改写的范围和临时行动数据。
  def self.probe_skill(actor, skill)
    action = actor.current_action
    saved = {}
    action.instance_variables.each { |key| saved[key] = action.instance_variable_get(key) }
    old_scope = skill.scope
    old_skill = actor.instance_variable_get(:@skill)
    begin
      usable = actor.skill_can_use?(skill.id)
      scope = action.scope_force.to_i
      scope = old_scope if scope <= 0
      return [usable, scope]
    ensure
      skill.scope = old_scope
      action.instance_variables.each do |key|
        action.send(:remove_instance_variable, key) unless saved.has_key?(key)
      end
      saved.each { |key, value| action.instance_variable_set(key, value) }
      actor.instance_variable_set(:@skill, old_skill)
    end
  end

  def self.attack_skills(actor)
    return actor.skills.find_all do |id|
      skill = $data_skills[id]
      next false if skill.nil? || BLOCKED_SKILLS.include?(id)
      next false unless SAFE_COMMON_EVENTS.include?(skill.common_event_id) || event_cooldowns(skill)
      next false unless skill.power(actor) > 0 || skill.atk_f > 0
      # 不让僵尸替玩家消耗公共背包材料，也不参加合体技。
      next false if actor.respond_to?(:medium) && actor.medium(id)
      usable, scope = probe_skill(actor, skill)
      usable && [1, 2, 9].include?(scope)
    end
  end

  def self.clear_effect(target, user)
    [:damage, :damage_sp, :critical, :recover_hp, :recover_sp,
     :state_p, :state_m].each do |key|
      hash = target.send(key)
      next unless hash.is_a?(Hash)
      hash[user] = (key == :damage ? 'Miss' : key == :critical ? false :
                    [:state_p, :state_m].include?(key) ? [] : 0)
    end
    return false
  end
end

class Scene_Battle
  def orin_corpse_active?
    return false if @orin_corpse_finished
    return false unless $game_temp && $game_temp.in_battle && $game_troop
    troop = @troop_id || $game_temp.battle_troop_id
    return false unless OrinCorpseControl::TROOP_IDS.include?(troop)
    return $game_troop.enemies.any? { |enemy| enemy.id == OrinCorpseControl::ENEMY_ID }
  end

  # 清理某一人的输入，按对象删除，避免连用两个shift误删下一名队员。
  def orin_cancel_input(actor)
    if @active_actor == actor && @command_a
      [:@enemy_arrow, :@actor_arrow, :@arrows_set, :@skill_window, :@item_window].each do |key|
        object = instance_variable_get(key)
        if object && !(object.respond_to?(:disposed?) && object.disposed?)
          object.dispose
        end
        instance_variable_set(key, nil)
      end
      if @actor_command_window
        @actor_command_window.active = false
        @actor_command_window.visible = false
      end
      @help_window.visible = false if @help_window
      @command_a = false
      @active_actor = nil
      $game_temp.battle_main_phase = true
      if @spriteset && ['command', 'select'].include?(@camera)
        @spriteset.screen_target(0, 0, 1)
      end
      @camera = nil
    end
    @command.delete(actor) if @command
  end

  def orin_convert_actor(actor)
    @orin_corpse_members ||= []
    return if @orin_corpse_members.include?(actor)
    # 此方法只在一整次战斗更新结束后运行，不打断伤害数组的遍历。
    orin_cancel_input(actor)
    skill_reset(actor) if @spell_p && @spell_e && @synthe
    @action_battlers.delete(actor) if @action_battlers
    @counter_list.delete(actor) if @counter_list
    actor.clear_counter(false)
    $soul_link_mates.delete(actor) if $soul_link_mates.is_a?(Array)
    actor.current_action.clear
    if $game_temp.forcing_battler == actor
      $game_temp.forcing_battler = nil
    end
    # 取消该人死亡前尚未结算的攻击，保留其他人的伤害队列。
    ($game_party.actors + $game_troop.enemies).each do |target|
      [:damage, :damage_sp, :damage_pop, :critical, :recover_hp,
       :recover_sp, :state_p, :state_m, :total_damage].each do |key|
        hash = target.send(key)
        hash.delete(actor) if hash.is_a?(Hash)
      end
    end
    # 移除所有真正的HP0状态；保持现有SP，不调用全回复。
    actor.states.clone.each do |id|
      actor.remove_state(id, true) if $data_states[id].zero_hp
    end
    actor.instance_variable_set(:@hp, 1)  # 只供旧战斗流程使用的行动占位HP
    actor.hidden = false
    actor.reraised = false
    actor.reraise_state = 0
    actor.add_state(OrinCorpseControl::STATE_ID, true, -1)
    @orin_corpse_members.push(actor)
    actor.at = 0
    actor.atp = 0
    actor.rt = 0
    actor.rtp = 0
    actor.blink = false
    @status_window.refresh if @status_window
    if @help_window
      @help_window.set_text(actor.name + '的遗体被阿燐操纵了！', 1)
      @help_window.visible = true
      @help_wait = 80
    end
  end

  def orin_scan_corpses
    return unless orin_corpse_active?
    return if @phase == 5 || $game_temp.gameover || $game_temp.battle_abort
    $game_party.actors.each do |actor|
      next if OrinCorpseControl.pending_revival?(actor)
      if actor.hp <= 0 || actor.state?(OrinCorpseControl::STATE_ID)
        orin_convert_actor(actor)
      end
    end
  end

  alias orin_corpse_original_update update
  def update
    orin_scan_corpses
    orin_corpse_original_update
    orin_scan_corpses if $scene == self
  end

  # 仅调整本次行动的目标，绝不把$data_skills中的范围改成我方。
  alias orin_corpse_original_targets set_target_battlers
  def set_target_battlers(scope, battler)
    if OrinCorpseControl.zombie?(battler)
      choices = OrinCorpseControl.normal_actors
      battler.target = []
      return if choices.empty?
      if battler.current_action.kind == 1
        forced = battler.current_action.scope_force.to_i
        scope = forced if forced > 0
      else
        scope = 1
      end
      battler.current_action.target_index = choices[rand(choices.size)].index
      scope = [2, 4].include?(scope) ? 4 : 3
    end
    orin_corpse_original_targets(scope, battler)
    if orin_corpse_active?
      battler.target.delete_if { |target| target.nil? || OrinCorpseControl.zombie?(target) }
    end
  end

  alias orin_corpse_original_skill_preparation make_skill_action_preparation
  def make_skill_action_preparation(battler)
    result = orin_corpse_original_skill_preparation(battler)
    if result && OrinCorpseControl.zombie?(battler)
      states = OrinCorpseControl.event_cooldowns($data_skills[battler.current_action.skill_id])
      if states && !states.empty?
        battler.event = 0
        states.each { |id| battler.add_state(id) }
      end
      if battler.target.empty?
        battler.phase = 6
        return false
      end
    end
    return result
  end

  alias orin_corpse_original_basic_preparation make_basic_action_preparation
  def make_basic_action_preparation(battler)
    result = orin_corpse_original_basic_preparation(battler)
    if result && OrinCorpseControl.zombie?(battler) && battler.target.empty?
      battler.phase = 6
      return false
    end
    return result
  end

  # 继续沿用咏唱，但不让僵尸与正常队员组成合体技。
  alias orin_corpse_original_synthe_spell synthe_spell
  def synthe_spell(battler)
    return orin_corpse_original_synthe_spell(battler) unless orin_corpse_active?
    return if OrinCorpseControl.zombie?(battler)
    removed = {}
    if @spell_p
      @spell_p.keys.each do |actor|
        removed[actor] = @spell_p.delete(actor) if OrinCorpseControl.zombie?(actor)
      end
    end
    begin
      orin_corpse_original_synthe_spell(battler)
    ensure
      removed.each { |actor, skill| @spell_p[actor] = skill }
    end
  end

  # 先还原真正倒地，再交给原有经验、战后25%回复和转场流程。
  def orin_finish_corpses
    return if @orin_corpse_finished
    @orin_corpse_finished = true
    members = @orin_corpse_members || []
    members.each do |actor|
      orin_cancel_input(actor)
      actor.remove_state(OrinCorpseControl::STATE_ID, true, true)
      actor.reraised = false
      actor.reraise_state = 0
      actor.current_action.clear
      actor.at = 0
      actor.atp = 0
      actor.rt = 0
      actor.rtp = 0
      actor.hp = 0
    end
    @orin_corpse_members = []
  end

  alias orin_corpse_original_phase5 start_phase5
  def start_phase5
    orin_finish_corpses
    orin_corpse_original_phase5
  end

  alias orin_corpse_original_battle_end battle_end
  def battle_end(result)
    orin_finish_corpses
    orin_corpse_original_battle_end(result)
  end

  alias orin_corpse_original_main main
  def main
    begin
      orin_corpse_original_main
    ensure
      orin_finish_corpses
    end
  end
end

class Game_Battler
  # 只有伤害计算期间使用中性的满HP比例，防止占位1HP意外触发濒死增伤。
  alias orin_corpse_original_hp hp
  def hp
    return maxhp if @orin_corpse_calculating && OrinCorpseControl.zombie?(self)
    return orin_corpse_original_hp
  end

  def orin_with_attack_hp
    previous = @orin_corpse_calculating
    @orin_corpse_calculating = true
    begin
      yield
    ensure
      @orin_corpse_calculating = previous
    end
  end

  alias orin_corpse_original_soul_link is_soul_link_state?
  def is_soul_link_state?
    return false if OrinCorpseControl.zombie?(self)
    return orin_corpse_original_soul_link
  end

  alias orin_corpse_original_reverse_link is_reverse_soul_link_state?
  def is_reverse_soul_link_state?
    return false if OrinCorpseControl.zombie?(self)
    return orin_corpse_original_reverse_link
  end

  alias orin_corpse_original_ai is_AI?
  def is_AI?
    return true if OrinCorpseControl.zombie?(self)
    return orin_corpse_original_ai
  end

  alias orin_corpse_original_ai_action make_AI_action
  def make_AI_action
    return orin_corpse_original_ai_action unless OrinCorpseControl.zombie?(self)
    current_action.clear
    ids = OrinCorpseControl.attack_skills(self)
    if ids.empty?
      current_action.kind = 0
      current_action.basic = 0
    else
      current_action.kind = 1
      current_action.skill_id = ids[rand(ids.size)]
    end
    targets = OrinCorpseControl.normal_actors
    current_action.target_index = targets.empty? ? -1 : targets[rand(targets.size)].index
  end

  alias orin_corpse_original_inputable inputable?
  def inputable?
    if OrinCorpseControl.scene && is_a?(Game_Actor) && !OrinCorpseControl.zombie?(self)
      return false if @hp <= 0 || OrinCorpseControl.pending_revival?(self)
    end
    return orin_corpse_original_inputable
  end

  alias orin_corpse_original_hp_set hp=
  def hp=(value)
    return if OrinCorpseControl.zombie?(self)
    orin_corpse_original_hp_set(value)
  end

  alias orin_corpse_original_recover recover_all
  def recover_all
    return if OrinCorpseControl.zombie?(self)
    orin_corpse_original_recover
  end

  alias orin_corpse_original_add_state add_state
  def add_state(id, force = false, force_turn = -1, maker = self)
    if OrinCorpseControl.zombie?(self) && !OrinCorpseControl::COOLDOWN_STATES.include?(id)
      return
    end
    orin_corpse_original_add_state(id, force, force_turn, maker)
  end

  alias orin_corpse_original_remove_state remove_state
  def remove_state(id, force = false, battle_end = false)
    if id == OrinCorpseControl::STATE_ID && OrinCorpseControl.zombie?(self)
      return
    end
    orin_corpse_original_remove_state(id, force, battle_end)
  end

  alias orin_corpse_original_initial_states reset_initial_states
  def reset_initial_states
    return if OrinCorpseControl.zombie?(self)
    orin_corpse_original_initial_states
  end

  alias orin_corpse_original_attack_effect attack_effect
  def attack_effect(user)
    return OrinCorpseControl.clear_effect(self, user) if OrinCorpseControl.zombie?(self)
    if OrinCorpseControl.zombie?(user)
      return user.orin_with_attack_hp { orin_corpse_original_attack_effect(user) }
    end
    return orin_corpse_original_attack_effect(user)
  end

  alias orin_corpse_original_skill_effect skill_effect
  def skill_effect(user, skill)
    return OrinCorpseControl.clear_effect(self, user) if OrinCorpseControl.zombie?(self)
    if OrinCorpseControl.zombie?(user)
      return user.orin_with_attack_hp { orin_corpse_original_skill_effect(user, skill) }
    end
    return orin_corpse_original_skill_effect(user, skill)
  end

  alias orin_corpse_original_item_effect item_effect
  def item_effect(item, user = self)
    return OrinCorpseControl.clear_effect(self, user) if OrinCorpseControl.zombie?(self)
    orin_corpse_original_item_effect(item, user)
  end

  alias orin_corpse_original_damage_effect damage_effect
  def damage_effect(user, kind, skill)
    if OrinCorpseControl.zombie?(self)
      return OrinCorpseControl.clear_effect(self, user)
    end
    if OrinCorpseControl.zombie?(user)
      return user.orin_with_attack_hp { orin_corpse_original_damage_effect(user, kind, skill) }
    end
    return orin_corpse_original_damage_effect(user, kind, skill)
  end
end

class Game_Enemy
  alias orin_corpse_original_enemy_skill skill_can_use?
  def skill_can_use?(id)
    if OrinCorpseControl.scene && self.id == OrinCorpseControl::ENEMY_ID &&
       id == OrinCorpseControl::LEGACY_SKILL_ID
      return false
    end
    return orin_corpse_original_enemy_skill(id)
  end
end

class Game_Party
  alias orin_corpse_original_all_dead all_dead?
  def all_dead?
    return orin_corpse_original_all_dead unless OrinCorpseControl.scene
    return false if @actors.empty?
    return @actors.all? do |actor|
      OrinCorpseControl.zombie?(actor) ||
        (!OrinCorpseControl.pending_revival?(actor) && actor.hp <= 0)
    end
  end

  alias orin_corpse_original_random_actor random_target_actor
  def random_target_actor(hp0 = false, taunt_valid = false)
    return orin_corpse_original_random_actor(hp0, taunt_valid) unless OrinCorpseControl.scene
    choices = OrinCorpseControl.normal_actors(hp0)
    if taunt_valid
      taunters = choices.find_all { |actor| TAUNT_STATE_ID.any? { |id| actor.state?(id) } }
      choices = taunters unless taunters.empty?
    end
    roulette = []
    choices.each do |actor|
      [4 - $data_classes[actor.class_id].position, 1].max.times { roulette.push(actor) }
    end
    return roulette.empty? ? nil : roulette[rand(roulette.size)]
  end

  alias orin_corpse_original_smooth_actor smooth_target_actor
  def smooth_target_actor(index)
    actor = orin_corpse_original_smooth_actor(index)
    return actor unless OrinCorpseControl.zombie?(actor)
    return OrinCorpseControl.normal_actors[0]
  end

  alias orin_corpse_original_random_actors random_target_actors
  def random_target_actors(count, hp0 = false, first = nil)
    return orin_corpse_original_random_actors(count, hp0, first) unless OrinCorpseControl.scene
    return [] if count <= 0
    choices = @actors.find_all do |actor|
      !OrinCorpseControl.zombie?(actor) &&
        (hp0 || actor.exist? && actor.hp > 0 && !OrinCorpseControl.pending_revival?(actor))
    end
    selected = first.nil? ? nil : @actors[first]
    choices.delete_at(rand(choices.size)) while choices.size > count
    if selected && !OrinCorpseControl.zombie?(selected) && !choices.include?(selected)
      choices.pop if choices.size >= count
      choices.push(selected)
    end
    return choices
  end
end

class Arrow_Actor
  alias orin_corpse_original_arrow_actor actor
  def actor
    result = orin_corpse_original_arrow_actor
    if OrinCorpseControl.zombie?(result)
      step = Input.repeat?(Input::LEFT) ? -1 : 1
      $game_party.actors.size.times do
        @index = (@index + step) % $game_party.actors.size
        result = orin_corpse_original_arrow_actor
        return result unless OrinCorpseControl.zombie?(result)
      end
      return nil
    end
    return result
  end
end

class Arrows_Set
  alias orin_corpse_original_arrow_add add
  def add(battler, viewport)
    return if OrinCorpseControl.zombie?(battler)
    orin_corpse_original_arrow_add(battler, viewport)
  end

  alias orin_corpse_original_arrows_update update
  def update
    if OrinCorpseControl.scene && @arrows
      @arrows.clone.each do |entry|
        if OrinCorpseControl.zombie?(entry[1])
          entry[0].dispose unless entry[0].disposed?
          @arrows.delete(entry)
          @active_arrow = nil if @active_arrow == entry[0]
        end
      end
      return if @arrows.empty?
    end
    orin_corpse_original_arrows_update
  end
end

class Window_Base
  alias orin_corpse_original_hp_picture draw_actor_hp_pic
  def draw_actor_hp_pic(actor, x, y, number = false, diamond = false)
    if OrinCorpseControl.zombie?(actor)
      self.contents.font.color = Color.new(170, 120, 200)
      self.contents.draw_text(x + 4, y, 126, 26, '僵尸', 1)
      return
    end
    orin_corpse_original_hp_picture(actor, x, y, number, diamond)
  end

  alias orin_corpse_original_draw_hp draw_actor_hp
  def draw_actor_hp(actor, x, y, width = 144, shading = false)
    if OrinCorpseControl.zombie?(actor)
      self.contents.font.color = Color.new(170, 120, 200)
      self.contents.draw_text(x, y, width, 32, '僵尸', 1)
      return
    end
    orin_corpse_original_draw_hp(actor, x, y, width, shading)
  end
end

# 131的实际倍率在数据库中恢复为100%；这里补充正确的说明和现有变色效果。
$状态介绍[OrinCorpseControl::STATE_ID] = '被阿燐操纵的遗体。自动攻击同伴，本场无法复活或解除。'
$黑化效果状态[OrinCorpseControl::STATE_ID] = [-45, -10, 35]
