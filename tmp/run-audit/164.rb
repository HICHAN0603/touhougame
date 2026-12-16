# 事件视野系统 2010 09 11 Zunk

# 2011 07 13 增加了远离角色设定
# 相关脚本：·Game_Character 2

#使用方式：

#  事件视野初始化：
#  在事件中运行脚本
#  this_event.set_sight(视野最大距离，视野角度,视角是否用弧度表示（默认用角度表示）)

# 例：this_event.set_sight(5,30) #事件的视野会覆盖其前方最远为5格，顶角为30度的扇形区域

#  事件视野检查：
#  利用条件分歧检查下面脚本的返回值
#  this_event.can_see_target?(目标事件或其id，留空表示目标是玩家)

# 例：this_event.can_see_target? #玩家角色进入视野后该脚本会返回true

#  事件追击设置（可选）：
#  在事件中运行脚本
#  this_event.set_trace(最大追击时间,追击速度加成,是否启动自动追击,是否启动追击移动(默认为否))

#  用途：
#       最大追击时间:设定一个计数器，当目标离开视野后这个计数器会不停减少，方便持续追击
#       设定为-1表示敌人会无限追击

#       追击速度加成：追击时事件移动速度的增加量

#       自动追击: 启动时，在随机移动或者自定义移动中的事件在发现玩家角色后会自动进行追击
#                 必须先设定最大追击帧数

#  事件追击倒计时：
#  在事件中运行脚本
#  this_event.tracing?

#  用途：如果事件在追击中，就返回true，否则返回false

#启动追击移动: 
# 启动时，事件的“向玩家移动”模式不会包含随机移动，只会直接靠近玩家
#  this_event.trace_on = true #启动
#  this_event.trace_on = false #关闭



# 附加设定：切换地图时清除独立开关

# 在事件中运行脚本this_event.切换地图时清除独立开关 = true
# 则该事件的独立开关在切换地图时都会被关闭

# 也可以指定要清除开关的数组
# 例如，在事件中运行脚本this_event.切换地图时清除独立开关 = ["A","B"]
# 则该事件的独立开关A与B在切换地图时会被关闭
# 一共有"A","B","C","D"四个开关

# 若不要此功能，在同一事件中运行this_event.切换地图时清除独立开关 = false即可

# 附加设定：取得/设定事件独立开关
# event.get_self_switches(switch_name)
# event.set_self_switches(switch_name,value)

#######################################################################
EVENT_SIGHT_SETS ={}
# 事件视野统一初始化设置
# 可以指定一整类事件的统一设置，方便调整
# 使用方式：
#  在事件中运行脚本代替以上的所有初始化脚本
#  this_event.use_sight_set(设置集名称)

#例:
#EVENT_SIGHT_SETS["八云紫"] =
#{
#"最大视野" => 5,
#"视野角度" => 60,
#"视角是否用弧度表示" => false,
#"最大追击时间" => 120,
#"追击速度加成" => 2,
#"是否启动自动追击" => true,
#"是否启动追击移动" => true,
#"逃离角色移动"=> false
#}

EVENT_SIGHT_SETS["怪物1"] =
{
"最大视野" => 5,
"视野角度" => 90,
"视角是否用弧度表示" => false,
"最大追击时间" => 120,
"追击速度加成" => 1,
"是否启动自动追击" => true,
"是否启动追击移动" => true,
"逃离角色移动"=> false
}


EVENT_SIGHT_SETS["怪物"] =
{
"最大视野" => 12,
"视野角度" => 1,
"视角是否用弧度表示" => false,
"最大追击时间" => -1,
"追击速度加成" => 2.4,
"是否启动自动追击" => true,
"是否启动追击移动" => true,
"逃离角色移动"=> false
}

EVENT_SIGHT_SETS["机器"] =
{
"最大视野" => 8,
"视野角度" => 3,
"视角是否用弧度表示" => false,
"最大追击时间" => -1,
"追击速度加成" => 2,
"是否启动自动追击" => true,
"是否启动追击移动" => true,
"逃离角色移动"=> false
}

EVENT_SIGHT_SETS["观察者"] =
{
"最大视野" => 4,
"视野角度" => 1,
"视角是否用弧度表示" => false,
"最大追击时间" => 120,
"追击速度加成" => 3,
"是否启动自动追击" => true,
"是否启动追击移动" => true,
"逃离角色移动"=> false
}

