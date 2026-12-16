#==============================================================================
# 本脚本来自www.66RPG.com，使用和转载请保留此信息
#============================================================================== 

# ————————————————————————————————————

# ▼▲▼ XRXS_MP 6. 环形菜单 ▼▲▼
# by 和希

###############################################################################
# 环形菜单脚本（中文注释版）
# writen by 和希
# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
# ▽导入
# １．在脚本编辑器的Main的前一个位置进行插入操作，然后将本脚本复制到新的页里
# ２．Window_RingMenu最开始的７个RPG::Cache.icon("") 的 "" 的中的图标作用在右边
#     的说明里标注了分别是什么项目的，可以根据需要进行修改
#     （最下方禁止使用项目的图标建议使用类似“φ”的图标）
#     （译者按：就是原图标上多一个横杠或是斜杠的图片）
# ３．类常量定义最下方的 SE_STARTUP = "" 的 "" 的中是打开菜单时的音效的名字
#
###############################################################################
#==============================================================================
# ■ Window_Menu_Info
#------------------------------------------------------------------------------
#  显示金钱和魔晶石数量的小窗口
#==============================================================================
class Window_Menu_Info < Window_Base
  #--------------------------------------------------------------------------
  # ● 初始化对象
  #--------------------------------------------------------------------------
  def initialize
    super(0, 0, 160, 96)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.opacity = 200           # 半透明背景
    self.back_opacity = 200
    refresh
  end

  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear
    
    # 金钱
    gold = $game_party.gold
    self.contents.font.color = Color.new(255, 215, 0)  # 金色
    self.contents.draw_text(0, 0, 120, 28, "金钱：" + gold.to_s)
    
    # 魔晶石
    stone = $game_variables[25] rescue 0
    self.contents.font.color = Color.new(150, 200, 255)  # 淡蓝色
    self.contents.draw_text(0, 28, 120, 28, "魔晶石：" + stone.to_s)
  end
  
  #--------------------------------------------------------------------------
  # ● 更新
  #--------------------------------------------------------------------------
  def update
    super
    # 如果数值变化，刷新显示
    # 简单起见，每次 update 都刷新（开销很小）
    refresh
  end
end

