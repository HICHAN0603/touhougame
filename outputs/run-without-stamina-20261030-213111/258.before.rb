#==============================================================================
# ★ 轻量弧形体力系统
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
    return @stamina > 0
  end

  def stamina_rate
    ensure_stamina_data
    return 0 if @max_stamina <= 0
    return @stamina.to_f / @max_stamina
  end

  def consume_stamina(value)
    ensure_stamina_data
    @stamina -= value
    if @stamina <= 0
      @stamina = 0
      @recover_delay_count = STAMINA_CONFIG::RECOVER_DELAY
      leave_run_state
    end
  end

  def recover_stamina(value)
    ensure_stamina_data
    return if @recover_delay_count > 0
    @stamina += value
    @stamina = @max_stamina if @stamina > @max_stamina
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

  def update_stamina
    # 原始更新可能在本帧启动事件，因此这里再次检查并立即退出 Run。
    if event_locks_run?
      lock_run_for_event
      return
    end
    if @recover_delay_count > 0
      @recover_delay_count -= 1
    end
    if @is_running && moving? && @stamina > 0
      consume_stamina(@stamina_cost)
    elsif @stamina < @max_stamina
      recover_stamina(@stamina_recover)
    end
  end

  alias stamina_update update
  def update
    ensure_stamina_data
    update_run_action
    stamina_update
    update_stamina
  end
end

#==============================================================================
# ■ Sprite_Stamina
#==============================================================================
class Sprite_Stamina < Sprite
  attr_accessor :force_hidden

  def initialize
    super()
    self.z = 1000
    @width = STAMINA_CONFIG::BAR_WIDTH
    @height = STAMINA_CONFIG::BAR_HEIGHT
    @current_opacity = 0
    @target_opacity = 0
    @fade_delay = 0
    @force_hidden = false
    @display_rate = 1.0
    self.bitmap = Bitmap.new(@width, @height)
    refresh
    update_position
  end

  def event_active?
    return true if $game_system.map_interpreter.running?
    return true if $game_temp.message_window_showing
    return false
  end

  def force_hide
    @force_hidden = true
    @target_opacity = 0
    @current_opacity = 0
    self.opacity = 0
  end

  def force_show
    @force_hidden = false
    @fade_delay = STAMINA_CONFIG::FADE_DELAY
    @target_opacity = 255
  end

  def curve_offset(x)
    center = (@width - 1) / 2.0
    distance = (x - center).abs / center
    return (distance * distance * STAMINA_CONFIG::BAR_ARC_DEPTH).round
  end

  def stamina_color(rate)
    if rate <= 0.25
      return Color.new(236, 112, 91, 235)
    elsif rate <= 0.5
      return Color.new(232, 190, 92, 235)
    else
      return Color.new(103, 224, 184, 235)
    end
  end

  def refresh
    return if self.bitmap == nil || self.bitmap.disposed?
    self.bitmap.clear
    fill_limit = ((@width - 4) * @display_rate).round
    fill_color = stamina_color(@display_rate)
    for x in 0...@width
      y = curve_offset(x)
      # 一像素柔和阴影与银灰边线。
      self.bitmap.fill_rect(x, y + 1, 1,
        STAMINA_CONFIG::BAR_THICKNESS + 2, Color.new(0, 0, 0, 105))
      self.bitmap.fill_rect(x, y, 1,
        STAMINA_CONFIG::BAR_THICKNESS + 1, Color.new(205, 220, 218, 185))
      self.bitmap.fill_rect(x, y + 1, 1,
        STAMINA_CONFIG::BAR_THICKNESS - 1, Color.new(8, 17, 22, 205))
      if x >= 2 && x < 2 + fill_limit
        self.bitmap.fill_rect(x, y + 2, 1,
          STAMINA_CONFIG::BAR_THICKNESS - 3, fill_color)
        self.bitmap.set_pixel(x, y + 1, Color.new(205, 255, 236, 165))
      end
    end
  end

  def update_position
    self.x = $game_player.screen_x - @width / 2
    self.y = $game_player.screen_y - STAMINA_CONFIG::PLAYER_HEIGHT -
             STAMINA_CONFIG::BAR_GAP - @height
    self.x = 0 if self.x < 0
    self.x = 640 - @width if self.x > 640 - @width
    self.y = 0 if self.y < 0
  end

  def update
    super
    update_position

    if event_active?
      force_hide unless @force_hidden
      return
    elsif @force_hidden
      @force_hidden = false
      @fade_delay = STAMINA_CONFIG::FADE_DELAY
    end

    actual_rate = $game_player.stamina_rate
    @display_rate += (actual_rate - @display_rate) * 0.22
    @display_rate = actual_rate if (actual_rate - @display_rate).abs < 0.002

    active = $game_player.is_running || actual_rate < 1.0
    if active
      @target_opacity = 255
      @fade_delay = STAMINA_CONFIG::FADE_DELAY
    elsif @fade_delay > 0
      @fade_delay -= 1
      @target_opacity = 255
    else
      @target_opacity = 0
    end

    if @current_opacity < @target_opacity
      @current_opacity += STAMINA_CONFIG::FADE_IN_SPEED
      @current_opacity = @target_opacity if @current_opacity > @target_opacity
    elsif @current_opacity > @target_opacity
      @current_opacity -= STAMINA_CONFIG::FADE_SPEED
      @current_opacity = @target_opacity if @current_opacity < @target_opacity
    end
    self.opacity = @current_opacity
    refresh if Graphics.frame_count % 2 == 0
  end

  def dispose
    self.bitmap.dispose if self.bitmap && !self.bitmap.disposed?
    super
  end
end

# Scene_Map 已在主脚本中负责 Sprite_Stamina 的创建、更新和释放。
# 此处不再二次 alias，从而保证每帧只更新一次。
