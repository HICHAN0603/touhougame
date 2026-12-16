# 增加一些可以在事件里面直接调用的脚本方法 2010 12 08
# 以后可以直接调用的方法都会加到这里

# 不少功能对跟随队员也有效
# 请用get_character(-队员站位)获得跟随队员

# 自动移动到目的地 2011 11 17
# this_event.force_move_toward=[x,y]
# 或
# this_event.force_move_toward=event(目标事件id)
# 此事件的"靠近角色"移动方式将会变成以给定的目标坐标或事件为目的地移动
# 使用后不会自动消除，要清除目的地请设定this_event.force_move_toward=nil
# this_event.arrived?为true时说明已经到达目的地

# $suspend_auto_move_party_actors = true
# 暂时停止角色跟随，跟随角色不会消失只是不动

# 强制设置跳跃位置 $force_jump=[x偏移,y偏移] 2011 10 16
# 设定一次后只能用一次

# 强制下次设定移动路线的对象 $force_route_chara_id=角色id 2011 11 03
# 设定一次后只能用一次

# 增加状态方法
# add_state_battler(battler_ord,state_id)
# battler_ord: 角色站位排序，负数表示敌人
# state_id: 要增加的状态id

# 去除状态方法
# remove_state_battler(battler_ord,state_id)
# battler_ord: 角色站位排序，负数表示敌人
# state_id: 要去除的状态id

# 根据站位取得角色对象，返回可操作的角色
# get_ord_battler(battler_ord)
# battler_ord: 角色站位排序，负数表示敌人

# 全队援护判断
# party_has_assist(assist_id)
# party_has_assist(assist_id)为真时代表队伍中有人带有assist_id号援护

# 单体援护判断
# actor_has_assist(actor_order,assist_id)
# actor_has_assist(actor_order,assist_id)为真时说明第actor_order号角色带有assist_id号援护
  
# 同步角色和事件
# synchronize(order,pos) #同步事件与当前队伍中序号为order的角色,pos==true时同时同步位置
                                #order为1时代表队长，为0时取消同步。同步包括角色图和名称，切换地图后失效。
# synchronize("name") #同步事件与名字为name的角色，包括角色图和名称，切换地图后失效

# 锁定角色图z坐标
# value: 锁定的z坐标值，为nil时取消锁定
# 现在也可以使用注释来触发 2011 11 17
# 第一行注释Lock Sprite Z，第二行注释为锁定的Z坐标值
# lock_sprite_z(value)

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

# 现在也可以使用注释来触发此功能 2011 11 17
# 注释第一行为"切换地图时清除独立开关"
# 第二行为要清除的开关，比如要清除A/C/D开关就写"ACD"

# 附加设定：取得/设定事件独立开关
# event.get_self_switches(switch_name)
# event.set_self_switches(switch_name,value)