#==============================================================================
# ■ Window_RingMenu
#------------------------------------------------------------------------------
# 　显示环形菜单画面
#==============================================================================
class Window_RingMenu < Window_Base

  #--------------------------------------------------------------------------
  # ○ 类常量定义
  #--------------------------------------------------------------------------

  # 打开菜单使用的帧数，数字越小打开菜单时速度越快
  STARTUP_FRAMES =  15
  # 切换选项时使用的帧数，数字越小切换选项速度越快
  MOVING_FRAMES = 5
  # 主环半径（单位：象素）
  MAIN_RING_R = 40
  # 子环半径（单位：象素）
  SUB_RING_R = 80

  # 定义各种图标，以便之后使用
  # 主环图标（3个大类）
  ICON_BATTLE = RPG::Cache.icon("menu_battle")
  ICON_SYSTEM = RPG::Cache.icon("menu_system")
  ICON_SAVE   = RPG::Cache.icon("menu_save")

  # 战斗组图标（4项）
  ICON_ITEM   = RPG::Cache.icon("menu_item")
  ICON_SKILL  = RPG::Cache.icon("menu_skill")
  ICON_EQUIP  = RPG::Cache.icon("menu_equip")
  ICON_STATUS = RPG::Cache.icon("menu_state")

  # 系统组图标（4项）
  ICON_FORMATION = RPG::Cache.icon("menu_formation")
  ICON_TASK      = RPG::Cache.icon("menu_task")
  ICON_LVUP      = RPG::Cache.icon("menu_lvup")
  ICON_MONSTER   = RPG::Cache.icon("menu_monster")

  # 存档组图标（4项）
  ICON_SAVE_GAME = RPG::Cache.icon("menu_save_system")
  ICON_END       = RPG::Cache.icon("menu_end")
  ICON_EXTRA     = RPG::Cache.icon("050-Skill07")
  ICON_SETTING   = RPG::Cache.icon("menu_setting")

  ICON_DISABLE= RPG::Cache.icon("046-Skill03")               # 禁止使用项目的图标

  # 打开菜单时的音效
  SE_STARTUP = "se_pause"

  # 定义各种状态时的赋值。
  MODE_START = 1  # 动画开始时
  MODE_WAIT  = 2  # 待机中
  MODE_MOVER = 3  # 顺时针旋转（往右）
  MODE_MOVEL = 4  # 逆时针旋转（往左）
  MODE_SUB   = 5  # 子环模式
  MODE_SUB_MOVER = 6  # 子环顺时针旋转
  MODE_SUB_MOVEL = 7  # 子环逆时针旋转

  #--------------------------------------------------------------------------
  # ○ 定义实例变量
  #--------------------------------------------------------------------------
  attr_accessor :index
  attr_accessor :main_index
  attr_accessor :sub_index
  attr_accessor :mode
  attr_reader   :layer

  #--------------------------------------------------------------------------
  # ● 菜单配置数据
  #--------------------------------------------------------------------------
  def setup_menu_data
    @main_data = [
      {
        :name => "战斗", :icon => ICON_BATTLE,
        :items => [
          { :name => "物品", :icon => ICON_ITEM, :scene => Scene_Item, :need_actor => false },
          { :name => "特技", :icon => ICON_SKILL, :scene => Scene_Skill, :need_actor => true },
          { :name => "装备", :icon => ICON_EQUIP, :scene => Scene_Equip, :need_actor => true },
          { :name => "状态", :icon => ICON_STATUS, :scene => Scene_Status, :need_actor => true }
        ]
      },
      {
        :name => "系统", :icon => ICON_SYSTEM,
        :items => [
          { :name => "阵法", :icon => ICON_FORMATION, :scene => Scene_Formation, :need_actor => false },
          { :name => "任务", :icon => ICON_TASK, :scene => Scene_Task, :need_actor => false },
          { :name => "加点", :icon => ICON_LVUP, :scene => Scene_Lvup, :need_actor => false },
          { :name => "怪物图鉴", :icon => ICON_MONSTER, :scene =>Scene_MonsterBook, :need_actor => false }
        ]
      },
      {
        :name => "存档", :icon => ICON_SAVE,
        :items => [
          { :name => "存档", :icon => ICON_SAVE_GAME, :scene => Scene_Save, :need_actor => false },
          { :name => "结束", :icon => ICON_END, :scene => Scene_End, :need_actor => false },
          { :name => "读档", :icon => ICON_EXTRA, :scene => Scene_Load, :need_actor => false },
          { :name => "设置", :icon => ICON_SETTING, :scene => Scene_Setting, :need_actor => false }
        ]
      }
    ]
    @main_count = @main_data.size
  end

  #--------------------------------------------------------------------------
  # ● 初始化对象
  #--------------------------------------------------------------------------
  def initialize( center_x, center_y )
    super(0, 0, 640, 480)
    self.contents = Bitmap.new(width-32, height-32)
    self.opacity = 0
    self.back_opacity = 0

    setup_menu_data

    s1 = $data_system.words.item
    s2 = $data_system.words.skill
    s3 = $data_system.words.equip
    s4 = "状态"
    s5 = "储存"
    s6 = "结束"
    @commands = [ s1, s2, s3, s4, s5, s6 ]
    @index = 0
    @main_index = 0
    @sub_index = 0
    @mode = MODE_START
    @layer = :main  # :main 或 :sub

    @items = [ ICON_ITEM, ICON_SKILL, ICON_EQUIP, ICON_STATUS, ICON_SAVE_GAME, ICON_END ]
    @disabled = [ false, false, false, false, false, false ]
    # Use one center for all frames and layers, including the fully open ring.
    icons = @main_data.collect { |group| [group[:icon]] + group[:items].collect { |item| item[:icon] } }.flatten
    margin_x = SUB_RING_R + (icons.collect { |icon| icon.width }.max + 1) / 2
    margin_y = SUB_RING_R + (icons.collect { |icon| icon.height }.max + 1) / 2
    @cx = [[center_x - 16, margin_x].max, contents.width - margin_x].min
    @cy = [[center_y - 16, margin_y].max, contents.height - margin_y].min

    # 初始化动画
    setup_move_start

    # 刷新
    refresh
  end

  #--------------------------------------------------------------------------
  # ● 刷新画面
  #--------------------------------------------------------------------------
  def update
    super
    # 动画更新
    case @mode
    when MODE_START, MODE_MOVER, MODE_MOVEL, MODE_SUB_MOVER, MODE_SUB_MOVEL
      @steps -= 1
      if @steps < 1
        @mode = MODE_WAIT
      end
    end
    refresh
  end

  #--------------------------------------------------------------------------
  # ● 画面描绘（刷新）
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear

    if @layer == :main
      refresh_main
    else
      refresh_sub
    end

    # 指令名描绘
    draw_selected_name
  end

  #--------------------------------------------------------------------------
  # ● 描绘主环
  #--------------------------------------------------------------------------
  def refresh_main
    d1 = 2.0 * Math::PI / @main_count
    d2 = 1.0 * Math::PI / STARTUP_FRAMES
    r = MAIN_RING_R - 1.0 * MAIN_RING_R * @steps / STARTUP_FRAMES if @mode == MODE_START

    for i in 0...@main_count
      j = i - @main_index
      if @mode == MODE_START
        d = d1 * j + d2 * @steps
        r_temp = MAIN_RING_R - 1.0 * MAIN_RING_R * @steps / STARTUP_FRAMES
      elsif @mode == MODE_MOVER or @mode == MODE_MOVEL
        d2_temp = d1 / MOVING_FRAMES
        d2_temp *= -1 if @mode == MODE_MOVER
        d = d1 * j + d2_temp * @steps
        r_temp = MAIN_RING_R
      else
        d = d1 * j
        r_temp = MAIN_RING_R
      end
      x = @cx + ( r_temp * Math.sin( d ) ).to_i
      y = @cy - ( r_temp * Math.cos( d ) ).to_i

      icon = @main_data[i][:icon]
      opacity = (i == @main_index) ? 255 : 128
      draw_icon(x, y, icon, opacity)
    end
  end

  #--------------------------------------------------------------------------
  # ● 描绘子环
  #--------------------------------------------------------------------------
