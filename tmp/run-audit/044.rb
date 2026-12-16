#==============================================================================
# ■ Window_Target
#------------------------------------------------------------------------------
# 　物品画面与特技画面的、使用对像角色选择窗口。
#==============================================================================

class Window_Target < Window_Selectable
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #--------------------------------------------------------------------------
  def initialize
    @noskin = true
    @bg_sprite = BG_Sprite.new(["Window_Target~0"])
    @cursor_sprite = BG_Sprite.new(["Window_Target~1"])
#    @notice_window = Window_Help.new(140,412,360,48)
#    @notice_window.set_text("按Page up/Page down换页")
#    @notice_window.visible = false
    super(140-16, 40 , 360+32, 400)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.contents.font.size = 16
    self.z += 10    
    #self.cursor_rect = Rect.new(0, 0, 0, 0)  # ← 添加这一行
    refresh
  end
  #--------------------------------------------------------------------------
  #--------------------------------------------------------------------------
  def z=(value)
    @bg_sprite.z = value - 1
    @cursor_sprite.z = value + 3
    #@notice_window.z = value - 2
    super(value)
  end
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear
#    @notice_window.visible = false
     # @notice_window.visible = self.visible
    self.y = 20

    @item_max = $game_party.actors.size
    @bg_sprite.x = self.x+16
    @bg_sprite.y = self.y
    @cursor_sprite.x = self.x+16    
    for i in 0...$game_party.actors.size
      x = 4
      y = 20 + i * 90
      actor = $game_party.actors[i]
      draw_actor_graphic(actor, x+24, y+32+12)
      draw_actor_name(actor, x+44, y)
      draw_actor_state(actor, x + 44, y + 24)
      draw_actor_class(actor, x + 234, y)
      draw_actor_level(actor, x + 172, y)
      draw_actor_hp_meter_line(actor, x + 212, y + 16+8+6, 100, 12) ####
      draw_actor_hp(actor, x + 172, y + 16+4,144)
      draw_actor_sp_meter_line(actor, x + 212, y + 32+8+6, 100, 12) ####
      draw_actor_sp(actor, x + 172, y + 32+4,144)
    end
    unless is_valid_actor?
      @index = 0
    end
  end
  #--------------------------------------------------------------------------
  # ● 更换可见性
  #--------------------------------------------------------------------------
  def visible=(value)
    @bg_sprite.visible = value
    #@cursor_sprite.visible = value
    #@notice_window.visible = value
    self.y = 20
    @bg_sprite.x = self.x+16
    @bg_sprite.y = self.y
    @cursor_sprite.x = self.x+16       
    super(value)
  end
  #--------------------------------------------------------------------------
  # ● 刷新光标矩形
  #--------------------------------------------------------------------------

  def update_cursor_rect
    # 光标位置 -1 为全选、-2 以下为单独选择 (使用者自身)
    if @index <= -2
      self.cursor_rect.set(0, (@index + 10) * 90, self.width - 32, 90)
      @cursor_sprite.y = self.y+22+(@index+10)*90
    elsif @index == -1
      self.cursor_rect.set(0, 0, self.width - 32, @item_max * 90 - 20)
      @cursor_sprite.visible = false
    else
      self.cursor_rect.set(0, @index * 90, self.width - 32, 90)
      @cursor_sprite.y = self.y+22+@index*90
    end
  end

  #--------------------------------------------------------------------------
  # ● 刷新，切换队伍与替补
  #--------------------------------------------------------------------------
  def update
    # 按下 LR 键的情况下
=begin
    if Input.trigger?(Input::L) or Input.trigger?(Input::R)
      if $game_party.can_select_followers?
        $game_system.se_play($data_system.cursor_se)
        @select_followers = false if @select_followers.nil?
        $game_party.select_followers = !$game_party.select_followers
        refresh
        return
      else
        $game_system.se_play($data_system.buzzer_se)
        return
      end
    end
=end
    super
  end
  #--------------------------------------------------------------------------
  # ● 清除
  #--------------------------------------------------------------------------
  def dispose
    @bg_sprite.dispose
    @cursor_sprite.dispose
    #@notice_window.dispose
    super
  end
  #--------------------------------------------------------------------------
  # ● 检查选中对象是否为可用玩家
  #--------------------------------------------------------------------------
  def is_valid_actor?
    if @index >= $game_party.actors.size
      return false
    else
      return true
    end
  end
end
