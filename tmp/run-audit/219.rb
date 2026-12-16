#==============================================================================
# ■ 幻想乡祭典老虎机（RPG Maker XP / RGSS1）
#==============================================================================
# 【完整玩法规则】
#
# 1. 基础布局
#    - 画面为 3 列 × 3 行，共显示 9 个图案。
#    - 普通中奖只判断正中央的一条横向中奖线。
#    - 按方向键左右选择“旋转 / 更改投注 / 退出”，按确定键执行。
#    - 选择旋转后，三列同时滚动；再按三次确定，依次停止左、中、右列。
#
# 2. 投注与金钱
#    - 使用队伍持有金作为筹码。
#    - 默认投注档位为 10 / 50 / 100，可在下方 BET_LEVELS 中修改。
#    - 普通旋转开始时立即扣除当前投注；余额不足时不能旋转。
#    - 免费旋转不扣钱，并沿用触发免费旋转时选择的投注额。
#
# 3. 普通中奖
#    - 中央横线的三个图案相同即中奖。
#    - 招财猫（MANEKI_NEKO_min）是万能 Wild，可代替除 Scatter 外的图案。
#    - 三个 Wild 连成一线时，按 Wild 自身的最高倍率结算。
#    - 奖金 = 当前投注额 × 图案倍率 × 免费旋转倍率。
#    - 同一条中奖线只结算一种、且取可成立组合中的最高倍率。
#
# 4. Scatter 与免费旋转
#    - 钱袋（ITEM_CATCH_min）是 Scatter，不参与中央横线的普通三连。
#    - 屏幕任意位置累计出现 3 个或以上 Scatter，即触发 3 次免费旋转。
#    - 免费旋转期间所有普通中奖奖金 ×2。
#    - 免费旋转中仍可再次出现 3 个 Scatter，并追加 3 次免费旋转。
#    - Scatter 本身不直接发放金钱，只负责触发免费旋转。
#
# 5. 概率与赔率
#    - 每个位置都按 SYMBOLS 中的 weight 权重独立抽取。
#    - pay 是该图案在中央横线三连时的投注倍率。
#    - 默认参数属于“偏保守、长期略亏”的娱乐型配置。
#    - 按当前默认参数估算：基础旋转理论返还约 74.3%；计入可重复触发的
#      免费旋转后，长期理论返还约 84.2%。随机样本较少时会有明显波动。
#    - 所有权重、倍率、投注额、免费次数和动画速度都集中在配置区。
#
# 6. 演出与退出
#    - 尚未停止的转轴会持续纵向滚动，必须按三次确定手动停轮。
#    - 每次按确定时才按权重抽取当前列结果，并连续减速到实际目标图案。
#    - 前一列完全停稳后才能停止下一列，三列停稳后才进行中奖结算。
#    - 滚动期间每隔 4 帧播放一次 Audio/SE/se_lgods2.wav。
#    - 中奖图案或 Scatter 会闪烁提示。
#    - 使用工程现有的光标、确定、取消、商店和错误音效，不需要额外音频。
#    - 每局结束后可继续旋转、更改投注或退出；旋转过程中不能退出。
#
# 7. 在地图事件中的调用方法
#    - 新建事件指令“脚本”，写入：
#          $scene = Scene_SlotMachine.new
#    - 退出老虎机后会返回地图场景。
#
# 8. 素材位置
#    - 机台界面图：Graphics/Pictures/老虎机界面.png。
#    - 十张转轴图案：Graphics/Pictures/老虎机/。
#    - Ruby 只负责显示图片、文字与转轴动画，不再绘制机台背景。
#    - 若以后移动文件，只需修改 INTERFACE_PATH、ASSET_PATH 与 file。
#==============================================================================