=begin
  def refresh_sub
    # 主环变暗
    d1 = 2.0 * Math::PI / @main_count
    for i in 0...@main_count
      j = i - @main_index
      d = d1 * j
      x = @cx + ( MAIN_RING_R * Math.sin( d ) ).to_i
      y = @cy - ( MAIN_RING_R * Math.cos( d ) ).to_i
      icon = @main_data[i][:icon]
      opacity = (i == @main_index) ? 128 : 64
      draw_icon(x, y, icon, opacity)
    end

    # 子环
    items = @main_data[@main_index][:items]
    count = items.size
    angle_step = 360.0 / count

    # ★★★ 计算动画偏移（用弧度）★★★
    offset_rad = 0.0
    if @mode == MODE_SUB_MOVER or @mode == MODE_SUB_MOVEL
      d2_rad = (angle_step * Math::PI / 180) / MOVING_FRAMES
      d2_rad *= -1 if @mode == MODE_SUB_MOVER
      offset_rad = d2_rad * @steps
    end

    for i in 0...count
      # 计算当前项与选中项的索引差
      index_diff = i - @sub_index
      
      # 角度：选中项在正上方（-90度，因为RMXP的y轴向下）
      
      angle_rad = Math::PI / 2 + index_diff * (angle_step * Math::PI / 270) + offset_rad
      
      if @mode == MODE_START
        progress = 1.0 - @steps.to_f / STARTUP_FRAMES
        progress = 1.0 if progress > 1.0
        progress = 0.0 if progress < 0.0
        r_temp = MAIN_RING_R + (SUB_RING_R - MAIN_RING_R) * progress
      else
        r_temp = SUB_RING_R
      end
      
      x = @cx + ( r_temp * Math.sin( angle_rad ) ).to_i
      y = @cy - ( r_temp * Math.cos( angle_rad ) ).to_i

      icon = items[i][:icon]
      opacity = (i == @sub_index) ? 255 : 128
      draw_icon(x, y, icon, opacity)
    end
  end
=end
def draw_dimmed_main_ring
  # 主环变暗
  d1 = 2.0 * Math::PI / @main_count
  for i in 0...@main_count
    j = i - @main_index
    d = d1 * j
    x = @cx + ( MAIN_RING_R * Math.sin( d ) ).to_i
    y = @cy - ( MAIN_RING_R * Math.cos( d ) ).to_i
    icon = @main_data[i][:icon]
    opacity = (i == @main_index) ? 128 : 64
    draw_icon(x, y, icon, opacity)
  end

