#==============================================================================
# 〓 移植 RPGmaker MV 自寻路 〓  <XP>  Transplant: 芯☆淡茹水
#==============================================================================
# 〓 脚本命令 〓
# --------------------------------------------------------------------------
# 1，改变自寻路侦测范围 => 事件 - 脚本 ： change_search_limit(limit)
#    limit :侦测范围限制，默认 12 。
#
#    *侦测范围越大，智能越高，但耗帧也越高*
#
# --------------------------------------------------------------------------
# 2，开始自寻路 => 事件 - 脚本 ： start_self_seeking(id, x, y)
#    id :自寻路对象的ID。（角色为 -1）
#    x  :目标地点 X 坐标。
#    y  :目标地点 Y 坐标。
#
# 例1: 角色自寻路到坐标 X：22； Y：15  => start_self_seeking(-1, 22, 15)
# 例2: 8 号事件自寻路到坐标 X：34； Y：2  => start_self_seeking(8, 34, 2)
#==============================================================================
module XdRs_Ss
  #--------------------------------------------------------------------------
  #角色在自寻路中，按方向键是否打断自寻路？（是：true ；否：false）
  Interrupt_Player = false
end
#==============================================================================
class Game_System
  #--------------------------------------------------------------------------
  attr_accessor :search_limit
  #--------------------------------------------------------------------------
  alias xr_mv_initialize initialize
  def initialize
    xr_mv_initialize
    @search_limit = 12
  end
end
#==============================================================================
class Game_Map
  #--------------------------------------------------------------------------
  def distance(x1, y1, x2, y2)
    return delta_x(x1, x2).abs + delta_y(y1, y2).abs
  end
  #--------------------------------------------------------------------------
  def loop_horizontal?
    return false
  end
  #--------------------------------------------------------------------------
  def loop_vertical?
    return false
  end
  #--------------------------------------------------------------------------
  def delta_x(x1, x2)
    result = x1 - x2
    if loop_horizontal? && result.abs > width / 2
      result += result < 0 ? width : -width
    end
    return result
  end
  #--------------------------------------------------------------------------
  def delta_y(y1, y2)
    result = y1 - y2
    if loop_vertical? && result.abs > height / 2
      result += result < 0 ? height : -height
    end
    return result
  end
