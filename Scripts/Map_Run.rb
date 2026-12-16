#==============================================================================
# 按住 Shift 奔跑，松开行走；不消耗体力。
# 保留旧体力字段与方法，兼容已有存档及旧事件脚本。
#==============================================================================

module STAMINA_CONFIG
  MAX_STAMINA       = 100
  COST_PER_FRAME    = 0.5
  RECOVER_PER_FRAME = 0.3
  RECOVER_DELAY     = 120

  BAR_WIDTH         = 64
  BAR_THICKNESS     = 5
  BAR_ARC_DEPTH     = 3
  BAR_HEIGHT        = BAR_THICKNESS + BAR_ARC_DEPTH + 2
  BAR_GAP           = 7
  PLAYER_HEIGHT     = 48

  FADE_SPEED        = 18
  FADE_IN_SPEED     = 28
  FADE_DELAY        = 32

  WALK_SPEED        = 4
  RUN_SPEED         = 5
  DISABLE_SWITCH_ID = 171
end

#==============================================================================
# ■ Game_Player
#==============================================================================
class Game_Player
  attr_reader   :stamina
  attr_reader   :max_stamina
  attr_accessor :stamina_recover
  attr_accessor :stamina_cost
  attr_accessor :is_running

  alias stamina_initialize initialize
  def initialize
    stamina_initialize
    @max_stamina = STAMINA_CONFIG::MAX_STAMINA
    @stamina = @max_stamina
    @stamina_cost = STAMINA_CONFIG::COST_PER_FRAME
    @stamina_recover = STAMINA_CONFIG::RECOVER_PER_FRAME
    @is_running = false
    @recover_delay_count = 0
    @walk_character_name = nil
    @event_run_lock = false
  end

  def ensure_stamina_data
    @max_stamina = STAMINA_CONFIG::MAX_STAMINA if @max_stamina == nil
    @stamina = @max_stamina if @stamina == nil
    @stamina_cost = STAMINA_CONFIG::COST_PER_FRAME if @stamina_cost == nil
    @stamina_recover = STAMINA_CONFIG::RECOVER_PER_FRAME if @stamina_recover == nil
    @is_running = false if @is_running == nil
    @recover_delay_count = 0 if @recover_delay_count == nil
    @event_run_lock = false if @event_run_lock == nil
  end

  def event_locks_run?
    return true if $game_system.map_interpreter.running?
    return true if $game_temp.message_window_showing
    return false
  end

  def can_run?
    ensure_stamina_data
    if STAMINA_CONFIG::DISABLE_SWITCH_ID > 0 &&
       $game_switches[STAMINA_CONFIG::DISABLE_SWITCH_ID]
      return false
    end
    return false if event_locks_run?
    return false if @move_route_forcing
    return true
  end

  # 旧事件接口保留为空操作；体力不再参与移动或显示。
  def stamina_rate
    return 1.0
  end

  def consume_stamina(value)
  end

  def recover_stamina(value)
  end

  def stamina_reset
    ensure_stamina_data
    @stamina = @max_stamina
    @recover_delay_count = 0
  end

  # 进入跑步时固定从第 1 帧开始，避免随机姿势造成起步跳变。
  def enter_run_state
    return if @is_running
    unless @character_name =~ /_run$/
      @walk_character_name = @character_name
      @character_name = @character_name + "_run"
    end
    @move_speed = STAMINA_CONFIG::RUN_SPEED
    @pattern = 0
    @anime_count = 0
    @is_running = true
  end

  def leave_run_state(reset_speed = true)
    if @character_name && @character_name =~ /_run$/
      if @walk_character_name && @walk_character_name != ""
        @character_name = @walk_character_name
      else
        @character_name = @character_name.sub(/_run$/, "")
      end
    end
    @move_speed = STAMINA_CONFIG::WALK_SPEED if reset_speed
    @pattern = 0 if @is_running
    @anime_count = 0 if @is_running
    @is_running = false
  end

  # 事件开始时只执行一次，避免覆盖事件移动路线自己的速度设置。
  def lock_run_for_event
    return if @event_run_lock
    leave_run_state(!@move_route_forcing)
    @event_run_lock = true
  end

  # 在原始移动更新前决定速度，使按下方向键的第一步就是跑步速度。
  def update_run_action
    if event_locks_run?
      lock_run_for_event
      return
    end
    @event_run_lock = false
    if @move_route_forcing
      leave_run_state(false) if @is_running
      return
    end
    wants_to_run = Input.press?(Input::SHIFT) && Input.dir4 != 0
    if wants_to_run && can_run?
      enter_run_state
    else
      leave_run_state
    end
  end

  # 原始更新可能在本帧启动事件，立即退出跑步且尊重事件速度。
  def update_stamina
    lock_run_for_event if event_locks_run?
  end

  alias stamina_update update
  def update
    ensure_stamina_data
    update_run_action
    stamina_update
    update_stamina
  end
end

