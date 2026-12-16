#==============================================================================
# ■ Scene_MapName_Display
#------------------------------------------------------------------------------
#  Event script call:
#    show_scene_name("魔法之森")
#    show_scene_name("魔法之森", 180, "STAGE 03")
#
#  Parameter 1: vertical scene name
#  Parameter 2: hold time in frames (default 180)
#  Parameter 3: optional small caption at the lower-right of the black band
#
#  改造说明：
#   - 触发时不再阻塞事件，角色可自由移动
#   - 播放中再次触发会立即中断旧动画，直接播放新动画
#==============================================================================

module SCENE_NAME_CONFIG
  PATTERN_NAME  = "SceneName/PatternBand"
  BLACK_NAME    = "SceneName/BlackBand"
  CENTER_X      = 160
  BLACK_Y       = 100
  PATTERN_Y     = 270
  EXTRA_X       = 190
  EXTRA_Y       = 303
  INTRO_FRAMES  = 44
  OUTRO_FRAMES  = 24
  DEFAULT_HOLD  = 180
  VIEWPORT_Z    = 8000
end

class SceneNameDisplay
  def initialize
    @viewport = Viewport.new(0, 0, 640, 480)
    @viewport.z = SCENE_NAME_CONFIG::VIEWPORT_Z
    @pattern_sprite = Sprite.new(@viewport)
    @black_sprite = Sprite.new(@viewport)
    @name_sprite = Sprite.new(@viewport)
    @extra_sprite = Sprite.new(@viewport)

    @pattern_sprite.bitmap = RPG::Cache.picture(SCENE_NAME_CONFIG::PATTERN_NAME)
    @black_sprite.bitmap = RPG::Cache.picture(SCENE_NAME_CONFIG::BLACK_NAME)
    @pattern_sprite.x = SCENE_NAME_CONFIG::CENTER_X
    @pattern_sprite.y = SCENE_NAME_CONFIG::PATTERN_Y
    @black_sprite.x = SCENE_NAME_CONFIG::CENTER_X - @black_sprite.bitmap.width / 2
    @black_sprite.y = SCENE_NAME_CONFIG::BLACK_Y
    @name_sprite.x = SCENE_NAME_CONFIG::CENTER_X - 32
    @name_sprite.y = SCENE_NAME_CONFIG::BLACK_Y
    @extra_sprite.x = SCENE_NAME_CONFIG::EXTRA_X
    @extra_sprite.y = SCENE_NAME_CONFIG::EXTRA_Y

    @pattern_sprite.z = 0
    @black_sprite.z = 10
    @name_sprite.z = 20
    @extra_sprite.z = 20
    @queue = []
    @active = false
    @disposed = false
    reset_visuals
  end

  def disposed?
    return @disposed
  end

  def total_frames(hold_frames)
    return SCENE_NAME_CONFIG::INTRO_FRAMES + hold_frames +
           SCENE_NAME_CONFIG::OUTRO_FRAMES
  end

  def remaining_frames
    return 0 unless @active
    value = @total_frames - @frame
    return value > 0 ? value : 0
  end

  # 新触发时立即中断旧动画，直接开始新的，不阻塞事件
  def enqueue(name, hold_frames, extra_text)
    hold = hold_frames == nil ? SCENE_NAME_CONFIG::DEFAULT_HOLD : hold_frames.to_i
    hold = 1 if hold < 1
    request = [name.to_s, hold, extra_text == nil ? "" : extra_text.to_s]

    if @active
      @queue.clear
      @active = false
      reset_visuals
    end

    start_request(request)
    return 0
  end

  def font_name
    begin
      return "华文楷体" if Font.exist?("华文楷体")
      return "楷体" if Font.exist?("楷体")
    rescue
    end
    return Font.default_name
  end

  def utf8_characters(text)
    begin
      return text.to_s.unpack("U*").collect { |code| [code].pack("U") }
    rescue
      return text.to_s.split(//)
    end
  end

  def dispose_text_bitmap(sprite)
    if sprite.bitmap != nil && !sprite.bitmap.disposed?
      sprite.bitmap.dispose
    end
    sprite.bitmap = nil
  end

  def build_name_bitmap(text)
    dispose_text_bitmap(@name_sprite)
    bitmap = Bitmap.new(64, @black_sprite.bitmap.height)
    chars = utf8_characters(text)
    chars = [""] if chars.empty?
    font_size = 28
    max_height = 232
    if chars.size * (font_size + 5) > max_height
      font_size = max_height / chars.size - 5
      font_size = 16 if font_size < 16
    end
    step = font_size + 5
    total_height = chars.size * step
    start_y = (bitmap.height - total_height) / 2
    bitmap.font.name = font_name
    bitmap.font.size = font_size
    bitmap.font.bold = false
    bitmap.font.italic = false
    for i in 0...chars.size
      y = start_y + i * step
      bitmap.font.color = Color.new(15, 15, 18, 220)
      bitmap.draw_text(2, y + 2, 62, step, chars[i], 1)
      bitmap.font.color = Color.new(242, 239, 226, 255)
      bitmap.draw_text(0, y, 62, step, chars[i], 1)
    end
    @name_sprite.bitmap = bitmap
  end

  def build_extra_bitmap(text)
    dispose_text_bitmap(@extra_sprite)
    bitmap = Bitmap.new(190, 32)
    bitmap.font.name = font_name
    bitmap.font.size = 15
    bitmap.font.bold = false
    bitmap.font.italic = false
    while bitmap.font.size > 10 && bitmap.text_size(text).width > 186
      bitmap.font.size -= 1
    end
    bitmap.font.color = Color.new(10, 10, 12, 230)
    bitmap.draw_text(2, 2, 188, 28, text, 0)
    bitmap.font.color = Color.new(235, 235, 226, 255)
    bitmap.draw_text(0, 0, 188, 28, text, 0)
    @extra_sprite.bitmap = bitmap
    @extra_sprite.visible = text != ""
  end

  def start_request(request)
    @name = request[0]
    @hold_frames = request[1]
    @extra_text = request[2]
    @frame = 0
    @total_frames = total_frames(@hold_frames)
    @active = true
    build_name_bitmap(@name)
    build_extra_bitmap(@extra_text)
    reset_visuals
  end

  def reset_visuals
    @pattern_sprite.src_rect.set(0, 0, 0, @pattern_sprite.bitmap.height)
    @black_sprite.src_rect.set(0, 0, @black_sprite.bitmap.width, 0)
    @pattern_sprite.opacity = 0
    @black_sprite.opacity = 0
    @name_sprite.opacity = 0
    @extra_sprite.opacity = 0
    @name_sprite.src_rect.set(0, 0, 64,
      @name_sprite.bitmap == nil ? 0 : @name_sprite.bitmap.height)
  end

  def ease_out(value)
    value = 0.0 if value < 0.0
    value = 1.0 if value > 1.0
    inverse = 1.0 - value
    return 1.0 - inverse * inverse * inverse
  end

  def update_intro
    pattern_rate = ease_out(@frame.to_f / 22.0)
    black_rate = ease_out((@frame - 6).to_f / 28.0)
    text_rate = ease_out((@frame - 24).to_f / 18.0)

    pattern_width = (@pattern_sprite.bitmap.width * pattern_rate).round
    black_height = (@black_sprite.bitmap.height * black_rate).round
    @pattern_sprite.src_rect.set(0, 0, pattern_width,
      @pattern_sprite.bitmap.height)
    @black_sprite.src_rect.set(0, 0, @black_sprite.bitmap.width, black_height)
    @pattern_sprite.opacity = (255 * pattern_rate).round
    @black_sprite.opacity = (245 * black_rate).round
    @name_sprite.opacity = (255 * text_rate).round
    @extra_sprite.opacity = (255 * text_rate).round

    if @name_sprite.bitmap != nil
      reveal_height = (@name_sprite.bitmap.height * text_rate).round
      @name_sprite.src_rect.set(0, 0, @name_sprite.bitmap.width, reveal_height)
    end
  end

  def update_hold
    @pattern_sprite.src_rect.set(0, 0, @pattern_sprite.bitmap.width,
      @pattern_sprite.bitmap.height)
    @black_sprite.src_rect.set(0, 0, @black_sprite.bitmap.width,
      @black_sprite.bitmap.height)
    if @name_sprite.bitmap != nil
      @name_sprite.src_rect.set(0, 0, @name_sprite.bitmap.width,
        @name_sprite.bitmap.height)
    end
    @pattern_sprite.opacity = 255
    @black_sprite.opacity = 245
    @name_sprite.opacity = 255
    @extra_sprite.opacity = 255
  end

  def update_outro
    start = SCENE_NAME_CONFIG::INTRO_FRAMES + @hold_frames
    rate = (@frame - start).to_f / SCENE_NAME_CONFIG::OUTRO_FRAMES
    opacity = (255 * (1.0 - rate)).round
    opacity = 0 if opacity < 0
    @pattern_sprite.opacity = opacity
    @black_sprite.opacity = opacity
    @name_sprite.opacity = opacity
    @extra_sprite.opacity = opacity
  end

  def finish_request
    @active = false
    reset_visuals
    if !@queue.empty?
      start_request(@queue.shift)
    end
  end

  def update
    return unless @active
    @frame += 1
    if @frame <= SCENE_NAME_CONFIG::INTRO_FRAMES
      update_intro
    elsif @frame <= SCENE_NAME_CONFIG::INTRO_FRAMES + @hold_frames
      update_hold
    elsif @frame <= @total_frames
      update_outro
    else
      finish_request
    end
  end

  def dispose
    return if @disposed
    dispose_text_bitmap(@name_sprite)
    dispose_text_bitmap(@extra_sprite)
    @pattern_sprite.dispose unless @pattern_sprite.disposed?
    @black_sprite.dispose unless @black_sprite.disposed?
    @name_sprite.dispose unless @name_sprite.disposed?
    @extra_sprite.dispose unless @extra_sprite.disposed?
    @viewport.dispose if @viewport != nil
    @queue.clear
    @disposed = true
  end
end

#==============================================================================
# ■ Scene_Map integration
#==============================================================================
class Scene_Map
  attr_reader :scene_name_display

  alias scene_name_display_main main
  def main
    @scene_name_display = SceneNameDisplay.new
    scene_name_display_main
    if @scene_name_display && !@scene_name_display.disposed?
      @scene_name_display.dispose
    end
  end

  alias scene_name_display_update update
  def update
    scene_name_display_update
    if @scene_name_display && !@scene_name_display.disposed?
      @scene_name_display.update
    end
  end
end

#==============================================================================
# ■ Interpreter event call
#==============================================================================
class Interpreter
  def show_scene_name(name, hold_frames = SCENE_NAME_CONFIG::DEFAULT_HOLD,
                      extra_text = "")
    return unless $scene.is_a?(Scene_Map)
    display = $scene.scene_name_display
    return if display == nil || display.disposed?
    display.enqueue(name, hold_frames, extra_text)
    return true
  end
end