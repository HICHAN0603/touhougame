#==============================================================================
# ■ Scene_Equip_AffixHint
#------------------------------------------------------------------------------
#  装备候选列表中的词缀说明。只读取现有词缀与状态数据，不修改装备逻辑。
#==============================================================================

module EquipAffixHintText
  def self.effect_for(affix_name)
    entry = $affix_pool[affix_name] if defined?($affix_pool) && $affix_pool
    if entry && entry[:state_id]
      state = $data_states[entry[:state_id]] if $data_states
      if state && state.name
        effect = state.name[/（([^）]+)）/, 1]
        return effect if effect && effect != ""
      end
    end

    # 抗性词缀的状态名称没有括号说明时，提供简短的直观解释。
    if affix_name =~ /\A抗(.+)\z/
      target = $1
      elements = ["火", "金", "土", "木", "水", "日", "月"]
      return target + (elements.include?(target) ? "属性抗性" : "状态抗性")
    end
    return "效果未设定"
  end
end

class Sprite_EquipAffixHint < Sprite
  WIDTH = 332
  LINE_HEIGHT = 26

  def initialize
    super()
    self.z = 1200
    self.visible = false
    @current_key = nil
  end

  def show_for(item, item_window)
    affixes = item.affix_data[:affixes] || []
    if affixes.empty?
      self.visible = false
      return
    end

    key = [item.id, affixes.join("\000")]
    if @current_key != key
      redraw(affixes)
      @current_key = key
    end

    row_y = item_window.y + 16 + item_window.index * 32 - item_window.oy
    self.x = item_window.x + (item_window.width - WIDTH) / 2
    self.y = [row_y - self.bitmap.height - 4, 64].max
    self.visible = true
  end

  def hide
    self.visible = false
  end

  def redraw(affixes)
    old_bitmap = self.bitmap
    height = 34 + affixes.size * LINE_HEIGHT
    self.bitmap = Bitmap.new(WIDTH, height)
    old_bitmap.dispose if old_bitmap
    bitmap = self.bitmap

    # 与装备界面的深蓝银饰保持一致，但让文字区域尽量简洁。
    height.times do |y|
      bitmap.fill_rect(1, y, WIDTH - 2, 1,
        Color.new(12 + y / 18, 24 + y / 12, 37 + y / 10, 244))
    end
    silver = Color.new(190, 201, 211)
    dim_silver = Color.new(94, 113, 129)
    bitmap.fill_rect(0, 0, WIDTH, 1, silver)
    bitmap.fill_rect(0, height - 1, WIDTH, 1, silver)
    bitmap.fill_rect(0, 0, 1, height, silver)
    bitmap.fill_rect(WIDTH - 1, 0, 1, height, silver)
    bitmap.fill_rect(4, 4, WIDTH - 8, 1, dim_silver)
    bitmap.fill_rect(4, height - 5, WIDTH - 8, 1, dim_silver)
    bitmap.fill_rect(8, 28, WIDTH - 16, 1, dim_silver)
    bitmap.fill_rect(8, 8, 15, 2, silver)
    bitmap.fill_rect(WIDTH - 23, 8, 15, 2, silver)

    bitmap.font.size = 17
    bitmap.font.color = Color.new(188, 207, 222)
    bitmap.draw_text(15, 3, WIDTH - 30, 24, "词缀效果")

    affixes.each_with_index do |name, i|
      y = 31 + i * LINE_HEIGHT
      rarity = $affix_pool[name][:rarity] if $affix_pool[name]
      color_data = AFFIX_RARITY[rarity] if rarity
      bitmap.font.color = color_data ? color_data[:color] : silver
      bitmap.draw_text(15, y, 78, 23, name)
      bitmap.font.color = Color.new(235, 237, 236)
      bitmap.draw_text(90, y, WIDTH - 105, 23, EquipAffixHintText.effect_for(name))
    end
  end

  def dispose
    self.bitmap.dispose if self.bitmap && !self.bitmap.disposed?
    super
  end
end

class Scene_Equip
  alias affix_hint_main main
  def main
    @affix_hint = Sprite_EquipAffixHint.new
    affix_hint_main
  ensure
    @affix_hint.dispose if @affix_hint && !@affix_hint.disposed?
    @affix_hint = nil
  end

  alias affix_hint_update update
  def update
    affix_hint_update
    return unless @affix_hint
    item = @item_window.item if @item_window && @item_window.active
    if item && item.is_a?(RPG::Armor) &&
       item.respond_to?(:affix_data) && item.affix_data
      @affix_hint.show_for(item, @item_window)
    else
      @affix_hint.hide
    end
  end
end
