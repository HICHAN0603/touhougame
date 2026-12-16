#==============================================================================
# ■ 阵型变量管理（使用变量24）
#==============================================================================

FORMATION_VARIABLE_ID = 24

def set_formation(formation_id)
  $game_variables[FORMATION_VARIABLE_ID] = formation_id
end

def clear_formation
  $game_variables[FORMATION_VARIABLE_ID] = 0
end

def current_formation_id
  return $game_variables[FORMATION_VARIABLE_ID] || 0
end

#==============================================================================
# ■ 阵型数据
#==============================================================================

# 阵型数据结构：
# [id, name, type, switch, state, var]
#   id: 阵型ID（唯一）
#   name: 显示名称
#   type: 2/3/4（双人/三人/四人）
#   switch: 对应开关（nil 表示自由阵）
#   state: 附加的状态ID（nil 表示无）
#   var: 变量24的值

FORMATION_DATA = [
  # 自由阵（每个类型一个）
  [0, "自由阵", 2, nil, nil, 0],    # 双人自由阵
  [22, "自由阵", 3, nil, nil, 22],   # 三人自由阵
  [23, "自由阵", 4, nil, nil, 23],   # 四人自由阵
  
  # 双人阵 (type=2)
  [1, "⑨之阵", 2, 176, 509, 1],#击败⑨
  [21, "鬼神阵", 2, 182, 529, 21],#第五章灵梦

  
  # 三人阵 (type=3)
  [8, "归园阵", 3, 184, 516, 8],#咲夜支线
  [10, "击缶阵", 3, 186, 518, 10],#帕秋莉入队
  [12, "绝对阵", 3, 188, 520, 12],
  [14, "霹雳阵", 3, 190, 522, 14],#19入队 A线限定
  [15, "七曜阵", 3, 191, 523, 15],#帕秋莉入队
  # 四人阵 (type=4)
  [2, "白刃阵", 4, 177, 510, 2],#妖梦入队
  [3, "百花阵", 4, 178, 511, 3],#击败幽香
  [4, "败焰阵", 4, 179, 512, 4],#蕾米对话
  [5, "背水阵", 4, 180, 513, 5],#美铃对话
  [6, "毒气阵", 4, 181, 514, 6],#击败没底薪
  [7, "凤凰阵", 4, 183, 515, 7],#妹红入队 B线限定
  [9, "虎穴阵", 4, 185, 517, 9],#击败星
  [11, "坚盾阵", 4, 187, 519, 11],#击败花花
  [13, "灵气阵", 4, 189, 521, 13],#灵梦相关
  [16, "闪灵阵", 4, 192, 524, 16],#小町支线
  [17, "死神阵", 4, 193, 525, 17],#小町支线
  [18, "迅雷阵", 4, 194, 526, 18],#文文入队
  [19, "燕矢阵", 4, 195, 527, 19],#铃仙支线
  [20, "诱敌阵", 4, 196, 528, 20],




]

# 按类型获取阵型列表
def get_formations_by_type(type)
  list = []
  for data in FORMATION_DATA
    list.push(data[0]) if data[2] == type
  end
  return list
end

# 获取阵型数据
def get_formation_data(id)
  for data in FORMATION_DATA
    return data if data[0] == id
  end
  return nil
end

# 获取当前人数对应的自由阵ID
def get_free_formation_id
  case $game_party.actors.size
  when 2 then return 0
  when 3 then return 22
  when 4 then return 23
  else return 0
  end
end

# 清除所有阵法状态 (509~529)
def clear_formation_states
  for actor in $game_party.actors
    for i in 509..529
      actor.remove_state(i) if actor.state?(i)
    end
  end
end