end

def refresh_sub
  draw_dimmed_main_ring
  # 子环
  items = @main_data[@main_index][:items]
  count = items.size
  angle_step = 360.0 / count

  # ★★★ 展开动画：计算进度和旋转偏移 ★★★
  progress = 0.0
  rotate_offset = 0.0
  if @mode == MODE_START
    progress = 1.0 - @steps.to_f / STARTUP_FRAMES
    progress = 1.0 if progress > 1.0
    progress = 0.0 if progress < 0.0
    # 从 -90 度旋转到 0 度（顺时针旋转出现）
    rotate_offset = -90 * (1 - progress)
  end

  # 子环旋转切换动画偏移
  offset_rad = 0.0
  if @mode == MODE_SUB_MOVER or @mode == MODE_SUB_MOVEL
    d2_rad = (angle_step * Math::PI / 180) / MOVING_FRAMES
    d2_rad *= -1 if @mode == MODE_SUB_MOVER
    offset_rad = d2_rad * @steps
  end

  for i in 0...count
    index_diff = i - @sub_index
    
    # ★★★ 角度 = 正上方(90°) + 索引差 × 步长 + 展开旋转偏移 + 切换偏移 ★★★
    angle_rad = (90 + angle_step * index_diff + rotate_offset) * Math::PI / 180 + offset_rad
    
    # 半径：展开时从主环半径过渡到子环半径
    if @mode == MODE_START
      r_temp = MAIN_RING_R + (SUB_RING_R - MAIN_RING_R) * progress
    else
      r_temp = SUB_RING_R
    end
    
    x = @cx + ( r_temp * Math.sin( angle_rad ) ).to_i
    y = @cy - ( r_temp * Math.cos( angle_rad ) ).to_i

    icon = items[i][:icon]
    opacity = (i == @sub_index) ? 255 : 128
    draw_icon(x, y, icon, opacity)
  end
end
  #--------------------------------------------------------------------------
  # ● 描绘图标
  #--------------------------------------------------------------------------
  def draw_icon(x, y, icon, opacity)
    rect = Rect.new(0, 0, icon.width, icon.height)
    self.contents.blt(x - icon.width/2, y - icon.height/2, icon, rect, opacity)
  end

  #--------------------------------------------------------------------------
  # ● 描绘选中项名称
  #--------------------------------------------------------------------------
  def draw_selected_name
    if @layer == :main
      name = @main_data[@main_index][:name]
    else
      items = @main_data[@main_index][:items]
      name = items[@sub_index][:name]
    end
    draw_ring_name(name)
  end

  def draw_ring_name(name)
    rect = Rect.new(@cx - 272, @cy + 24, self.contents.width-32, 32)
    self.contents.font.size = 20
    self.contents.font.color = Color.new(255, 255, 255, 200)
    self.contents.draw_text(rect, name, 1)
  end

  #--------------------------------------------------------------------------
  # ● 项目无效化
  # index : 项目编号
  #--------------------------------------------------------------------------
  def disable_item(index)
    @disabled[index] = true
  end

  #--------------------------------------------------------------------------
  # ○ 初始化动画准备
  #--------------------------------------------------------------------------
  def setup_move_start
    @mode = MODE_START
    @steps = STARTUP_FRAMES
    if SE_STARTUP != nil and SE_STARTUP != ""
      Audio.se_play("Audio/SE/" + SE_STARTUP, 80, 100)
    end
  end

  #--------------------------------------------------------------------------
  # ○ 回转动画准备（主环）
  #--------------------------------------------------------------------------
def setup_move_move(mode)
  if mode == MODE_MOVER
    @main_index -= 1
    @main_index = @main_count - 1 if @main_index < 0
  elsif mode == MODE_MOVEL
    @main_index += 1
    @main_index = 0 if @main_index >= @main_count
  else
    return
  end
  @mode = mode
  @steps = MOVING_FRAMES