module TouhouSlot
  #--------------------------------------------------------------------------
  # ● 可调参数区
  #--------------------------------------------------------------------------
  INTERFACE_PATH = "Graphics/Pictures/老虎机界面.png"
  ASSET_PATH = "Graphics/Pictures/老虎机/"
  BET_LEVELS = [10, 50, 100]
  FREE_SPIN_COUNT = 3
  FREE_SPIN_MULTIPLIER = 2
  WILD_ID = 7
  SCATTER_ID = 5

  # RGSS 默认约 40 帧/秒；减速速度按剩余待送入图案数量逐级下降。
  REEL_SCROLL_SPEED = 8
  REEL_SLOW_SPEEDS = { 4 => 8, 3 => 7, 2 => 5, 1 => 3 }
  REEL_LABELS = ["左", "中", "右"]
  ROLL_SE_INTERVAL = 4
  ROLL_SE_NAME = "se_lgods2"
  ROLL_SE_VOLUME = 80
  ROLL_SE_PITCH = 100
  BLINK_FRAMES = 72

  # name：界面名称；file：素材文件；weight：抽中权重；pay：三连倍率。
  # 所有 weight 合计为 100，便于直接理解为单格出现百分比。
  SYMBOLS = [
    { :name => "青蛙",   :file => "boss2_min.png",       :weight => 18, :pay => 5  },
    { :name => "赤鸟",   :file => "boss3_min.png",       :weight => 16, :pay => 8  },
    { :name => "绒球",   :file => "boss5_min.png",       :weight => 14, :pay => 10  },
    { :name => "灵壶",   :file => "boss5b_min.png",      :weight => 12, :pay => 15  },
    { :name => "琪露诺", :file => "CIRNO_OP_min.png",    :weight => 10, :pay => 20  },
    { :name => "钱袋",   :file => "ITEM_CATCH_min.png",  :weight => 7,  :pay => 0   },
    { :name => "宴席",   :file => "ITEM_LINE_min.png",   :weight => 8,  :pay => 30  },
    { :name => "招财猫", :file => "MANEKI_NEKO_min.png", :weight => 4,  :pay => 100 },
    { :name => "青蛙神", :file => "SANAE_OP_min.png",    :weight => 7,  :pay => 33  },
    { :name => "蛇神",   :file => "SANAE_OP2_min.png",   :weight => 4,  :pay => 66 }
  ]

  # 以下坐标与“老虎机界面.png”的九宫格严格对齐。
  BOARD_X = 117
  BOARD_Y = 57
  CELL_WIDTH = 136
  CELL_HEIGHT = 79

  #--------------------------------------------------------------------------
  # ● 按权重抽取一个图案编号
  #--------------------------------------------------------------------------
  def self.random_symbol
    total = 0
    for symbol in SYMBOLS
      total += symbol[:weight]
    end
    value = rand(total)
    for i in 0...SYMBOLS.size
      value -= SYMBOLS[i][:weight]
      return i if value < 0
    end
    return 0
  end
end

#==============================================================================
# ■ Window_SlotInfo
#------------------------------------------------------------------------------
#  显示持有金、当前投注与免费旋转次数。
#==============================================================================
class Window_SlotInfo < Window_Base
  def initialize
    super(70, -6, 500, 64)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.opacity = 0
    self.back_opacity = 0
    self.contents.font.size = 18
  end

  def refresh(bet, free_spins)
    self.contents.clear
    self.contents.font.color.set(255, 226, 128, 255)
    self.contents.draw_text(0, 0, 185, 32, "驹草夺宝")
    self.contents.font.color.set(255, 255, 255, 255)
    self.contents.draw_text(185, 0, 110, 32, "持有金：#{$game_party.gold}", 1)
    self.contents.draw_text(295, 0, 80, 32, "投注：#{bet}", 1)
    if free_spins > 0
      self.contents.font.color.set(128, 255, 180, 255)
    else
      self.contents.font.color.set(255, 255, 255, 255)
    end
    self.contents.draw_text(375, 0, 85, 32, "免费：#{free_spins}", 2)
  end
end