# 应用阵法（只设置变量，不附加状态）
def apply_formation(formation_id)
  data = get_formation_data(formation_id)
  return if data.nil?
  
  # 清除所有阵法状态
  clear_formation_states
  
  # 如果是自由阵，只清除状态，不附加
  if data[3].nil?  # switch == nil
    $game_variables[FORMATION_VARIABLE_ID] = 0
    return
  end
  
  # 只设置变量，状态在战斗开始时附加
  $game_variables[FORMATION_VARIABLE_ID] = data[5] || 0
end 
# 获取当前阵法名称
def get_current_formation_name
  id = $game_variables[FORMATION_VARIABLE_ID] || 0
  data = get_formation_data(id)
  return data.nil? ? "无" : data[1]
end

#==============================================================================
# ■ 阵型预览坐标（预览窗口内：x 0~368, y 0~376）
#==============================================================================

FORMATION_PREVIEW = {
  # 自由阵
  0 => [[60, 130], [40, 170]],
  22 => [[70, 130], [50, 170], [30, 210]],
  23 => [[90, 120], [70, 160], [50, 200], [30, 240]],
  
  # 双人阵（2个位置）
  1 => [[40, 130], [150, 170]],
  21 => [[40, 130], [40, 170]],
  
  
  # 三人阵（3个位置）
  8 => [[120, 100], [50, 190], [190, 190]],
  10 => [[30, 130], [30, 170], [120, 150]],
  12 => [[120, 130], [80, 150], [120, 180]],
  14 => [[100, 200], [160, 120], [190, 160]],
  15 => [[130, 100], [130, 140], [200, 190]],
  
  # 四人阵（4个位置）
  2 => [[30, 130], [30, 170], [60, 90], [60, 200]],#白刃
  3 => [[30, 130], [30, 180], [130, 130], [130, 180]],#百花
  4 => [[30, 150], [80, 100], [80, 150], [80, 200]],#败焰
  5 => [[40, 210], [80, 100], [90, 140], [150, 150]],#背水
  6 => [[30, 120], [30, 180], [70, 150], [100, 150]],#毒气
  7 => [[20, 150], [100, 80], [160, 150], [100, 220]],#凤凰
  9 => [[30, 140], [50, 200], [100, 200], [75, 150]],#虎穴
  11 => [[20, 150], [100, 100], [80, 150], [60, 200]],#坚盾
  13 => [[30, 140], [150, 140], [90, 80], [90, 200]],#灵气
  16 => [[30, 150], [30, 200], [80, 100], [80, 150]],#闪灵
  17 => [[30, 100], [30, 150], [80, 150], [90, 200]],#死神
  18 => [[30, 200], [50, 170], [80, 130], [120, 150]],#迅雷
  19 => [[25, 120], [50, 160], [75, 200], [100, 240]],#燕矢
  20 => [[20, 120], [30, 180], [50, 150], [150, 150]],#诱敌
}

#==============================================================================
# ■ Game_Party
#------------------------------------------------------------------------------
# 　处理同伴的类。
#==============================================================================

class Game_Party
  #--------------------------------------------------------------------------
  # ● 添加角色
  #--------------------------------------------------------------------------
  alias formation_add_actor add_actor
  def add_actor(actor_id)
    formation_add_actor(actor_id)
    free_id = get_free_formation_id
    apply_formation(free_id)
  end
  
  #--------------------------------------------------------------------------
  # ● 删除角色
  #--------------------------------------------------------------------------
  alias formation_remove_actor remove_actor
  def remove_actor(actor_id)
    formation_remove_actor(actor_id)
    free_id = get_free_formation_id
    apply_formation(free_id)
  end
end

#==============================================================================
# ■ Scene_Formation
#------------------------------------------------------------------------------
# 　处理阵法系统的类。
#==============================================================================

