#==============================================================================
# ■ Game_Temp
#==============================================================================
class Game_Temp
  attr_accessor :rgss_move, :dir_4
  alias rgss_init_temp initialize
  def initialize
    rgss_init_temp
    @rgss_move = false
    @dir_4 = false
  end
end

#==============================================================================
# ■ Game_Event
#==============================================================================
class Game_Event < Game_Character
  attr_reader :touch_4
  alias rgss_refresh refresh
  def refresh
    rgss_refresh
    @touch_4 = nil
    # ★ 171 关时不处理"禁止斜触发"
    return unless $game_switches[171]
    return if @page.nil?
    for list in @page.list
      if list.code == 108 or list.code == 408
        if list.parameters[0] =~ /禁止斜触发/
          @touch_4 = true
          break
        end
      end
    end
  end
end

#==============================================================================
# ■ Game_Player
#==============================================================================
class Game_Player < Game_Character
  #--------------------------------------------------------------------------
  # ● x / y / to_i（171 关时走原版）
  #--------------------------------------------------------------------------
  def x(f=nil)
    unless $game_switches[171]
      return @x.to_i if f.nil?
      return @x
    end
    return !f ? @x.to_i : @x
  end
  def y(f=nil)
    unless $game_switches[171]
      return @y.to_i if f.nil?
      return @y
    end
    return !f ? @y.to_i : @y
  end
  def to_i
    # 原版没有 to_i，171 关时不做任何事
    return unless $game_switches[171]
    @x = @x.to_i if @x.is_a?(Float)
    @y = @y.to_i if @y.is_a?(Float)
  end

  #--------------------------------------------------------------------------
  # ● 通行判定（171 关时走原版 passable?）
  #--------------------------------------------------------------------------
  def player_passable?(dir = @direction, px = @x, py = @y)
    unless $game_switches[171]
      return passable?(px.to_i, py.to_i, dir)
    end
    case dir
    when 8
      (py - 0.5).to_i == py.to_i or (passable?(px.to_i, py.to_i, 8) and
      passable?((px + 0.5).to_i, py.to_i, 8))
    when 2
      passable?(px.to_i, py.to_i, 2) and
      passable?((px + 0.5).to_i, py.to_i, 2)
    when 4
      (px - 0.5).to_i == px.to_i or (passable?(px.to_i, py.to_i, 4) and
      passable?(px.to_i, (py + 0.5).to_i, 4))
    when 6
      passable?(px.to_i, py.to_i, 6) and
      passable?(px.to_i, (py + 0.5).to_i, 6)
    when 1
      (player_passable?(4) and player_passable?(2, @x - 0.5)) or
      (player_passable?(2) and player_passable?(4, @x, @y + 0.5))
    when 3
      (player_passable?(6) and player_passable?(2, @x + 0.5)) or
      (player_passable?(2) and player_passable?(6, @x, @y + 0.5))
    when 7
      (player_passable?(4) and player_passable?(8, @x - 0.5)) or
      (player_passable?(8) and player_passable?(4, @x, @y - 0.5))
    when 9
      (player_passable?(6) and player_passable?(8, @x + 0.5)) or
      (player_passable?(8) and player_passable?(6, @x, @y - 0.5))
    end
  end

  #--------------------------------------------------------------------------
  # ● 接触事件启动判定（171 关时走原版）
  #--------------------------------------------------------------------------
  alias rgss_check_event_trigger_touch check_event_trigger_touch
  def check_event_trigger_touch(x, y)
    unless $game_switches[171]
      return rgss_check_event_trigger_touch(x, y)
    end
    result = false
    if $game_system.map_interpreter.running?
      return result
    end
    for event in $game_map.events.values
      if event.touch_4
        if (x - 0.5).to_i == x.to_i or
          (y - 0.5).to_i == y.to_i
          next
        end
      end
      if event.x == x.to_i and event.y == y.to_i and [1,2].include?(event.trigger)
        if not event.jumping? and not event.over_trigger?
          event.start
          result = true
        end
      end
    end
    return result
  end

  #--------------------------------------------------------------------------
  # ● 斜向接触事件判定（八方向专属，171 关时不会被调用）
  #--------------------------------------------------------------------------
  def player_check_event_trigger_touch(dir)
    case dir
    when 8
      check_event_trigger_touch(@x, @y - 1)
      if (@x + 0.5).to_i != @x.to_i
        check_event_trigger_touch(@x + 1, @y - 1)
      end
    when 2
      check_event_trigger_touch(@x, @y + 1)
      if (@x + 0.5).to_i != @x.to_i
        check_event_trigger_touch(@x + 1, @y + 1)
      end
    when 4
      check_event_trigger_touch(@x - 1, @y)
      if (@y + 0.5).to_i != @y.to_i
        check_event_trigger_touch(@x - 1, @y + 1)
      end
    when 6
      check_event_trigger_touch(@x + 1, @y)
      if (@y + 0.5).to_i != @y.to_i
        check_event_trigger_touch(@x + 1, @y + 1)
      end
    when 1
      check_event_trigger_touch(@x - 1, @y + 1)
      if (@x + 0.5).to_i != @x.to_i
        check_event_trigger_touch(@x + 1 - 1, @y + 1)
      end
      check_event_trigger_touch(@x, @y + 1)
      check_event_trigger_touch(@x - 1, @y)
      if (@y + 0.5).to_i != @y.to_i
        check_event_trigger_touch(@x - 1, @y + 1)
      end
    when 3
      check_event_trigger_touch(@x + 1, @y + 1)
      if (@x + 0.5).to_i != @x.to_i
        check_event_trigger_touch(@x + 2, @y + 1)
      end
      check_event_trigger_touch(@x, @y + 1)
      check_event_trigger_touch(@x + 1, @y)
      if (@y + 0.5).to_i != @y.to_i
        check_event_trigger_touch(@x + 1, @y + 1)
      end
    when 7
      check_event_trigger_touch(@x - 1, @y - 1)
      if (@x + 0.5).to_i != @x.to_i
        check_event_trigger_touch(@x + 1 - 1, @y - 1)
      end
      check_event_trigger_touch(@x, @y - 1)
      check_event_trigger_touch(@x - 1, @y)
      if (@y + 0.5).to_i != @y.to_i
        check_event_trigger_touch(@x - 1, @y - 1)
      end
    when 9
      check_event_trigger_touch(@x + 1, @y - 1)
      if (@x + 0.5).to_i != @x.to_i
        check_event_trigger_touch(@x + 2, @y - 1)
      end
      check_event_trigger_touch(@x, @y - 1)
      check_event_trigger_touch(@x + 1, @y)
      if (@y + 0.5).to_i != @y.to_i
        check_event_trigger_touch(@x + 1, @y - 1)
      end
    end
  end

  #--------------------------------------------------------------------------
  # ● 同位置的事件启动判定（171 关时走原版）
  #--------------------------------------------------------------------------
  alias rgss_check_event_trigger_here check_event_trigger_here
  def check_event_trigger_here(triggers)
    unless $game_switches[171]
      return rgss_check_event_trigger_here(triggers)
    end
    result = false
    if $game_system.map_interpreter.running?
      return result
    end
    for event in $game_map.events.values
      if triggers.include?(event.trigger) and
        ((event.x == @x.to_i and event.y == @y.to_i) or
        (!event.touch_4 and event.x == (@x + 0.5).to_i and event.y == @y.to_i) or
        (!event.touch_4 and event.x == @x.to_i and event.y == (@y + 0.5).to_i))
        if not event.jumping? and event.over_trigger?
          event.start
          result = true
        end
      end
    end
    return result
  end

  #--------------------------------------------------------------------------
  # ● 正面事件的启动判定（171 关时走原版）
  #--------------------------------------------------------------------------
  alias rgss_check_event_trigger_there check_event_trigger_there
  def check_event_trigger_there(triggers)
    unless $game_switches[171]
      return rgss_check_event_trigger_there(triggers)
    end
    result = false
    if $game_system.map_interpreter.running?
      return result
    end
    new_x = @x + (@direction == 6 ? 1 : @direction == 4 ? -1 : 0)
    new_y = @y + (@direction == 2 ? 1 : @direction == 8 ? -1 : 0)
    for event in $game_map.events.values
      if event.touch_4
        if (new_x - 0.5).to_i == new_x.to_i or
          (new_y - 0.5).to_i == new_y.to_i
          next
        end
      end
      if !player_passable? and triggers.include?(event.trigger) and
         ((event.x == new_x.to_i and event.y == new_y.to_i) or
          (!event.touch_4 and event.x == (new_x + 0.5).to_i and event.y == new_y.to_i) or
          (!event.touch_4 and event.x == new_x.to_i and event.y == (new_y + 0.5).to_i))
        if not event.jumping? and not event.over_trigger?
          event.start
          result = true
        end
      end
      next if event.touch_4
      case @direction
      when 2
        if triggers.include?(event.trigger) and
          ((event.x == @x.to_i - 1 and event.y == @y.to_i + 1) or
          (event.x == @x.to_i + 1 and event.y == @y.to_i + 1))
          if not event.jumping? and not event.over_trigger?
            event.start
            result = true
          end
        end
      when 4
        next if @x.to_i != (@x + 0.5).to_i
        if triggers.include?(event.trigger) and
          ((event.x == @x.to_i - 1 and event.y == @y.to_i - 1) or
          (event.x == @x.to_i - 1 and event.y == @y.to_i + 1))
          if not event.jumping? and not event.over_trigger?
            event.start
            result = true
          end
        end
      when 6
        next if @x.to_i != (@x + 0.5).to_i
        if triggers.include?(event.trigger) and
          ((event.x == @x.to_i + 1 and event.y == @y.to_i - 1) or
          (event.x == @x.to_i + 1 and event.y == @y.to_i + 1))
          if not event.jumping? and not event.over_trigger?
            event.start
            result = true
          end
        end
      when 8
        if triggers.include?(event.trigger) and
          ((event.x == @x.to_i - 1 and event.y == @y.to_i - 1) or
          (event.x == @x.to_i + 1 and event.y == @y.to_i - 1))
          if not event.jumping? and not event.over_trigger?
            event.start
            result = true
          end
        end
      end
    end
    if result == false
      if $game_map.counter?(new_x, new_y)
        new_x += (@direction == 6 ? 1 : @direction == 4 ? -1 : 0)
        new_y += (@direction == 2 ? 1 : @direction == 8 ? -1 : 0)
        for event in $game_map.events.values
          if event.touch_4
            if (new_x - 0.5).to_i == new_x.to_i or
              (new_y - 0.5).to_i == new_y.to_i
              next
            end
          end
          if triggers.include?(event.trigger) and
            ((event.x == new_x.to_i and event.y == new_y.to_i) or
            (!event.touch_4 and event.x == (new_x + 0.5).to_i and event.y == new_y.to_i) or
            (!event.touch_4 and event.x == new_x.to_i and event.y == (new_y + 0.5).to_i))
            if not event.jumping? and not event.over_trigger?
              event.start
              result = true
            end
          end
        end
      end
    end
    return result
  end

  #--------------------------------------------------------------------------
  # ● 八个方向移动（171 关时走原版）
  #--------------------------------------------------------------------------
  def move_up(turn_enabled = true)
    unless $game_switches[171]
      return super(turn_enabled)
    end
    if $game_temp.rgss_move
      to_i ; super ; return
    end
    if turn_enabled
      turn_up
    end
    if player_passable?(8)
      turn_up
      @y -= 0.5
      increase_steps
    else
      player_check_event_trigger_touch(8)
    end
  end

  def move_down(turn_enabled = true)
    unless $game_switches[171]
      return super(turn_enabled)
    end
    if $game_temp.rgss_move
      to_i ; super ; return
    end
    if turn_enabled
      turn_down
    end
    if player_passable?(2)
      turn_down
      @y += 0.5
      increase_steps
    else
      player_check_event_trigger_touch(2)
    end
  end

  def move_left(turn_enabled = true)
    unless $game_switches[171]
      return super(turn_enabled)
    end
    if $game_temp.rgss_move
      to_i ; super ; return
    end
    if turn_enabled
      turn_left
    end
    if player_passable?(4)
      turn_left
      @x -= 0.5
      increase_steps
    else
      player_check_event_trigger_touch(4)
    end
  end

  def move_right(turn_enabled = true)
    unless $game_switches[171]
      return super(turn_enabled)
    end
    if $game_temp.rgss_move
      to_i ; super ; return
    end
    if turn_enabled
      turn_right
    end
    if player_passable?(6)
      turn_right
      @x += 0.5
      increase_steps
    else
      player_check_event_trigger_touch(6)
    end
  end

  def move_lower_left
    unless $game_switches[171]
      return super
    end
    if $game_temp.rgss_move
      to_i ; super ; return
    end
    unless @direction_fix
      @direction = (@direction == 6 ? 4 : @direction == 8 ? 2 : @direction)
    end
    if player_passable?(1)
      @x -= 0.5
      @y += 0.5
      increase_steps
    else
      player_check_event_trigger_touch(1)
    end
  end

  def move_lower_right
    unless $game_switches[171]
      return super
    end
    if $game_temp.rgss_move
      to_i ; super ; return
    end
    unless @direction_fix
      @direction = (@direction == 4 ? 6 : @direction == 8 ? 2 : @direction)
    end
    if player_passable?(3)
      @x += 0.5
      @y += 0.5
      increase_steps
    else
      player_check_event_trigger_touch(3)
    end
  end

  def move_upper_left
    unless $game_switches[171]
      return super
    end
    if $game_temp.rgss_move
      to_i ; super ; return
    end
    unless @direction_fix
      @direction = (@direction == 6 ? 4 : @direction == 2 ? 8 : @direction)
    end
    if player_passable?(7)
      @x -= 0.5
      @y -= 0.5
      increase_steps
    else
      player_check_event_trigger_touch(7)
    end
  end

  def move_upper_right
    unless $game_switches[171]
      return super
    end
    if $game_temp.rgss_move
      to_i ; super ; return
    end
    unless @direction_fix
      @direction = (@direction == 4 ? 6 : @direction == 2 ? 8 : @direction)
    end
    if player_passable?(9)
      @x += 0.5
      @y -= 0.5
      increase_steps
    else
      player_check_event_trigger_touch(9)
    end
  end

  #--------------------------------------------------------------------------
  # ● 画面更新（171 关时走原版）
  #--------------------------------------------------------------------------
  alias rgss_update update
  def update
    unless $game_switches[171]
      rgss_update
      return
    end

    # 跑步逻辑
    unless $game_system.map_interpreter.running? or
           @move_route_forcing or $game_temp.message_window_showing
      if Input.press?(Input::SHIFT)
        if moving?
          if @move_speed != 3
            @move_speed = 3
            @character_name_run = @character_name
            @character_name = @character_name + "_slow"
          end
        end
      else
        if @move_speed != 4
          @move_speed = 4
          @character_name = @character_name_run if @character_name_run
        end
      end
    end

    # dir_4 为 true 时走原版 4 方向
    if $game_temp.dir_4
      rgss_update
      return
    end

    last_moving = moving?
    unless moving? or $game_system.map_interpreter.running? or
           @move_route_forcing or $game_temp.message_window_showing
      case Input.dir8
      when 1
        move_lower_left
      when 2
        move_down
      when 3
        move_lower_right
      when 4
        move_left
      when 6
        move_right
      when 7
        move_upper_left
      when 8
        move_up
      when 9
        move_upper_right
      end
    end
    last_real_x = @real_x
    last_real_y = @real_y
    super
    if @real_y > last_real_y and @real_y - $game_map.display_y > CENTER_Y
      $game_map.scroll_down(@real_y - last_real_y)
    end
    if @real_x < last_real_x and @real_x - $game_map.display_x < CENTER_X
      $game_map.scroll_left(last_real_x - @real_x)
    end
    if @real_x > last_real_x and @real_x - $game_map.display_x > CENTER_X
      $game_map.scroll_right(@real_x - last_real_x)
    end
    if @real_y < last_real_y and @real_y - $game_map.display_y < CENTER_Y
      $game_map.scroll_up(last_real_y - @real_y)
    end
    unless moving?
      if last_moving
        result = check_event_trigger_here([1,2])
        if result == false
          unless $DEBUG and Input.press?(Input::CTRL)
            if @encounter_count > 0
              @encounter_count -= 1
            end
          end
        end
      end
      if Input.trigger?(Input::C)
        check_event_trigger_here([0])
        check_event_trigger_there([0,1,2])
      end
    end
  end
end