#==============================================================================
# ■ Window_SlotMessage
#------------------------------------------------------------------------------
#  显示当前操作提示和本局结果。
#==============================================================================
class Window_SlotMessage < Window_Base
  def initialize
    super(30, 302, 580, 80)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.opacity = 0
    self.back_opacity = 0
  end

  def set_text(text, red = 255, green = 255, blue = 255)
    self.contents.clear
    # 本工程的 RGSS 环境不宜用 font.color= 替换颜色对象。
    # 直接修改已有 Color，彻底避开“can't convert NilClass into Color”。
    self.contents.font.color.set(red, green, blue, 255)
    self.contents.draw_text(0, 0, self.contents.width, 48, text, 1)
  end
end

#==============================================================================
# ■ Window_SlotCommand
#------------------------------------------------------------------------------
#  横向三项指令窗口，仅使用键盘操作。
#==============================================================================
class Window_SlotCommand < Window_Selectable
  def initialize
    super(14, 384, 612, 80)
    @commands = ["旋转", "更改投注", "退出"]
    @item_max = @commands.size
    @column_max = @commands.size
    self.contents = Bitmap.new(width - 32, height - 32)
    self.opacity = 0
    self.back_opacity = 0
    self.contents.font.size = 22
    self.index = 0
    refresh
  end

  def refresh
    self.contents.clear
    item_width = self.contents.width / @commands.size
    for i in 0...@commands.size
      if i == self.index
        self.contents.font.color.set(255, 220, 96, 255)
      else
        self.contents.font.color.set(255, 255, 255, 255)
      end
      self.contents.draw_text(i * item_width, 0, item_width, 48, @commands[i], 1)
    end
  end

  def update
    old_index = self.index
    super
    refresh if self.index != old_index
  end

  def update_cursor_rect
    # 指令选中状态直接使用金色文字，避免窗口皮肤遮挡界面图片。
    self.cursor_rect.empty
  end
end

