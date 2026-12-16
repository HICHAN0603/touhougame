#==============================================================================
# ★ Window_SkillName - 右上角显示（自适应宽度 + 右对齐 + 贴图 + 滑动进入）
#==============================================================================
class Window_SkillName < Window_Base
  
  attr_reader :phase
  
  def initialize
    super(430, 4, 200, 60)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.contents.font.size = 18
    self.contents.font.color = Color.new(255, 255, 255)
    self.opacity = 0
    self.back_opacity = 0
    self.z = 1
    self.visible = false
    
    @phase = 0
    @slide_x = 0
    @slide_target = 0
    @total_distance = 0
    @slide_frames = 20
    @frame_count = 0
    @is_sliding = false
    
    # ★ 背景贴图 ★
    @bg_sprite = Sprite.new
    begin
      @bg_sprite.bitmap = RPG::Cache.picture("Skillhelp")
    rescue
      @bg_sprite.bitmap = Bitmap.new(200, 60)
    end
    @bg_sprite.x = self.x
    @bg_sprite.y = self.y
    @bg_sprite.z = self.z - 1
    @bg_sprite.opacity = 0
    @bg_sprite.visible = false
  end
  
  #--------------------------------------------------------------------------
  # ● 更新（每帧调用）
  #--------------------------------------------------------------------------
def update
  super
  return unless @is_sliding
  
  @frame_count += 1
  
  if @frame_count >= @slide_frames
    @slide_x = @slide_target
    @is_sliding = false
  else
    progress = @frame_count.to_f / @slide_frames
    # ★ 缓出函数：1 - (1 - t)²，先快后慢 ★
    eased = 1.0 - (1.0 - progress) ** 2
    @slide_x = 640 - @total_distance * eased
  end
  
  self.x = @slide_x
  @bg_sprite.x = self.x - 16
end
  #--------------------------------------------------------------------------
  # ● 显示技能名
  #--------------------------------------------------------------------------
  def set_skill_name(skill)
    return if skill.nil?
    
    text = skill.name
    
    
    #判断是否包含「或」
    unless text.include?("「") || text.include?("」")
    # 不包含则直接返回，不显示
      self.visible = false
      @bg_sprite.visible = false
      return
    end
    
    
    text_width = self.contents.text_size(text).width + 32
    new_width = text_width + 32
    new_height = 60
    
    self.width = new_width
    self.height = new_height
    self.contents.dispose if self.contents
    self.contents = Bitmap.new(new_width - 32, new_height - 32)
    self.contents.font.size = 18
    self.contents.font.color = Color.new(255, 255, 255)
    
    # 最终位置
    final_x = 640 - new_width - 16
    self.y = 60
    
    # 起始位置（从屏幕右侧外开始）
    @slide_x = 640
    @slide_target = final_x
    @total_distance = 640 - final_x
    @frame_count = 0
    @is_sliding = true
    
    self.x = @slide_x
    
    # 绘制文字（右对齐）
    self.contents.draw_text(0, 0, self.contents.width, 32, text, 1)
    
    # ★ 背景贴图 ★
    @bg_sprite.bitmap.dispose if @bg_sprite.bitmap && @bg_sprite.bitmap != RPG::Cache.picture("Skillhelp")
    begin
      @bg_sprite.bitmap = RPG::Cache.picture("Skillhelp")
    rescue
      @bg_sprite.bitmap = Bitmap.new(new_width + 32, new_height + 16)
    end
    @bg_sprite.x = self.x - 16
    @bg_sprite.y = self.y - 8
    @bg_sprite.z = self.z - 1
    @bg_sprite.opacity = 255
    @bg_sprite.visible = true
    
    @phase = 2
    self.visible = true
  end
  
  #--------------------------------------------------------------------------
  # ● 隐藏
  #--------------------------------------------------------------------------
  def hide
    @is_sliding = false
    self.visible = false
    @bg_sprite.visible = false
    @bg_sprite.opacity = 0
    self.contents.clear if self.contents
  end
  
  #--------------------------------------------------------------------------
  # ● 释放
  #--------------------------------------------------------------------------
  def dispose
    @bg_sprite.bitmap.dispose if @bg_sprite.bitmap
    @bg_sprite.dispose
    super
  end
end