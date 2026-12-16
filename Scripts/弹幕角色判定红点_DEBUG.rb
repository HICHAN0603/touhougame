#==============================================================================
# 【DEBUG 测试脚本开始：弹幕角色判定红点】
# 本段只显示判定中心，不改变碰撞范围、伤害或角色移动。
# 删除方法：在 RPG Maker XP 脚本编辑器中，直接删除整段
# 「DEBUG-弹幕角色判定红点（可整段删除）」即可，不需要修改其他脚本。
# 临时关闭：把下面 ENABLED = true 改成 ENABLED = false。
# 此段应位于「弹幕系统」「|-弹幕系统自机判定」之后、Main 之前。
#------------------------------------------------------------------------------
# 红点读取弹幕系统的公共判定点，显示大小仅供观察。
#==============================================================================
module DanmakuHitpointDebug
  ENABLED = true

  # 直接用 Bitmap 生成红色圆点，无需添加图片素材。
  def self.create_dot(viewport, radius)
    border_radius = radius + 1
    size = border_radius * 2 + 1
    bitmap = Bitmap.new(size, size)
    red = Color.new(255, 0, 0, 255)
    white = Color.new(255, 255, 255, 255)
    for y in 0...size
      for x in 0...size
        distance = (x - border_radius) ** 2 + (y - border_radius) ** 2
        if distance <= radius ** 2
          bitmap.set_pixel(x, y, red)
        elsif distance <= border_radius ** 2
          bitmap.set_pixel(x, y, white)
        end
      end
    end
    sprite = Sprite.new(viewport)
    sprite.bitmap = bitmap
    sprite.ox = border_radius
    sprite.oy = border_radius
    sprite.z = 100000
    sprite.visible = false
    return sprite
  end
end

class Spriteset_Map
  alias danmaku_hitpoint_debug_original_update update
  def update
    danmaku_hitpoint_debug_original_update
    update_danmaku_hitpoint_debug
  end

  def update_danmaku_hitpoint_debug
    show = DanmakuHitpointDebug::ENABLED &&
           $game_switches != nil && $game_switches[171] &&
           $game_player != nil
    unless show
      if @danmaku_hitpoint_debug_sprites != nil
        for sprite in @danmaku_hitpoint_debug_sprites
          sprite.visible = false unless sprite.disposed?
        end
      end
      return
    end
    # 原地图 initialize 内会调用 update，所以在 viewport 就绪后延迟生成。
    # RGSS1 的 Viewport 没有 disposed?；释放由 Spriteset_Map 的 dispose 管理。
    return if @viewport2 == nil
    if @danmaku_hitpoint_debug_sprites == nil
      @danmaku_hitpoint_debug_sprites = [
        DanmakuHitpointDebug.create_dot(@viewport2, 2)
      ]
    end
    dot = @danmaku_hitpoint_debug_sprites[0]
    dot.x = $game_player.danmaku_hit_x
    dot.y = $game_player.danmaku_hit_y
    dot.visible = true
  end

  alias danmaku_hitpoint_debug_original_dispose dispose
  def dispose
    # 先释放独立生成的红点和 Bitmap，再让原地图代码释放 viewport。
    if @danmaku_hitpoint_debug_sprites != nil
      for sprite in @danmaku_hitpoint_debug_sprites
        bitmap = sprite.bitmap
        sprite.dispose unless sprite.disposed?
        bitmap.dispose if bitmap != nil && !bitmap.disposed?
      end
      @danmaku_hitpoint_debug_sprites = nil
    end
    danmaku_hitpoint_debug_original_dispose
  end
end
#==============================================================================
# 【DEBUG 测试脚本结束：弹幕角色判定红点】
#==============================================================================