end
  #--------------------------------------------------------------------------
  # ○ 子环切换动画准备
  #--------------------------------------------------------------------------
  def setup_sub_move(delta)
    items = @main_data[@main_index][:items]
    @sub_index -= delta
    if @sub_index < 0
      @sub_index = items.size - 1
    elsif @sub_index >= items.size
      @sub_index = 0
    end
    if delta < 0
      @mode = MODE_SUB_MOVEL
    else
      @mode = MODE_SUB_MOVER
    end
    @steps = MOVING_FRAMES
  end

  #--------------------------------------------------------------------------
  # ○ 切换到子环
  #--------------------------------------------------------------------------
  def switch_to_sub
    @layer = :sub
    @sub_index = 0
    @mode = MODE_START
    @steps = MOVING_FRAMES
    refresh
  end

  #--------------------------------------------------------------------------
  # ○ 切换到主环
  #--------------------------------------------------------------------------
  def switch_to_main
    @layer = :main
    @mode = MODE_WAIT
    refresh
  end

  #--------------------------------------------------------------------------
  # ○ 获取选中的子项
  #--------------------------------------------------------------------------
  def get_selected_item
    items = @main_data[@main_index][:items]
    return items[@sub_index]
  end

  #--------------------------------------------------------------------------
  # ○ 获取选中的场景
  #--------------------------------------------------------------------------
  def get_selected_scene
    return get_selected_item[:scene]
  end

  #--------------------------------------------------------------------------
  # ○ 判断是否在动画中
  #--------------------------------------------------------------------------
  def animation?
    return @mode != MODE_WAIT
  end
end


#==============================================================================
# ■ Window_RingMenuStatus
#------------------------------------------------------------------------------
# 　显示环形菜单画面下同伴状态的窗口。
#   本窗口定义与Window_MenuStatus雷同
#==============================================================================

class Window_RingMenuStatus < Window_Selectable
  #--------------------------------------------------------------------------
  # ● 初始化对象
  #--------------------------------------------------------------------------
  def initialize
    super(60, 64, 232, 352)
    self.contents = Bitmap.new(width - 32, height - 32)
    refresh
    self.active = false
    self.index = -1
  end

  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear
    @item_max = $game_party.actors.size
    for i in 0...$game_party.actors.size
      x = 80
      y = 80 * i
      actor = $game_party.actors[i]
      draw_actor_graphic(actor, x - 40, y + 80)
      draw_actor_name(actor, x, y + 24)
    end
  end

  #--------------------------------------------------------------------------
  # ● 刷新光标矩形
  #--------------------------------------------------------------------------
  def update_cursor_rect
    if @index < 0
      self.cursor_rect.empty
    else
      self.cursor_rect.set(0, @index * 80, self.width - 32, 80)
    end
  end
end


#==============================================================================
# ■ Scene_Menu
#------------------------------------------------------------------------------
#   处理环形菜单的类。（再定义）
#==============================================================================

class Scene_Menu
  #--------------------------------------------------------------------------
  # ● 初始化对象
  # menu_index : 命令光标初始位置
  #--------------------------------------------------------------------------
  def initialize(menu_index = 0)
    @menu_index = menu_index
    @selected_scene_class = nil
  end

  #--------------------------------------------------------------------------
  # ● 主处理
  #--------------------------------------------------------------------------
  def main
    @spriteset = Spriteset_Map.new
    px = $game_player.screen_x - 15
    py = $game_player.screen_y - 24
    @command_window = Window_RingMenu.new(px,py)
    @command_window.index = @menu_index

    if $game_party.actors.size == 0
      # @command_window.disable_item(0)
      # @command_window.disable_item(1)
      # @command_window.disable_item(2)
      # @command_window.disable_item(3)
    end

    @command_window.z = 100

    if $game_system.save_disabled
      @command_window.disable_item(4)
    end

    @status_window = Window_RingMenuStatus.new
    @status_window.x = 20
    @status_window.y = 50
    @status_window.z = 100
    @status_window.visible = false
    
    
    @info_window = Window_Menu_Info.new
    @info_window.x = 0
    @info_window.y = 0
    @info_window.z = 200
    @notice_window = Window_Notice_Panel.new(420, 0)  # 右上角
    @notice_window.z = 999  # 确保在最上面
    # 返回功能界面时先恢复子环／选人，再显示首帧，避免闪回第一层。
    restore_ring_return_context
    Graphics.transition
     
    
    loop do
      Graphics.update
      Input.update
      update
      if $scene != self
        break
      end
    end

    Graphics.freeze
    @spriteset.dispose
    @command_window.dispose
    @status_window.dispose
    @info_window.dispose
    @notice_window.dispose  # ★★★ 别忘了释放 ★★★
  end

  #--------------------------------------------------------------------------
  # ● 刷新画面
  #--------------------------------------------------------------------------
  def update
    @command_window.update
    @status_window.update
    @info_window.update
    @notice_window.update  # ★★★ 加这行 ★★★
    
    if @command_window.active
      update_command
      return
    end

    if @status_window.active
      update_status
      return
    end
  end

  #--------------------------------------------------------------------------
  # ● 刷新画面 (命令窗口被激活的情况下)
  #--------------------------------------------------------------------------
