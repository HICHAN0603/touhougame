#==============================================================================
# ■ Window_ShopCommand 扩展（支持禁用按钮）
#  用于以物易物脚本的"只买/只卖"模式
#==============================================================================
class Window_ShopCommand < Window_Selectable
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #--------------------------------------------------------------------------
  alias var_shop_command_initialize initialize
  def initialize
    var_shop_command_initialize
    @disabled_items = []
  end
  
  #--------------------------------------------------------------------------
  # ● 禁用项目
  #     index : 项目索引 (0:购买, 1:卖出)
  #--------------------------------------------------------------------------
  def disable_item(index)
    @disabled_items = [] if @disabled_items.nil?
    @disabled_items.push(index) unless @disabled_items.include?(index)
    refresh
  end
  
  #--------------------------------------------------------------------------
  # ● 启用项目
  #     index : 项目索引 (0:购买, 1:卖出)
  #--------------------------------------------------------------------------
  def enable_item(index)
    @disabled_items = [] if @disabled_items.nil?
    @disabled_items.delete(index)
    refresh
  end
  
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    if self.contents != nil
      self.contents.dispose
      self.contents = nil
    end
    
    @commands = ["购买", "卖出", "取消"]
    @item_max = 3
    
    self.contents = Bitmap.new(width - 32, height - 32)
    
    for i in 0...@item_max
      x = 4 + i * 160
      y = 0
      rect = Rect.new(x, y, 160 - 32, 32)
      self.contents.fill_rect(rect, Color.new(0, 0, 0, 0))
      
      if @disabled_items and @disabled_items.include?(i)
        self.contents.font.color = disabled_color
      else
        self.contents.font.color = normal_color
      end
      self.contents.draw_text(rect, @commands[i], 0)
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 更新光标矩形
  #--------------------------------------------------------------------------
  def update_cursor_rect
    if @disabled_items and @disabled_items.include?(@index)
      for i in 0...@item_max
        unless @disabled_items.include?(i)
          @index = i
          break
        end
      end
    end
    super
  end
end