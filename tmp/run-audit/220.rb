#==============================================================================
# ■ 地图盗窃QTE系统（只负责判定，物品由事件自己处理）
#----------------------------------------------------------------------------
# 在事件脚本中调用：Steal.start(稀有度)
# 稀有度 1~5，数字越大判定区越窄（越难）
# 判定结果存储在 $game_map.steal_result
#   :success 成功
#   :fail    失败
#   :none    未操作
#==============================================================================

module Steal_Config
  BAR_WIDTH = 350
  BAR_HEIGHT = 20
  CURSOR_WIDTH = 4
  BG_OPACITY = 180
  
  ZONE_COLOR = Color.new(0, 255, 0, 160)
  BAR_COLOR = Color.new(255, 255, 255, 200)
  CURSOR_COLOR = Color.new(255, 0, 0)
  
  # ★ 素材文件名（放在 Graphics/Pictures/ 目录下）★
  BAR_IMAGE = "steal_blackbar.png"        # 滑条轨道
  ZONE_IMAGE = "steal_bar.png"      # 判定区
  CURSOR_IMAGE = "steal_fl.png"  # 游标
  
  def self.zone_width(rarity)
    case rarity
    when 1 then 80
    when 2 then 60
    when 3 then 40
    when 4 then 25
    when 5 then 15
    else 60
    end
  end
  
  def self.cursor_speed(rarity)
    case rarity
    when 1 then 7
    when 2 then 7
    when 3 then 7
    when 4 then 8
    when 5 then 9
    else 5
    end
  end
end

#==============================================================================
# ■ Game_Map 扩展
#==============================================================================
class Game_Map
  attr_accessor :steal_active
  attr_accessor :steal_cursor_x
  attr_accessor :steal_direction
  attr_accessor :steal_zone_width
  attr_accessor :steal_cursor_speed
  attr_accessor :steal_result
  attr_accessor :steal_finish_timer
  
  def initialize
    super()
    @steal_active = false
    @steal_cursor_x = 200
    @steal_direction = 1
    @steal_zone_width = 60
    @steal_cursor_speed = 5
    @steal_result = :none
    @steal_finish_timer = 0
  end
end

#==============================================================================
# ■ Sprite_StealQTE
#==============================================================================
# Central stealth panel. RGSS1 / Ruby 1.8 compatible.
# Central stealth panel. RGSS1 / Ruby 1.8 compatible.
class Sprite_StealQTE
  def initialize(viewport = nil)
    @viewport = viewport
    @sprites = []
    @disposed = false
    @bar_width = Steal_Config::BAR_WIDTH
    @bar_height = Steal_Config::BAR_HEIGHT
    @bar_x = (640 - @bar_width) / 2
    @bar_y = 239

    # A stepped, riveted mechanism instead of a rectangular UI card.
    @panel = make_sprite(422, 112, 109, 185, 500)
    b = @panel.bitmap
    # The silhouette has open corners, side clasps and a raised nameplate.
    rect(b, 22, 40, 382, 55, 0, 0, 0, 110)
    rect(b, 10, 48, 402, 34, 0, 0, 0, 110)
    rect(b, 20, 34, 382, 54, 20, 17, 18)
    rect(b, 24, 30, 374, 62, 20, 17, 18)
    rect(b, 26, 32, 370, 58, 114, 103, 81)
    rect(b, 28, 35, 366, 53, 59, 57, 52)
    rect(b, 30, 38, 362, 47, 34, 34, 33)
    rect(b, 30, 38, 362, 2, 142, 124, 89)
    rect(b, 28, 86, 366, 2, 16, 16, 17)
    # Deterministic hammered metal texture; do not consume gameplay RNG.
    100.times do |i|
      x = 32 + (i * 47) % 358
      y = 41 + (i * 13) % 42
      rect(b, x, y, 2, 1, 73, 68, 57, 90)
    end
    [8, 396].each do |x|
      rect(b, x, 43, 18, 37, 19, 17, 18)
      rect(b, x + 2, 45, 14, 33, 130, 111, 76)
      rect(b, x + 4, 47, 10, 29, 63, 58, 47)
      [49, 69].each do |y|
        rect(b, x + 5, y, 8, 7, 20, 19, 19)
        rect(b, x + 5, y, 6, 5, 169, 150, 107)
        rect(b, x + 7, y + 2, 4, 1, 56, 49, 37)
      end
    end
    # A burgundy inset plaque, with a shadowed serif title.
    rect(b, 145, 4, 132, 31, 20, 17, 18)
    rect(b, 139, 10, 144, 19, 20, 17, 18)
    rect(b, 146, 6, 130, 27, 148, 123, 81)
    rect(b, 141, 12, 140, 15, 148, 123, 81)
    rect(b, 148, 8, 126, 23, 77, 28, 32)
    rect(b, 144, 13, 134, 12, 77, 28, 32)
    b.font.name = ["SimSun", "楷体"]
    label(b, 147, 8, 130, 25, "飞龙探云手", 20, Color.new(15, 10, 10), 1)
    label(b, 146, 7, 130, 25, "飞龙探云手", 20, Color.new(223, 202, 155), 1)
    [54, 286].each do |x|
      rect(b, x, 21, 82, 1, 19, 18, 18)
      rect(b, x + 6, 20, 70, 1, 137, 116, 79)
    end

    @bar = make_sprite(@bar_width + 4, @bar_height + 4,
      @bar_x - 2, @bar_y - 2, 503)
    b = @bar.bitmap
    rect(b, 0, 0, b.width, b.height, 133, 113, 77)
    rect(b, 1, 1, b.width - 2, b.height - 2, 7, 9, 12)
    rect(b, 2, 2, @bar_width, 1, 0, 0, 0)
    x = 10
    while x < @bar_width
      height = x % 50 == 0 ? 7 : 4
      rect(b, x + 2, @bar_height + 1 - height, 2, height, 98, 91, 73)
      x += 10
    end

    @zone = make_sprite(@bar_width, @bar_height, @bar_x, @bar_y, 504)
    update_zone

    # The bright needle stays above the target and marks its exact hit point.
    @cursor = make_sprite(11, @bar_height + 16, 0, @bar_y - 8, 506)
    b = @cursor.bitmap
    rect(b, 3, 7, 5, @bar_height + 2, 0, 0, 0, 220)
    rect(b, 4, 7, 3, @bar_height + 2, 136, 108, 67)
    rect(b, 5, 7, 1, @bar_height + 2, 255, 238, 215)
    5.times do |i|
      rect(b, i, i + 1, 11 - i * 2, 1, 233, 218, 198)
      rect(b, 5 - i, @bar_height + 10 + i, 1 + i * 2, 1, 188, 65, 70)
    end
    @cursor_width = 11
    update_cursor
  end

  def make_sprite(width, height, x, y, z)
    sprite = Sprite.new(@viewport)
    sprite.bitmap = Bitmap.new(width, height)
    sprite.x = x
    sprite.y = y
    sprite.z = z
    @sprites << sprite
    sprite
  end

  def rect(bitmap, x, y, width, height, r, g, b, a = 255)
    bitmap.fill_rect(x, y, width, height, Color.new(r, g, b, a))
  end

  def label(bitmap, x, y, width, height, text, size, color, align = 0)
    bitmap.font.size = size
    bitmap.font.bold = false
    bitmap.font.color = color
    bitmap.draw_text(x, y, width, height, text, align)
  end

  def update_zone
    width = [$game_map.steal_zone_width, @bar_width].min
    left = (@bar_width - width) / 2
    b = @zone.bitmap
    b.clear
    rect(b, left, 0, width, @bar_height, 91, 29, 37)
    rect(b, left, 0, width, 1, 203, 88, 88)
    rect(b, left, @bar_height - 1, width, 1, 203, 88, 88)
    rect(b, left, 0, 2, @bar_height, 227, 143, 125)
    rect(b, left + width - 2, 0, 2, @bar_height, 227, 143, 125)
    # Hatching keeps the target distinct without relying on its red color.
    x = left + 5
    while x < left + width - 3
      rect(b, x, 5, 1, @bar_height - 10, 134, 54, 61)
      x += 6
    end
  end

  def update_cursor
    x = [[$game_map.steal_cursor_x, 0].max, @bar_width].min
    @cursor.x = @bar_x + x - @cursor_width / 2
  end

  # Compatibility entry point: results are handled by the calling event.
  def show_result(success)
  end

  def dispose
    return if @disposed
    @sprites.each do |sprite|
      sprite.bitmap.dispose unless sprite.bitmap.disposed?
      sprite.dispose unless sprite.disposed?
    end
    @disposed = true
  end

  def disposed?
    @disposed
  end