def update_command
  # 按下 B 键
  if Input.trigger?(Input::B)
    if @command_window.layer == :sub
      $game_system.se_play($data_system.cancel_se)
      @command_window.switch_to_main
      return
    else
      $game_system.se_play($data_system.cancel_se)
      $scene = Scene_Map.new
      return
    end
  end

  # 按下 C 键
  if Input.trigger?(Input::C)
    if @command_window.layer == :main
      $game_system.se_play($data_system.decision_se)
      @command_window.switch_to_sub
      return
    else
      item = @command_window.get_selected_item
      if item[:need_actor]
        @selected_scene_class = item[:scene]
        
        if $game_party.actors.size == 0
          $game_system.se_play($data_system.buzzer_se)
          return
        end
        $game_system.se_play($data_system.decision_se)
        @command_window.active = false
        @status_window.active = true
        @status_window.visible = true
        @status_window.index = 0
        return
      else
        if item[:scene] == Scene_Save && $game_system.save_disabled
          $game_system.se_play($data_system.buzzer_se)
          return
        end
        $game_system.se_play($data_system.decision_se)
        $scene = item[:scene] == Scene_Load ? Scene_Load.new(true) : item[:scene].new
        return
      end
    end
  end

  # 动画中不能执行光标处理
  return if @command_window.animation?

  # 主环导航
  if @command_window.layer == :main
    if Input.press?(Input::UP) or Input.press?(Input::LEFT)
      $game_system.se_play($data_system.cursor_se)
      @command_window.setup_move_move(Window_RingMenu::MODE_MOVER)   # ← 交换
      return
    end

    if Input.press?(Input::DOWN) or Input.press?(Input::RIGHT)
      $game_system.se_play($data_system.cursor_se)
      @command_window.setup_move_move(Window_RingMenu::MODE_MOVEL)   # ← 交换
      return
    end
  else
    # 子环导航
    if Input.press?(Input::UP) or Input.press?(Input::LEFT)
      $game_system.se_play($data_system.cursor_se)
      @command_window.setup_sub_move(1)   # ← 交换
      return
    end

    if Input.press?(Input::DOWN) or Input.press?(Input::RIGHT)
      $game_system.se_play($data_system.cursor_se)
      @command_window.setup_sub_move(-1)  # ← 交换
      return
    end
  end
end
  #--------------------------------------------------------------------------
  # ● 刷新画面 (状态窗口被激活的情况下)
  #--------------------------------------------------------------------------
  def update_status
    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      @command_window.active = true
      @status_window.active = false
      @status_window.visible = false
      @status_window.index = -1
      @selected_scene_class = nil
      return
    end

    if Input.trigger?(Input::C)
      if @selected_scene_class == Scene_Skill
        if $game_party.actors[@status_window.index].restriction >= 2
          $game_system.se_play($data_system.buzzer_se)
          return
        end
        $game_system.se_play($data_system.decision_se)
        $scene = Scene_Skill.new(@status_window.index)
      elsif @selected_scene_class == Scene_Equip
        $game_system.se_play($data_system.decision_se)
        $scene = Scene_Equip.new(@status_window.index)
      elsif @selected_scene_class == Scene_Status
        $game_system.se_play($data_system.decision_se)
        $scene = Scene_Status.new(@status_window.index)
      else
        $game_system.se_play($data_system.buzzer_se)
      end
      return
    end
  end
end

#==============================================================================
# 本脚本来自www.66RPG.com，使用和转载请保留此信息
#==============================================================================
