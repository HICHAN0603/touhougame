#==============================================================================
# ■ Window_Notice_Panel
#------------------------------------------------------------------------------
# 菜单右上角提示 - 显示未分配点数提醒（多行显示，透明背景）
#==============================================================================

class Window_Notice_Panel < Window_Base
  
  #--------------------------------------------------------------------------
  # ● 初始化
  #--------------------------------------------------------------------------
  def initialize(x, y)
    super(x, y, 320, 160)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.contents.font.size = 16
    self.opacity = 0
    self.back_opacity = 0
    self.z = 999
    refresh
  end
  
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear
    
    # 收集有未分配点数的角色
    names = []
    for actor in $game_party.actors
      point = $game_variables[actor.id + LEVEL_UP_VARIABLE]
      if point != nil && point > 0
        names.push(actor.name)
      end
    end
    
    # ★ 内容区域宽度 = self.contents.width ★
    content_width = self.contents.width
    
    if names.size > 0
      self.contents.font.color = Color.new(255, 255, 255)  # 金色
      for i in 0...names.size
        y = i * 24
        text = "◆ "+ names[i] + "可加点"
        # ★ 宽度用 content_width，x 从 0 开始 ★
        self.contents.draw_text(0, y, content_width, 24, text, 0)  # align=2 右对齐
      end
    else
      self.contents.font.color = Color.new(128, 128, 128)
      self.contents.draw_text(0, 10, content_width, 24, "— 已全部加完 —", 1)
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 更新
  #--------------------------------------------------------------------------
  def update
    super
    @frame_count ||= 0
    @frame_count += 1
    if @frame_count >= 60
      @frame_count = 0
      refresh
    end
  end
  
end