#==============================================================================
# ■ Interpreter
#------------------------------------------------------------------------------
# 　执行事件命令的解释器。本类在 Game_System 类
# 与 Game_Event 类的内部使用。
#==============================================================================
#class Interpreter
  
  #--------------------------------------------------------------------------
  # ● 同步事件与角色
  #      when "left"
  #      @character_direction = 4
  #    when "right"
  #      @character_direction = 6
  #    when "up"
  #      @character_direction = 8
  #    when "down"
  #      @character_direction = 2

  #--------------------------------------------------------------------------
  def synchronize(order,pos = false,direction=nil)
    this_event.synchronize(order,pos,direction)
  end
  
  #--------------------------------------------------------------------------
  # ● 取得当前地图事件列表，返回对应的事件
  #--------------------------------------------------------------------------
  def event(id)
    return nil unless $game_map.is_a?(Game_Map)
    if @map_id == $game_map.map_id
      return $game_map.events[id]
    else
      return nil
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 锁定角色图z坐标
  # value: 锁定的z坐标值，为nil时取消锁定
  # 现在也可以使用注释来触发
  # 第一行注释Lock Sprite Z，第二行注释为锁定的Z坐标值
  #--------------------------------------------------------------------------
  def lock_sprite_z(value)
    this_event.lock_sprite_z = value
  end
  
  #--------------------------------------------------------------------------
  # ● 由站位取得角色方法
  #--------------------------------------------------------------------------
  def get_ord_battler(battler_ord)
    if battler_ord > 0
      size = $game_party.actors.size
      if battler_ord > size
        battler = $game_party.followers[battler_ord-size-1]
      else
        battler = $game_party.actors[battler_ord-1]
      end
    elsif battler_ord <0
      battler = $game_troop.enemies[-battler_ord-1]
    end
    return battler
  end
  #--------------------------------------------------------------------------
  # ● 由取得角色站位方法
  #--------------------------------------------------------------------------
  def get_battler_ord(battler)
    if battler.is_a?(Game_Actor)
      ord = $game_party.ordinal(battler)
    else
      ord = $game_troop.ordinal(battler)
    end
    return ord
  end
  #--------------------------------------------------------------------------
  # ● 增加状态方法
  #--------------------------------------------------------------------------
  def add_state_battler(battler_ord,state_id)
    get_ord_battler(battler_ord).add_state(state_id)
  end
  #--------------------------------------------------------------------------
  # ● 去除状态方法
  #--------------------------------------------------------------------------
  def remove_state_battler(battler_ord,state_id)
    get_ord_battler(battler_ord).remove_state(state_id)
  end
 
  #--------------------------------------------------------------------------
  # ● 援护判断
  #--------------------------------------------------------------------------
  def party_has_assist(assist_id)
    for i in 0...$game_party.actors.size
      return true if assist_id == $game_party.using_assist[i]
    end
    return false
  end
  
  #--------------------------------------------------------------------------
  # ● 援护判断
  #--------------------------------------------------------------------------
  def actor_has_assist(actor_id,assist_id)
    for i in 0...$game_party.actors.size
      return true if assist_id == $game_party.using_assist[i] and $game_party.actors[i].id == actor_id
    end
    return false
  end  
  
  #### 地图保存相关： 
# 相关脚本：Game_Map  
  
  #--------------------------------------------------------------------------
  # ● 设置后台保存地图，设置之后下一次切换地图前会保存当前地图
  # num : 保存地图的编号,不一定是数字也可以是文本什么的
  #--------------------------------------------------------------------------
  def save_back_map(num)    
    #标记地图保存
    $game_system.map_save_flag = num
  end    
  #--------------------------------------------------------------------------
  # ● 后台地图初始设置。
  #    载入一个新地图，同时保存当前地图为第num个后台地图
  # map_id  : 要载入地图的ID
  # position_set : 角色新位置
  # num : 保存地图的编号，不一定为数字可以为任何标记符
  # direction ：角色新朝向，2、4、6、8分别表示下、左、右、上
  #--------------------------------------------------------------------------
  def new_back_map(map_id,num,position_set=[0,0],direction = nil)
    $game_system.map_temp = {} if $game_system.map_temp.nil?
    $game_system.map_temp[num] = {} if $game_system.map_temp[num].nil?
    $game_system.map_temp[num]["game_map_backup"] = $game_map
    $game_system.map_temp[num]["game_player_backup"] = $game_player
    $game_system.map_temp[num]["game_characters_backup"] = $game_party.characters.clone
    for i in 0...$game_party.characters.size
      $game_party.characters[i] = $game_party.characters[i].clone
    end
    $game_system.map_temp[num]["game_move_list_backup"] = $game_party.move_list.clone
    for i in 0...$game_party.move_list.size
      $game_party.move_list[i] = $game_party.move_list[i].clone unless $game_party.move_list[i].nil?
    end
    $game_system.map_temp[num]["game_system_map_interpreter_backup"] = $game_system.map_interpreter
    unless map_id.nil?
      $game_map = Game_Map.new
      $game_map.setup(map_id)  
      $game_player = $game_player.clone 
      unless position_set.nil?
        # 设置主角位置
        $game_player.moveto(position_set[0], position_set[1])
        # 矫正主角姿势
        $game_player.straighten
      end
      unless direction.nil?
        # 设置主角朝向
        case direction
        when 2  # 下
          $game_player.turn_down
        when 4  # 左
          $game_player.turn_left
        when 6  # 右
          $game_player.turn_right
        when 8  # 上
          $game_player.turn_up
        end
      end
      $game_system.map_interpreter = Interpreter.new(0, true)
      $scene.spriteset.dispose
      $scene.spriteset = Spriteset_Map.new
    end
  end

  #--------------------------------------------------------------------------
  # ● 载入一个后台保存的地图并替换掉前景地图。
  # num : 保存地图的编号，不一定为数字可以为任何标记符
  #--------------------------------------------------------------------------
  def load_back_map(num)
    return if $game_system.map_temp.nil?
    return if $game_system.map_temp[num].nil?
    unless $game_system.map_save_flag.nil?
      num = $game_system.map_save_flag
      $game_system.map_save_flag = nil
      new_back_map(nil,num,nil) 
    end
    $game_map = $game_system.map_temp[num]["game_map_backup"]
    #$game_player.moveto($game_system.map_temp[num]["game_player_backup"].x,$game_system.map_temp[num]["game_player_backup"].y)
    $game_player = $game_system.map_temp[num]["game_player_backup"]
    $game_party.characters = $game_system.map_temp[num]["game_characters_backup"]
    $game_party.move_list = $game_system.map_temp[num]["game_move_list_backup"]
    $game_system.map_interpreter = $game_system.map_temp[num]["game_system_map_interpreter_backup"] 
    $scene.spriteset.dispose
    $scene.spriteset = Spriteset_Map.new
  end  
  
  #--------------------------------------------------------------------------
  # ● 删除后台保存的地图
  # num : 保存地图的编号
  #--------------------------------------------------------------------------
  def delete_save_map(num)
    return if $game_system.map_temp.nil?
    return if $game_system.map_temp[num].nil?
    for key in $game_system.map_temp[num].keys
      $game_system.map_temp[num][key] = nil
    end
    $game_system.map_temp[num] = nil
  end