EVENT_SIGHT_SETS["海盗船"] =
{
"最大视野" => 6,
"视野角度" => 360,
"视角是否用弧度表示" => false,
"最大追击时间" => 40,
"追击速度加成" => 0,
"是否启动自动追击" => true,
"是否启动追击移动" => true,
"逃离角色移动"=> true
}

EVENT_SIGHT_SETS["战列舰基拉哈特"] =
{
"最大视野" => 6,
"视野角度" => 360,
"视角是否用弧度表示" => false,
"最大追击时间" => 40,
"追击速度加成" => 2,
"是否启动自动追击" => true,
"是否启动追击移动" => true,
"逃离角色移动"=> true
}

EVENT_SIGHT_SETS["森罗佣兵"] =
{
"最大视野" => 4,
"视野角度" => 180,
"视角是否用弧度表示" => false,
"最大追击时间" => 100,
"追击速度加成" => 1.8,
"是否启动自动追击" => true,
"是否启动追击移动" => true,
"逃离角色移动"=> false
}

#==============================================================================
# ■ Game_Event
#------------------------------------------------------------------------------
# 　处理事件的类。条件判断、事件页的切换、并行处理、执行事件功能
# 在 Game_Map 类的内部使用。
#==============================================================================

class Game_Event < Game_Character
  
  attr_accessor :sight #可视距离
  attr_accessor :visual_angle #最大视角
  attr_reader   :trace_time #最大追击时间
  attr_reader   :trace_timer #追击计时器
  attr_accessor :trace_on    #追击模式开关
  attr_reader   :auto_trace  #自动追击开关
  attr_reader   :trace_speed_bonus  #追击速度加成
  attr_accessor :切换地图时清除独立开关 ####和Scene_Map的修改配合使用
  attr_accessor :set_key
  
  #--------------------------------------------------------------------------
  # ● 设置视野
  #--------------------------------------------------------------------------
  def set_sight(sight,visual_angle,is_rad = false)
    @sight = sight.abs
    unless is_rad
      @visual_angle = visual_angle.abs / 180.0 * Math::PI
    else
      @visual_angle = visual_angle.abs
    end
    @trace_time = trace_time
  end
  
  #--------------------------------------------------------------------------
  # ● 判断目标是否在视野内
  #--------------------------------------------------------------------------
  def can_see_target?(enemy = $game_player)
    return false if @sight.nil? or @visual_angle.nil?  
    if enemy.is_a?(Numeric)
      return false unless $game_map.is_a?(Game_Map)
      if @map_id == $game_map.map_id
        enemy = $game_map.events[enemy]
      else
        return false
      end
    end
    
    dx = enemy.x - self.x
    dy = enemy.y - self.y
    
    return false if dx.abs > @sight or dy.abs > @sight
    return false if (dx**2 + dy**2 > @sight**2)
    
    #unless dx == 0
      angle = Math.atan2(dy,dx)
    #else
    #  return true if dy == 0 and dx == 0
    #  angle = PI/2 if dx == 0
    #end
    case @direction
    when 2 #下
      angle -= (Math::PI/2)
    when 4 #左
      angle -= (Math::PI)
    when 6 #右
    when 8 #上
      angle += (Math::PI/2)
    end
   # while angle > Math::PI or angle < -Math::PI
   #   angle -= (2*Math::PI) if angle > Math::PI
   #   angle += (2*Math::PI) if angle < -Math::PI
   # end  
    
    if angle < @visual_angle and angle > -@visual_angle
      unless @set_key.nil?
        use_sight_set(@set_key)
      end
      @trace_timer = @trace_time
      return true
    else
      return false
    end
    
  end
  
  #--------------------------------------------------------------------------
  # ● 设置追击
  #--------------------------------------------------------------------------
  def set_trace(trace_time,trace_speed_bonus,auto_trace,away_from_player = false)
    @trace_time = trace_time
    @trace_speed_bonus = trace_speed_bonus
    @auto_trace = auto_trace
    @away_from_player = away_from_player
  end  
  
  #--------------------------------------------------------------------------
  # ● 统一设置
  #--------------------------------------------------------------------------
  def use_sight_set(set_key)
    return if EVENT_SIGHT_SETS[set_key].nil?
    @set_key = set_key
    set = EVENT_SIGHT_SETS[@set_key]
    set_sight(set["最大视野"],set["视野角度"],set["视角是否用弧度表示"])
    set_trace(set["最大追击时间"],set["追击速度加成" ],set["是否启动自动追击" ])
    @trace_on = set["是否启动追击移动"]
    @away_from_player = set["逃离角色移动"]
    return
  end
  
  #--------------------------------------------------------------------------
  # ● 是否追击中
  #--------------------------------------------------------------------------
  def tracing?
    if @trace_timer.nil?
      return false 
    end
    if @trace_timer > 0 or @trace_timer == -1
      return true
    else
      return false
    end
  end    
  
  #--------------------------------------------------------------------------
  # ● 追击
  #--------------------------------------------------------------------------  
   def trace
    if @trace_timer.nil?
      return false 
    end
    if tracing?
      if @old_speed.nil?
        @old_speed = @move_speed
        @old_move_frequency = @move_frequency
        @move_speed = @old_speed + @trace_speed_bonus
        @move_frequency = 6 # 最高频率
      end
      if @old_move_type.nil? and @auto_trace == true
        @old_move_type = @move_type
        if @away_from_player == true
          @move_type = 4 # 远离玩家
        else
          @move_type = 2 # 接近玩家
        end
      end
    else
      unless @old_speed.nil?
        @move_speed = @old_speed 
        @move_frequency = @old_move_frequency
        @old_speed = nil
        @old_move_frequency = nil
      end
      if not @old_move_type.nil? and @auto_trace == true
        @move_type = @old_move_type
        @old_move_type = nil
      end
    end
    @trace_timer -= 1 if @trace_timer > 0
  end     
  
  #--------------------------------------------------------------------------
  # ● 移动类型 : 接近
  #--------------------------------------------------------------------------
  def move_type_toward_player
    unless @force_move_toward.nil?
      if @force_move_toward.is_a?(Array)
        sx = @x - @force_move_toward[0]
        sy = @y - @force_move_toward[1]
      else
        sx = @x - @force_move_toward.x
        sy = @y - @force_move_toward.y
      end
    else
      # 求得与主角的坐标差
      sx = @x - $game_player.x
      sy = @y - $game_player.y
    end
    # 求得差的绝对值
    abs_sx = sx > 0 ? sx : -sx
    abs_sy = sy > 0 ? sy : -sy
    unless @trace_on == true
      # 如果纵横共计离开 20 个元件
      if sx + sy >= 20
        # 随机
        move_random
        return
      end
      # 随机 0～5 的分支
      case rand(6)
      when 0..3  # 接近主角
        move_toward_player
      when 4  # 随机
        move_random
      when 5  # 前进一步
        move_forward
      end
    else
      move_toward_player
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 移动类型 : 远离
  #--------------------------------------------------------------------------
  def move_type_away_from_player
    unless @force_move_toward.nil?
      if @force_move_toward.is_a?(Array)
        sx = @x - @force_move_toward[0]
        sy = @y - @force_move_toward[1]
      else
        sx = @x - @force_move_toward.x
        sy = @y - @force_move_toward.y
      end
    else
      # 求得与主角的坐标差
      sx = @x - $game_player.x
      sy = @y - $game_player.y
    end
    # 求得差的绝对值
    abs_sx = sx > 0 ? sx : -sx
    abs_sy = sy > 0 ? sy : -sy
    unless @trace_on == true
      # 如果纵横共计离开 20 个元件
      if sx + sy >= 20
        # 随机
        move_random
        return
      end
      # 随机 0～5 的分支
      case rand(6)
      when 0..3  # 接近主角
        move_away_from_player
      when 4  # 随机
        move_random
      when 5  # 前进一步
        move_forward
      end
    else
      move_away_from_player
    end
  end

  
  #--------------------------------------------------------------------------
  # ● 更新画面
  #--------------------------------------------------------------------------
  def update
    super
    trace
    if auto_trace == true and not trace_time.nil?
      can_see_target?
    end
    # 自动启动事件判定
    check_event_trigger_auto
    # 并行处理有效的情况下
    if @interpreter != nil
      # 不在执行中的场合的情况下
      unless @interpreter.running?
        # 设置事件
        @interpreter.setup(@list, @event.id)
      end
      # 更新解释器
      @interpreter.update
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 清除独立开关
  #--------------------------------------------------------------------------
  def clear_switches
    # 事件 ID 有效的情况下
    if @id > 0
      if @切换地图时清除独立开关.is_a?(Array)
        switch_set = @切换地图时清除独立开关
      else
        switch_set = ["A","B","C","D"]
      end
      for i in switch_set
        # 生成独立开关键
        key = [$game_map.map_id, @id, i]
        # 更改独立开关
        $game_self_switches[key] = false
      end
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 取得独立开关
  # 设置方式：get_self_switches("A")
  #--------------------------------------------------------------------------
  def get_self_switches(switch_name)
    # 事件 ID 有效的情况下
    if @id > 0
      # 生成独立开关键
      key = [$game_map.map_id, @id, switch_name]
      # 取得独立开关
      return $game_self_switches[key]
    end
    return nil
  end  

  
  #--------------------------------------------------------------------------
  # ● 设置独立开关
  # 设置方式：set_self_switches("A",true)
  #--------------------------------------------------------------------------
  def set_self_switches(switch_name,value)
    # 事件 ID 有效的情况下
    if @id > 0
      # 生成独立开关键
      key = [$game_map.map_id, @id, switch_name]
      # 更改独立开关
      $game_self_switches[key] = value
      $game_map.need_refresh = true
    end
  end  