end
#==============================================================================
class Game_Character
  #--------------------------------------------------------------------------
  alias xr_mv_initialize initialize
  def initialize
    xr_mv_initialize
    interrupt_self_seeking
  end
  #--------------------------------------------------------------------------
  def delta_x_from(x)
    return $game_map.delta_x(@x, x)
  end
  #--------------------------------------------------------------------------
  def delta_y_from(y)
    return $game_map.delta_y(@y, y)
  end
  #--------------------------------------------------------------------------
  def interrupt_self_seeking
    @old_direction = @seeking_count = 0
    @target_land_x = nil
    @target_land_y = nil
  end
  #--------------------------------------------------------------------------
  def is_self_seeking?
    return @target_land_x && @target_land_y
  end
  #--------------------------------------------------------------------------
  def start_self_seeking(x, y)
    @target_land_x = x
    @target_land_y = y
  end
  #--------------------------------------------------------------------------
  alias xr_mvc_update update
  def update
    is_self_seeking? && !jumping? && !moving? && update_self_seeking
    xr_mvc_update
  end
  #--------------------------------------------------------------------------
  def update_self_seeking
    direction = find_direction
    if direction > 0 
      move_straight(direction) 
      update_seeking_count(direction)
    else
      interrupt_self_seeking
      check_event_for_stop
    end
  end
  #--------------------------------------------------------------------------
  def check_event_for_stop
    dx = @direction == 6 ? 1 : @direction == 4 ? -1 : 0
    dy = @direction == 2 ? 1 : @direction == 8 ? -1 : 0
    check_event_trigger_touch(@x+dx, @y+dy)
  end
  #--------------------------------------------------------------------------
  def update_seeking_count(d)
    @seeking_count = @old_direction == d ? @seeking_count + 1 : 0
    @old_direction = d if @old_direction != d
    @seeking_count >= 40 && !passable?(@x, @y, d) && interrupt_self_seeking
  end
  #--------------------------------------------------------------------------
  def move_straight(d)
    @direction = d
    passable?(@x, @y, d) ? move_forward : check_event_for_stop
  end
  #--------------------------------------------------------------------------
  def find_direction
    return 0 if @x == @target_land_x && @y == @target_land_y
    goal_x = @target_land_x; goal_y = @target_land_y
    map_width = $game_map.width
    node_list = []; open_list = []; closed_list = []
    start = {}; best = start
    start[:parent] = nil; start[:x] = @x; start[:y] = @y; start[:g] = 0
    start[:xr] = $game_map.distance(start[:x], start[:y], goal_x, goal_y);
    node_list.push(start)
    open_list.push(start[:y] * map_width + start[:x])
    while node_list.size > 0
      best_index = 0
      node_list.size.times do |i|
        best_index = i if node_list[i][:xr] < node_list[best_index][:xr]
      end
      current = node_list[best_index]
      x1 = current[:x]; y1 = current[:y]
      pos1 = y1 * map_width + x1
      g1 = current[:g]
      node_list.delete(current)
      open_list.delete(pos1)
      closed_list << pos1
      if current[:x] == goal_x && current[:y] == goal_y
        best = current
        break
      end
      next if g1 >= $game_system.search_limit
      4.times do |j|
        direction = 2 + j * 2
        x2 = x1 + (direction == 6 ? 1 : direction == 4 ? -1 : 0)
        y2 = y1 + (direction == 2 ? 1 : direction == 8 ? -1 : 0)
        pos2 = y2 * map_width + x2
        next if closed_list.include?(pos2) || !passable?(x1, y1, direction)
        g2 = g1 + 1
        index2 = open_list.index(pos2)
        if index2 == nil || g2 < node_list[index2][:g]
          if index2 != nil
            neighbor = node_list[index2]
          else
            neighbor = {}; node_list << neighbor; open_list << pos2
          end
          neighbor[:parent] = current
          neighbor[:x] = x2
          neighbor[:y] = y2
          neighbor[:g] = g2
          neighbor[:xr] = g2 + $game_map.distance(x2, y2, goal_x, goal_y)
          if !best || neighbor[:xr] - neighbor[:g] < best[:xr] - best[:g]
             best = neighbor
          end
        end
      end
    end
    node = best
    while node[:parent] && node[:parent] != start
      node = node[:parent]
    end
    delta_x1 = $game_map.delta_x(node[:x], start[:x])
    delta_y1 = $game_map.delta_y(node[:y], start[:y])
    if delta_y1 > 0
      return 2
    elsif delta_x1 < 0
      return 4
    elsif delta_x1 > 0
      return 6
    elsif delta_y1 < 0
      return 8
    end
    delta_x2 = delta_x_from(goal_x)
    delta_y2 = delta_y_from(goal_y)
    if delta_x2.abs > delta_y2.abs
      return delta_x2 > 0 ? 4 : 6
    elsif delta_y2 != 0
      return delta_y2 > 0 ? 8 : 2
    end
    return 0
  end
end
#==============================================================================
class Game_Player < Game_Character
  #--------------------------------------------------------------------------
  def can_player_interrupt?
    return is_self_seeking? && Input.dir8 > 0 && XdRs_Ss::Interrupt_Player
  end
  #--------------------------------------------------------------------------
  alias xr_mv_update update
  def update
    can_player_interrupt? && interrupt_self_seeking
    xr_mv_update
  end
end
#==============================================================================
class Interpreter
  #--------------------------------------------------------------------------
  def change_search_limit(limit=12)
    $game_system.search_limit = [limit, 1].max
  end
  #--------------------------------------------------------------------------
  def start_self_seeking(id, x, y)
    obj = id == -1 ? $game_player : $game_map.events[id]
    obj && obj.start_self_seeking(x, y)
  end
end
#==============================================================================
#==============================================================================