#end

#==============================================================================
# ■ Game_System
#------------------------------------------------------------------------------
# 　处理系统附属数据的类。也可执行诸如 BGM 管理之类的功能。本类的实例请参考
# $game_system 。
#==============================================================================

class Game_System
  attr_accessor :map_temp
  attr_accessor :map_save_flag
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
  alias savemap_setup_zunk20110224 setup
  def setup(map_id)
    unless $game_system.map_save_flag.nil?
      num = $game_system.map_save_flag
      $game_system.map_save_flag = nil
      new_back_map(map_id,num,nil) 
      return
    end
    savemap_setup_zunk20110224(map_id)
  end
end


#==============================================================================
# ■ Game_Party
#------------------------------------------------------------------------------
# 　处理同伴的类。包含金钱以及物品的信息。本类的实例
# 请参考 $game_party。
#==============================================================================

class Game_Party
  #--------------------------------------------------------------------------
  # ● 定义实例变量
  #--------------------------------------------------------------------------
  attr_accessor :characters
  attr_accessor :move_list
end


#==============================================================================
# ■ Game_Character (分割定义 1)
#------------------------------------------------------------------------------
# 　处理角色的类。本类作为 Game_Player 类与 Game_Event
# 类的超级类使用。
#==============================================================================

class Game_Character
  attr_accessor :lock_sprite_z
end

#==============================================================================
# ■ Game_Event
#------------------------------------------------------------------------------
# 　处理事件的类。条件判断、事件页的切换、并行处理、执行事件功能
# 在 Game_Map 类的内部使用。
#==============================================================================

class Game_Event < Game_Character
  #--------------------------------------------------------------------------
  # ● 同步事件与角色
  #--------------------------------------------------------------------------
  def synchronize(order,pos=false,direction=nil)
    if order <= 0 #取消同步
      self.name = @event.name
      self.character_name = @page.graphic.character_name
      self.character_hue = @page.graphic.character_hue
      self.direction = @page.graphic.direction
      return
    end
    if order.is_a?(Numeric)
      if order<=3
        actor = $game_party.actors[order-1]
      else
        actor = $game_party.followers[order-4]
      end
      group = $game_party.actors+$game_party.followers
      actor = group[order-1]
      if pos
        if order == 1
          chara = $game_player
        else
          chara = $game_party.return_char(order-2)
        end
      end
    else
      for i in 1...$game_actors.data.size
        if $game_actors[i].name == order
          actor = $game_actors[i]
          break
        end
      end
    end
    if actor.nil?
      return
    end
    self.name = actor.name
    self.character_name = actor.character_name
    self.character_hue = actor.character_hue
    if pos
      self.moveto(chara.x,chara.y)
      self.direction = chara.direction
    end
    unless direction.nil?
      self.direction=direction
    end
  end
end