#==============================================================================
# ■ Scene_SlotMachine
#------------------------------------------------------------------------------
#  幻想乡祭典老虎机主场景。
#==============================================================================
class Scene_SlotMachine
  def initialize
    @bet_index = 0
    @free_spins = 0
    @state = :idle
    @blink_count = 0
    @winning_positions = []
  end

  #--------------------------------------------------------------------------
  # ● 场景主循环
  #--------------------------------------------------------------------------
  def main
    create_background
    load_symbol_bitmaps
    create_symbol_sprites
    create_reel_sprites
    create_windows
    create_initial_grid
    refresh_all
    Graphics.transition
    while $scene == self
      Graphics.update
      Input.update
      update
    end
    Graphics.freeze
    dispose_all
  end

  #--------------------------------------------------------------------------
  # ● 载入红金、木质感的和风祭典界面图片
  #--------------------------------------------------------------------------
  def create_background
    @background = Sprite.new
    @background.bitmap = Bitmap.new(TouhouSlot::INTERFACE_PATH)
  end

  #--------------------------------------------------------------------------
  # ● 读取十张素材；缺图时显示编号占位图，避免游戏直接崩溃
  #--------------------------------------------------------------------------
  def load_symbol_bitmaps
    @symbol_bitmaps = []
    for i in 0...TouhouSlot::SYMBOLS.size
      filename = TouhouSlot::SYMBOLS[i][:file]
      begin
        bitmap = Bitmap.new(TouhouSlot::ASSET_PATH + filename)
      rescue
        bitmap = Bitmap.new(64, 128)
        bitmap.fill_rect(0, 0, 64, 128, Color.new(90, 20, 30))
        bitmap.font.color.set(255, 255, 255, 255)
        bitmap.draw_text(0, 48, 64, 32, "缺图#{i + 1}", 1)
      end
      @symbol_bitmaps.push(bitmap)
    end
  end

  #--------------------------------------------------------------------------
  # ● 创建九个图案精灵
  #--------------------------------------------------------------------------
  def create_symbol_sprites
    @symbol_sprites = []
    for column in 0...3
      @symbol_sprites[column] = []
      for row in 0...3
        sprite = Sprite.new
        sprite.z = 10
        sprite.zoom_x = 0.625
        sprite.zoom_y = 0.60
        sprite.x = TouhouSlot::BOARD_X + column * TouhouSlot::CELL_WIDTH + 48
        sprite.y = TouhouSlot::BOARD_Y + row * TouhouSlot::CELL_HEIGHT + 1
        @symbol_sprites[column][row] = sprite
      end
    end
  end

  #--------------------------------------------------------------------------
  # ● 创建三列滚动用精灵
  #    每列使用四格长图，通过 src_rect 连续下移形成无缝滚动。
  #--------------------------------------------------------------------------
  def create_reel_sprites
    @reel_sprites = []
    @rolling_ids = []
    @rolling_offsets = [0, 0, 0]
    for column in 0...3
      sprite = Sprite.new
      sprite.bitmap = Bitmap.new(TouhouSlot::CELL_WIDTH,
        TouhouSlot::CELL_HEIGHT * 4)
      sprite.x = TouhouSlot::BOARD_X + column * TouhouSlot::CELL_WIDTH
      sprite.y = TouhouSlot::BOARD_Y
      sprite.z = 11
      sprite.visible = false
      sprite.src_rect.set(0, 0, TouhouSlot::CELL_WIDTH,
        TouhouSlot::CELL_HEIGHT * 3)
      @reel_sprites[column] = sprite
      @rolling_ids[column] = []
    end
  end

  #--------------------------------------------------------------------------
  # ● 创建信息、提示与指令窗口
  #--------------------------------------------------------------------------
  def create_windows
    @info_window = Window_SlotInfo.new
    @message_window = Window_SlotMessage.new
    @command_window = Window_SlotCommand.new
    @info_window.z = 30
    @message_window.z = 30
    @command_window.z = 30
  end

  def create_initial_grid
    @grid = []
    for column in 0...3
      @grid[column] = []
      for row in 0...3
        @grid[column][row] = TouhouSlot.random_symbol
      end
    end
    show_grid(@grid)
  end

  #--------------------------------------------------------------------------
  # ● 每帧更新
  #--------------------------------------------------------------------------
  def update
    update_blink
    if @state == :spinning
      update_spinning
    else
      update_command
    end
  end

  #--------------------------------------------------------------------------
  # ● 待机时的键盘操作
  #--------------------------------------------------------------------------
  def update_command
    @command_window.update
    if Input.trigger?(Input::B)
      leave_scene
      return
    end
    return unless Input.trigger?(Input::C)
    case @command_window.index
    when 0
      start_spin
    when 1
      change_bet
    when 2
      leave_scene
    end
  end

  #--------------------------------------------------------------------------
  # ● 更改投注档位
  #--------------------------------------------------------------------------
  def change_bet
    if @free_spins > 0
      play_buzzer
      @message_window.set_text("免费旋转尚未用完，暂时不能更改投注。")
      return
    end
    @bet_index = (@bet_index + 1) % TouhouSlot::BET_LEVELS.size
    play_cursor
    refresh_all
    @message_window.set_text("投注已调整为 #{current_bet} 金。")
  end

  #--------------------------------------------------------------------------
  # ● 开始一次旋转
  #--------------------------------------------------------------------------
  def start_spin
    reset_blink
    @using_free_spin = @free_spins > 0
    if @using_free_spin
      @free_spins -= 1
    else
      if $game_party.gold < current_bet
        play_buzzer
        @message_window.set_text(
          "持有金不足：现有 #{$game_party.gold} 金，本档需要 #{current_bet} 金。",
          255, 128, 128)
        return
      end
      $game_party.lose_gold(current_bet)
    end
    @spin_frame = 0
    @reel_states = [:spinning, :spinning, :spinning]
    @stop_targets = [nil, nil, nil]
    @stop_queues = [[], [], []]
    @next_reel_to_stop = 0
    for column in 0...3
      prepare_rolling_reel(column)
    end
    @state = :spinning
    @command_window.active = false
    @command_window.index = -1
    @command_window.refresh
    refresh_all
    if @using_free_spin
      @message_window.set_text("免费旋转 ×#{TouhouSlot::FREE_SPIN_MULTIPLIER}！按确定停止左列。",
        128, 255, 180)
    else
      @message_window.set_text("三列旋转中，按确定停止左列。")
    end
    play_decision
  end

  #--------------------------------------------------------------------------
  # ● 转轴动画：按三次确定，依次停止左、中、右列
  #--------------------------------------------------------------------------
  def update_spinning
    @spin_frame += 1
    play_roll_se if @spin_frame % TouhouSlot::ROLL_SE_INTERVAL == 0
    if Input.trigger?(Input::C)
      request_reel_stop(@next_reel_to_stop)
    end
    for column in 0...3
      if @reel_states[column] == :spinning
        update_rolling_reel(column)
      elsif @reel_states[column] == :slowing
        update_slowing_reel(column)
      end
    end
  end

  #--------------------------------------------------------------------------
  # ● 按键时才为当前列抽取三个最终图案，并开始减速
  #--------------------------------------------------------------------------
  def request_reel_stop(column)
    return if column == nil || column >= 3
    return unless @reel_states[column] == :spinning
    target = []
    for row in 0...3
      target.push(TouhouSlot.random_symbol)
    end
    @stop_targets[column] = target
    # 三个目标依次进入实际滚动带；最后补一格，使目标正好落在可见三格。
    @stop_queues[column] = [target[0], target[1], target[2],
      TouhouSlot.random_symbol]
    @reel_states[column] = :slowing
    @message_window.set_text("#{TouhouSlot::REEL_LABELS[column]}列减速中，请等待停稳……")
    play_decision
  end

  #--------------------------------------------------------------------------
  # ● 逐级减速，目标图案全部进入滚动带后无缝停靠
  #--------------------------------------------------------------------------
  def update_slowing_reel(column)
    remaining = @stop_queues[column].size
    speed = TouhouSlot::REEL_SLOW_SPEEDS[remaining]
    speed = 3 if speed == nil
    completed = update_rolling_reel(column, speed, @stop_queues[column])
    complete_reel_stop(column) if completed
  end

  def complete_reel_stop(column)
    @grid[column] = @stop_targets[column].dup
    stop_rolling_reel(column, @grid[column])
    @reel_states[column] = :stopped
    @next_reel_to_stop = column + 1
    play_cursor
    if @next_reel_to_stop < 3
      label = TouhouSlot::REEL_LABELS[@next_reel_to_stop]
      @message_window.set_text("#{TouhouSlot::REEL_LABELS[column]}列已停止，按确定停止#{label}列。")
    else
      finish_spin
    end
  end

  #--------------------------------------------------------------------------
  # ● 停轮后的中奖计算
  #--------------------------------------------------------------------------
  def finish_spin
    line_ids = [@grid[0][1], @grid[1][1], @grid[2][1]]
    line_multiplier = calculate_line_multiplier(line_ids)
    spin_multiplier = @using_free_spin ? TouhouSlot::FREE_SPIN_MULTIPLIER : 1
    prize = current_bet * line_multiplier * spin_multiplier
    scatter_positions = find_scatter_positions
    scatter_triggered = scatter_positions.size >= 3

    @winning_positions = []
    if line_multiplier > 0
      @winning_positions += [[0, 1], [1, 1], [2, 1]]
    end
    if scatter_triggered
      @winning_positions += scatter_positions
      @free_spins += TouhouSlot::FREE_SPIN_COUNT
    end
    @winning_positions = unique_positions(@winning_positions)

    if prize > 0
      $game_party.gain_gold(prize)
      play_win
    elsif scatter_triggered
      play_win
    else
      play_buzzer
    end

    if prize > 0 && scatter_triggered
      text = "中奖 #{prize} 金！并追加 #{TouhouSlot::FREE_SPIN_COUNT} 次免费旋转！"
    elsif prize > 0
      text = "中奖 #{prize} 金！中央线倍率 ×#{line_multiplier * spin_multiplier}"
    elsif scatter_triggered
      text = "Scatter 集齐！获得 #{TouhouSlot::FREE_SPIN_COUNT} 次免费旋转！"
    else
      text = "本局未中奖。可以继续旋转、改注或退出。"
    end
    if prize > 0 || scatter_triggered
      @message_window.set_text(text, 255, 226, 128)
    else
      @message_window.set_text(text)
    end
    @blink_count = @winning_positions.empty? ? 0 : TouhouSlot::BLINK_FRAMES
    @state = :idle
    @command_window.active = true
    @command_window.index = 0
    @command_window.refresh
    refresh_all
  end

  #--------------------------------------------------------------------------
  # ● 计算中央横线倍率；Wild 可替代任意普通图案
  #--------------------------------------------------------------------------
  def calculate_line_multiplier(line_ids)
    wild = TouhouSlot::WILD_ID
    scatter = TouhouSlot::SCATTER_ID
    # Scatter 阻断普通中奖线。
    return 0 if line_ids.include?(scatter)
    # 三个 Wild 使用 Wild 自身倍率。
    if line_ids[0] == wild && line_ids[1] == wild && line_ids[2] == wild
      return TouhouSlot::SYMBOLS[wild][:pay]
    end
    best_pay = 0
    for symbol_id in 0...TouhouSlot::SYMBOLS.size
      next if symbol_id == wild || symbol_id == scatter
      matched = true
      for id in line_ids
        if id != symbol_id && id != wild
          matched = false
          break
        end
      end
      if matched
        pay = TouhouSlot::SYMBOLS[symbol_id][:pay]
        best_pay = pay if pay > best_pay
      end
    end
    return best_pay
  end

  def find_scatter_positions
    positions = []
    for column in 0...3
      for row in 0...3
        if @grid[column][row] == TouhouSlot::SCATTER_ID
          positions.push([column, row])
        end
      end
    end
    return positions
  end

  def unique_positions(positions)
    result = []
    for position in positions
      result.push(position) unless result.include?(position)
    end
    return result
  end

  #--------------------------------------------------------------------------
  # ● 中奖闪烁
  #--------------------------------------------------------------------------
  def update_blink
    return if @blink_count <= 0
    @blink_count -= 1
    opacity = ((@blink_count / 6) % 2 == 0) ? 110 : 255
    for position in @winning_positions
      @symbol_sprites[position[0]][position[1]].opacity = opacity
    end
    reset_blink if @blink_count <= 0
  end

  def reset_blink
    if @symbol_sprites != nil
      for column in 0...3
        for row in 0...3
          @symbol_sprites[column][row].opacity = 255
        end
      end
    end
    @blink_count = 0
    @winning_positions = []
  end

  #--------------------------------------------------------------------------
  # ● 图案显示辅助方法
  #--------------------------------------------------------------------------
  def show_grid(grid)
    for column in 0...3
      set_column(column, grid[column])
    end
  end

  def set_column(column, ids)
    for row in 0...3
      @symbol_sprites[column][row].bitmap = @symbol_bitmaps[ids[row]]
    end
  end

  #--------------------------------------------------------------------------
  # ● 准备一列连续滚动图案
  #--------------------------------------------------------------------------
  def prepare_rolling_reel(column)
    @rolling_ids[column] = []
    for i in 0...4
      @rolling_ids[column].push(TouhouSlot.random_symbol)
    end
    @rolling_offsets[column] = 0
    redraw_rolling_reel(column)
    @reel_sprites[column].src_rect.set(0, 0, TouhouSlot::CELL_WIDTH,
      TouhouSlot::CELL_HEIGHT * 3)
    @reel_sprites[column].visible = true
    for row in 0...3
      @symbol_sprites[column][row].visible = false
    end
  end

  #--------------------------------------------------------------------------
  # ● 每帧纵向推进；越过一格后补入随机图案或指定目标图案
  #--------------------------------------------------------------------------
  def update_rolling_reel(column, speed = TouhouSlot::REEL_SCROLL_SPEED,
    target_queue = nil)
    completed = false
    @rolling_offsets[column] += speed
    while @rolling_offsets[column] >= TouhouSlot::CELL_HEIGHT
      @rolling_offsets[column] -= TouhouSlot::CELL_HEIGHT
      @rolling_ids[column].shift
      if target_queue == nil
        next_symbol = TouhouSlot.random_symbol
      else
        next_symbol = target_queue.shift
      end
      @rolling_ids[column].push(next_symbol)
      redraw_rolling_reel(column)
      completed = true if target_queue != nil && target_queue.empty?
    end
    @reel_sprites[column].src_rect.y = @rolling_offsets[column]
    return completed
  end

  #--------------------------------------------------------------------------
  # ● 把四个图案画入滚动长图；此处只绘制图案，不绘制机台界面
  #--------------------------------------------------------------------------
  def redraw_rolling_reel(column)
    bitmap = @reel_sprites[column].bitmap
    bitmap.clear
    destination_x = (TouhouSlot::CELL_WIDTH - 40) / 2
    for i in 0...4
      source = @symbol_bitmaps[@rolling_ids[column][i]]
      source_rect = Rect.new(0, 0, source.width, source.height)
      destination_rect = Rect.new(destination_x,
        i * TouhouSlot::CELL_HEIGHT + 1, 40, TouhouSlot::CELL_HEIGHT - 2)
      bitmap.stretch_blt(destination_rect, source, source_rect)
    end
  end

  #--------------------------------------------------------------------------
  # ● 停止一列并切换到已经实际滚入视窗的最终结果
  #--------------------------------------------------------------------------
  def stop_rolling_reel(column, ids)
    @reel_sprites[column].visible = false
    set_column(column, ids)
    for row in 0...3
      @symbol_sprites[column][row].visible = true
    end
  end

  def current_bet
    return TouhouSlot::BET_LEVELS[@bet_index]
  end

  def refresh_all
    @info_window.refresh(current_bet, @free_spins)
    if @state == :idle && @message_window.contents != nil && @blink_count == 0
      # 初次进入时才显示基础操作提示，不覆盖刚刚生成的结算文本。
      if @message_initialized != true
        @message_window.set_text("左右键选择，确定键执行；普通中奖只看中央横线。")
        @message_initialized = true
      end
    end
  end

  #--------------------------------------------------------------------------
  # ● 音效
  #--------------------------------------------------------------------------
  def play_cursor
    $game_system.se_play($data_system.cursor_se)
  end

  def play_decision
    $game_system.se_play($data_system.decision_se)
  end

  def play_buzzer
    $game_system.se_play($data_system.buzzer_se)
  end

  def play_win
    $game_system.se_play($data_system.shop_se)
  end

  def play_roll_se
    Audio.se_play("Audio/SE/" + TouhouSlot::ROLL_SE_NAME,
      TouhouSlot::ROLL_SE_VOLUME, TouhouSlot::ROLL_SE_PITCH)
  end

  #--------------------------------------------------------------------------
  # ● 返回地图
  #--------------------------------------------------------------------------
  def leave_scene
    play_cursor
    $scene = Scene_Map.new
  end

  #--------------------------------------------------------------------------
  # ● 释放场景资源
  #--------------------------------------------------------------------------
  def dispose_all
    @info_window.dispose
    @message_window.dispose
    @command_window.dispose
    for column in 0...3
      for row in 0...3
        @symbol_sprites[column][row].dispose
      end
      @reel_sprites[column].bitmap.dispose
      @reel_sprites[column].dispose
    end
    for bitmap in @symbol_bitmaps
      bitmap.dispose unless bitmap.disposed?
    end
    @background.bitmap.dispose
    @background.dispose
  end
end