end

#==============================================================================
# ■ Interpreter (分割定义 1)
#------------------------------------------------------------------------------
# 　执行事件命令的解释器。本类在 Game_System 类
# 与 Game_Event 类的内部使用。
#==============================================================================

class Interpreter
  #--------------------------------------------------------------------------
  # ● 返回呼叫的事件
  #--------------------------------------------------------------------------  
  def this_event
    return nil unless $game_map.is_a?(Game_Map)
    if @map_id == $game_map.map_id
      return $game_map.events[@event_id]
    else
      return nil
    end
  end
end

#==============================================================================
# ■ Game_Map
#------------------------------------------------------------------------------
# 　处理地图的类。包含卷动以及可以通行的判断功能。
# 本类的实例请参考 $game_map 。
#==============================================================================

class Game_Map
  #--------------------------------------------------------------------------
  # ● 设置
  #     map_id : 地图 ID
  #--------------------------------------------------------------------------
  alias sight_setup_zunk20100911 setup
  def setup(map_id)
    ###################
    # 清除独立开关
    unless @events.nil?
      for event in @events
        if event[1].切换地图时清除独立开关 != false and event[1].切换地图时清除独立开关 != nil
          event[1].clear_switches
        end
      end
    end
    ###################
    sight_setup_zunk20100911(map_id)
  end