class Scene_Formation
  def main
    @bg_sprite = BG_Sprite.new(["Scene_Formation"])
    @bg_sprite.z = TouhouMenuLayers::BACKGROUND
    @title_window = Window_Formation_Title.new
    @type_window = Window_Formation_Type.new
    @list_window = Window_Formation_List.new
    @info_window = Window_Formation_Info.new
    @status_window = Window_Formation_Status.new
    @current_window = Window_Formation_Current.new  # ← 新增竖排窗口
    TouhouMenuLayers.set_windows([@title_window, @type_window, @list_window,
      @info_window, @status_window, @current_window])
    
    @list_window.info_window = @info_window
    @type_window.list_window = @list_window
    @type_window.info_window = @info_window
    
    @type_window.refresh
    @list_window.type_index = @type_window.index
    @list_window.refresh(@type_window.index)
    
    Graphics.transition
    
    loop do
      Graphics.update
      Input.update
      update
      break if $scene != self
    end
    
    Graphics.freeze
    

    @bg_sprite.dispose
    @title_window.dispose
    @type_window.dispose
    @list_window.dispose
    @info_window.dispose
    @status_window.dispose
    @current_window.dispose  # ← 新增
  end
  
  def update
    @title_window.update
    @type_window.update
    @list_window.update
    @info_window.update
    @status_window.update
    @current_window.update  # ← 新增
    
    if @type_window.active
      update_type
      return
    end
    
    if @list_window.active
      update_list
      return
    end
  end
  
  def update_type
    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      $scene = Scene_Menu.new(0)
      return
    end
    
    if Input.trigger?(Input::C)
      $game_system.se_play($data_system.decision_se)
      @type_window.active = false
      @list_window.active = true
      @list_window.type_index = @type_window.index
      @list_window.index = 0
      @list_window.refresh(@type_window.index)
      return
    end
  end
  
  def update_list
    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      @list_window.active = false
      @type_window.active = true
      return
    end
    
    if Input.trigger?(Input::C)
      if @list_window.type_enabled?
        $game_system.se_play($data_system.decision_se)
        formation_id = @list_window.get_formation_id
        apply_formation(formation_id)  # ← 使用 apply_formation
        @status_window.refresh
        @current_window.refresh       # ← 刷新竖排窗口
        $scene = Scene_Menu.new(0)
      else
        $game_system.se_play($data_system.buzzer_se)
      end
      return
    end
  end
end

#==============================================================================
# ■ Window_Formation_Title
#------------------------------------------------------------------------------
# 　阵法系统标题窗口
#==============================================================================

class Window_Formation_Title < Window_Base
  def initialize
    super(0, 0, 640, 72)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.contents.font.size = 24
    self.contents.font.color = system_color
    self.contents.draw_text(0, 4, contents.width, 32, "阵法系统", 1)
  end
end

#==============================================================================
# ■ Window_Formation_Current
#------------------------------------------------------------------------------
# 　竖排显示当前阵法名称
#==============================================================================