end

#==============================================================================
# ■ Scene_Map 扩展
#==============================================================================
class Scene_Map
  attr_accessor :steal_sprites
  
  alias steal_main main
  def main
    @steal_sprites = nil
    steal_main
  end
  
  alias steal_update update
  def update
    steal_update
    
    if $game_map.steal_active
      if @steal_sprites.nil? or @steal_sprites.disposed?
        @steal_sprites = Sprite_StealQTE.new
      end
      update_steal_qte
    else
      if @steal_sprites and not @steal_sprites.disposed?
        @steal_sprites.dispose
        @steal_sprites = nil
      end
    end
  end
  
  def update_steal_qte
    if $game_map.steal_result == :none
      $game_map.steal_cursor_x += $game_map.steal_cursor_speed * $game_map.steal_direction
      
      if $game_map.steal_cursor_x >= Steal_Config::BAR_WIDTH
        $game_map.steal_cursor_x = Steal_Config::BAR_WIDTH
        $game_map.steal_direction = -1
      elsif $game_map.steal_cursor_x <= 0
        $game_map.steal_cursor_x = 0
        $game_map.steal_direction = 1
      end
      
      @steal_sprites.update_cursor if @steal_sprites and not @steal_sprites.disposed?
    end
    
    if $game_map.steal_result == :none
      if Input.trigger?(Input::C)
        center = Steal_Config::BAR_WIDTH / 2
        half = $game_map.steal_zone_width / 2
        cursor_x = $game_map.steal_cursor_x
        
        if (cursor_x - center).abs <= half
          $game_map.steal_result = :success
        else
          $game_map.steal_result = :fail
        end
        $game_map.steal_active = false
      end
      
      if Input.trigger?(Input::B)
        $game_map.steal_result = :fail
        $game_map.steal_active = false
      end
    end
  end
end

#==============================================================================
# ■ 事件调用接口
#==============================================================================
module Steal
  def self.start(rarity = 3)
    return if $game_map.steal_active
    
    $game_map.steal_zone_width = Steal_Config.zone_width(rarity)
    $game_map.steal_cursor_speed = Steal_Config.cursor_speed(rarity)
    $game_map.steal_cursor_x = Steal_Config::BAR_WIDTH / 2
    $game_map.steal_direction = [1, -1][rand(2)]
    $game_map.steal_result = :none
    $game_map.steal_finish_timer = 0
    $game_map.steal_active = true
  end
end