end

#==============================================================================
# ■ Game_Event - 视野初始化恢复与明雷接触保护
#------------------------------------------------------------------------------
#  1. 即使独立开关 A 已开启，也会从事件所有页面恢复 use_sight_set 配置。
#  2. 明雷接触启动后保持锁定，玩家离开一格前不会重复启动。
#==============================================================================
class Game_Event < Game_Character
  alias sight_guard_initialize initialize
  def initialize(map_id, event)
    sight_guard_initialize(map_id, event)
    restore_sight_configuration
    @sight_contact_lock = false
  end

  # 从所有事件页读取初始化脚本，避免第二页直接启用时丢失追踪参数。
  def restore_sight_configuration
    return if @event == nil || @event.pages == nil
    sight_key = nil
    clear_switch_setting = nil
    for page in @event.pages
      script_text = ""
      for command in page.list
        if command.code == 355 || command.code == 655
          script_text += command.parameters[0].to_s + "\n"
        end
      end
      if sight_key == nil &&
         script_text =~ /use_sight_set\s*\(\s*["']([^"']+)["']\s*\)/
        sight_key = $1
      end
      if script_text =~ /切换地图时清除独立开关\s*=\s*false/
        clear_switch_setting = false
      elsif script_text =~ /切换地图时清除独立开关\s*=\s*\[([^\]]*)\]/
        clear_switch_setting = $1.scan(/[ABCD]/)
      end
    end
    use_sight_set(sight_key) unless sight_key == nil
    unless clear_switch_setting == nil
      @切换地图时清除独立开关 = clear_switch_setting
    end
  end

  def sight_enemy_event?
    return !@set_key.nil? || (!@sight.nil? && !@auto_trace.nil?)
  end

  alias sight_guard_start start
  def start
    # 只拦截由视野系统管理的接触类事件。
    if sight_enemy_event? && @sight_contact_lock && [1, 2].include?(@trigger)
      return
    end
    was_starting = @starting
    sight_guard_start
    if sight_enemy_event? && !was_starting && @starting &&
       [1, 2].include?(@trigger)
      @sight_contact_lock = true
    end
  end

  def update_sight_contact_lock
    return unless @sight_contact_lock
    return if $game_system.map_interpreter.running?
    distance = (@x - $game_player.x).abs + (@y - $game_player.y).abs
    # 玩家与敌人至少间隔一格后，才允许下一次有效接触。
    @sight_contact_lock = false if distance > 1
  end

  alias sight_guard_update update
  def update
    sight_guard_update
    update_sight_contact_lock
  end
end