class Window_Formation_Current < Window_Base
  def initialize
    # 位置：x=160（类型窗口右侧），y=72（与类型窗口平齐）
    # 宽度：80（刚好到信息窗口左边缘），高度：144（与类型窗口平齐）
    super(160, 72, 80, 144)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.contents.font.size = 18
    refresh
  end
  
  def refresh
    self.contents.clear
    name = get_current_formation_name
    
    # 竖排显示（红色）
    self.contents.font.color = Color.new(255, 0, 0, 255)
    chars = name.split(//)
    start_y = 0
    for char in chars
      self.contents.draw_text(0, start_y, self.contents.width, 24, char, 1)
      start_y += 24
    end
  end
end
#==============================================================================
# ■ Window_Formation_Type
#------------------------------------------------------------------------------
# 　阵法类型选择窗口（双人/三人/四人）
#==============================================================================

class Window_Formation_Type < Window_Selectable
  attr_accessor :list_window
  attr_accessor :info_window
  
  def initialize
    super(0, 72, 160, 144)
    @types = ["双人阵", "三人阵", "四人阵"]
    @item_max = @types.size
    @column_max = 1
    self.contents = Bitmap.new(width - 32, height - 32)
    self.contents.font.size = 16
    self.active = true
    self.index = 0
    refresh
  end
  
  def refresh
    self.contents.clear
    for i in 0...@item_max
      draw_item(i)
    end
  end
  
  def draw_item(index)
    x = 4
    y = index * 32
    
    case index
    when 0
      enabled = $game_party.actors.size == 2
    when 1
      enabled = $game_party.actors.size == 3
    when 2
      enabled = $game_party.actors.size == 4
    else
      enabled = false
    end
    
    if enabled
      self.contents.font.color = normal_color
    else
      self.contents.font.color = disabled_color
    end
    self.contents.draw_text(x, y, contents.width - 8, 32, @types[index], 0)
  end
end

#==============================================================================
# ■ Window_Formation_List
#------------------------------------------------------------------------------
# 　阵法列表窗口（左侧下方）
#==============================================================================

class Window_Formation_List < Window_Selectable
  attr_accessor :info_window
  attr_accessor :type_index
  
  def initialize
    super(0, 216, 240, 264)
    @data = []
    @display_names = []
    @item_max = 0
    @type_index = 0
    self.contents = Bitmap.new(width - 32, height - 32)
    self.contents.font.size = 16
    self.active = false
    self.index = 0
    refresh(0)
  end
  
  def refresh(type_index)
    @type_index = type_index
    self.contents.clear
    
    @data = []
    @display_names = []
    
    type = type_index + 2
    formation_list = get_formations_by_type(type)
    
    if $game_party.actors.size == type
      for id in formation_list
        data = get_formation_data(id)
        next if data.nil?
        # 自由阵（switch=nil）始终显示，其他阵型需要对应开关打开才显示
        if data[3].nil? || $game_switches[data[3]]
          @data.push(id)
          @display_names.push(data[1])
        end
      end
    end
    
    @item_max = @data.size
    self.contents = Bitmap.new(width - 32, [@item_max * 32, 1].max * 32)
    self.contents.font.size = 16
    
    if @item_max == 0
      self.contents.font.color = disabled_color
      self.contents.draw_text(4, 0, contents.width - 8, 32, "当前人数无法使用此类型", 0)
    else
      for i in 0...@item_max
        draw_item(i)
      end
    end
    
    if @info_window != nil
      @info_window.refresh(get_selected_id, @item_max > 0)
    end
  end
  
  def draw_item(index)
    x = 4
    y = index * 32
    self.contents.font.color = normal_color
    self.contents.draw_text(x, y, contents.width - 8, 32, @display_names[index], 0)
  end
  
  def get_selected_id
    return nil if @data.empty?
    return @data[self.index]
  end
  
  def get_formation_id
    return @data[self.index] || 0
  end
  
  def type_enabled?
    return @item_max > 0
  end
  
  def update
    super
    if self.active && @info_window != nil
      @info_window.refresh(get_selected_id, @item_max > 0)
    end
  end
end

#==============================================================================
# ■ Window_Formation_Info
#------------------------------------------------------------------------------
# 　阵法信息显示窗口（右侧）
#==============================================================================

class Window_Formation_Info < Window_Base
  def initialize
    super(240, 72, 400, 408)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.contents.font.size = 16
    @animation_frame = 0
    @animation_count = 0
    @current_formation_id = nil
    @enabled = false
    refresh(nil, false)
  end
  
  def update
    super
    if @current_formation_id != nil
      @animation_count += 1
      if @animation_count >= 6
        @animation_count = 0
        @animation_frame = (@animation_frame + 1) % 4
        refresh(@current_formation_id, @enabled)
      end
    end
  end
  
  def refresh(formation_id, enabled = false)
    @current_formation_id = formation_id
    @enabled = enabled
    self.contents.clear
    
    if formation_id.nil?
      self.contents.font.color = disabled_color
      self.contents.draw_text(0, 100, contents.width, 32, "请选择阵法", 1)
      return
    end
    
    data = get_formation_data(formation_id)
    if data.nil?
      self.contents.font.color = disabled_color
      self.contents.draw_text(0, 100, contents.width, 32, "未知阵法", 1)
      return
    end
    
    name = data[1]
    
    self.contents.font.color = normal_color
    self.contents.font.size = 20
    self.contents.draw_text(0, 0, contents.width, 32, name, 1)
    
    if enabled
      self.contents.font.color = Color.new(100, 255, 100, 255)
      self.contents.draw_text(0, 30, contents.width, 24, "◆ 可装备", 1)
    else
      self.contents.font.color = Color.new(255, 100, 100, 255)
      self.contents.draw_text(0, 30, contents.width, 24, "◆ 人数不足，无法装备", 1)
    end
    
    self.contents.font.size = 16
    draw_formation_preview(formation_id)
    
    # 显示阵法效果
    self.contents.font.color = normal_color
    self.contents.draw_text(0, 260, contents.width, 32, "效果说明：", 0)
    
    if data[3].nil?
      self.contents.font.color = Color.new(200, 200, 200, 255)
      draw_wrapped_text(0, 280, contents.width, "无特殊效果")
    else
      self.contents.font.color = Color.new(255, 255, 150, 255)
      # 根据阵型ID显示不同描述
      case formation_id
      when 1
        text = "所有角色能力上升20%，但是由于受到⑨的影响，似乎用完之后拿不到经验了……"
      when 2
        text = "所有角色力量上升10%，攻击上升5%，但是魔力下降10%，适合短兵相接的战斗。"
      when 3
        text = "所有角色所有属性上升3%，且免疫速度和灵巧下降，适合赏花季节摆布的阵法。"
      when 4
        text = "所有角色命中上升12%，但是回避下降12%的阵法，免疫点燃状态，似乎是气急败坏了应该叫败火阵。"
      when 5
        text = "所有角色基础属性上升8%，但是双防下降12%，四个人终于可以被称作“阵”了。"
      when 6
        text = "所有角色免疫中毒的阵法，多亏了铃兰小姐的帮助呢~"
      when 7
        text = "所有角色最大生命上升12%，且免疫病气。不过不死鸟和凤凰好像不是一种东西吧……"
      when 8
        text = "所有角色的双防上升12%的阵法，也许是爱丽丝所铸下的人偶天险吧。"
      when 9
        text = "所有角色灵巧上升20%，不入虎穴焉得虎子。"
      when 10
        text = "所有角色的力量和魔力上升5%，攻击上升10%，且免疫力量和魔力下降，但是最大灵力下降10%。鲍信肘击先肘充钱少的再肘官阶低的。"
      when 11
        text = "所有角色的物理防御上升16%，白狼天狗坚不可摧的战线。"
      when 12
        text = "所有角色的力量魔力上升18%，速度灵巧上升8%，但是闪避率下降50%，叽里咕噜啥呢干就完了。"
      when 13
        text = "所有角色的最大灵力上升12%，真羡慕巫女小姐拿灵力当血条的能力啊~"
      when 14
        text = "所有角色命中率上升28%，但是魔力力量下降12%，且免疫黑暗状态，这下总算能打中人了。"
      when 15
        text = "所有角色增加50%的七曜抗性，但是速度和灵巧下降15%。不动的大图书馆的美德。"
      when 16
        text = "所有角色力量魔力灵巧下降10%，但是速度上升22%，闪避上升12%，到全世界任何一个地方跑得都是最快的。"
      when 17
        text = "所有角色的魔法防御上升16%，同时物理防御下降16%，且免疫死亡状态。摆这个阵法时也许能体会到摸鱼的日常。"
      when 18
        text = "所有角色速度上升12%，且免疫速度下降，在此过程中也许能领悟到风林火山的奥义。"
      when 19
        text = "所有角色速度和灵巧上升8%，燕子也许真能当暗器用。"
      when 20
        text = "所有角色生命和灵力下降10%，但是免疫睡眠麻痹眩晕混乱了，诱敌深入，出奇制胜。"
      when 21
        text = "所有角色生命和灵力下降10%，但是免疫睡眠麻痹眩晕混乱了，诱敌深入，出奇制胜。"
      else
        text = "所有角色除了最大生命和灵力以外属性均上升10%，但是回避下降20%，为什么不能用钱役鬼通神……"
      end
      draw_wrapped_text(0, 280, contents.width, text)
    end
  end
  
  def draw_formation_preview(formation_id)
    self.contents.font.color = system_color
    self.contents.draw_text(0, 60, contents.width, 32, "阵型站位：", 0)
    
    positions = FORMATION_PREVIEW[formation_id]
    return if positions.nil?
    
    actors = $game_party.actors
    
    for i in 0...positions.size
      actor = actors[i]
      break if actor.nil?
      
      x = positions[i][0]
      y = positions[i][1]
      
      draw_actor_graphic_right(actor, x, y, @animation_frame)
      self.contents.font.color = normal_color
      self.contents.font.size = 14
      self.contents.draw_text(x - 8, y + 36, 64, 20, actor.name, 1)
    end
  end
  
  def draw_actor_graphic_right(actor, x, y, frame = 0)
    begin
      bitmap = RPG::Cache.character(actor.character_name, actor.character_hue)
      cell_width = bitmap.width / 4
      cell_height = bitmap.height / 4
      row = 2
      col = frame % 4
      src_rect = Rect.new(col * cell_width, row * cell_height, cell_width, cell_height)
      self.contents.blt(x, y - 2, bitmap, src_rect)
    rescue
      self.contents.fill_rect(x, y, 32, 32, Color.new(100, 100, 255, 200))
      self.contents.font.color = Color.new(255, 255, 255, 255)
      self.contents.font.size = 12
      self.contents.draw_text(x, y, 32, 32, "?", 1)
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 自动换行绘制文字
  #     x, y : 起始坐标
  #     width : 最大宽度
  #     text : 要绘制的文字
  #     line_height : 行高（默认32）
  #--------------------------------------------------------------------------
  def draw_wrapped_text(x, y, width, text, line_height = 32)
    self.contents.font.size = 16
    chars = text.split(//)
    line = ""
    current_x = x
    current_y = y
    
    for char in chars
      test_line = line + char
      test_width = self.contents.text_size(test_line).width
      
      if test_width > width
        self.contents.draw_text(current_x, current_y, width, line_height, line, 0)
        line = char
        current_y += line_height
      else
        line = test_line
      end
    end
    
    if line != ""
      self.contents.draw_text(current_x, current_y, width, line_height, line, 0)
    end
  end
end

#==============================================================================
# ■ Window_Formation_Status
#------------------------------------------------------------------------------
# 　阵法状态显示窗口（底部）
#==============================================================================

class Window_Formation_Status < Window_Base
  def initialize
    super(0, 480, 640, 64)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.contents.font.size = 16
    refresh
  end
  
  def refresh
    self.contents.clear
    
    self.contents.font.color = system_color
    self.contents.draw_text(0, 0, 120, 32, "当前阵法：")
    self.contents.font.color = normal_color
    
    name = get_current_formation_name
    self.contents.draw_text(90, 0, 160, 32, name, 0)
    
    self.contents.font.color = system_color
    self.contents.draw_text(260, 0, 80, 32, "队员：")
    self.contents.font.color = normal_color
    
    names = ""
    for i in 0...$game_party.actors.size
      break if i >= 4
      names += $game_party.actors[i].name
      names += "  " if i < $game_party.actors.size - 1
    end
    names = "无" if names == ""
    self.contents.draw_text(320, 0, 280, 32, names, 0)
  end
end