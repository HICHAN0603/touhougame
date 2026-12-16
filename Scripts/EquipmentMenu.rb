# 装备页正文。这里的键是词缀池使用的名字，也是独立装备存档中的名字。
AFFIX_DESCRIPTIONS = {
  "铁壁"=>"物防 +10%。", "韧性"=>"最大 HP +10%。", "活力"=>"每回合回复最大 HP 的 3%。",
  "强力"=>"力量 +10%。", "睿智"=>"魔力 +10%。", "强韧"=>"物防、魔防各 +10%。",
  "抗火"=>"提高火属性抗性。", "抗金"=>"提高金属性抗性。", "抗土"=>"提高土属性抗性。",
  "抗木"=>"提高木属性抗性。", "抗水"=>"提高水属性抗性。", "抗日"=>"提高日属性抗性。",
  "抗月"=>"提高月属性抗性。", "强攻"=>"攻击力 +10%。", "精准"=>"灵巧 +10%。",
  "轻盈"=>"速度 +10%。", "魔盾"=>"魔防 +10%。", "瞄准"=>"命中倍率 +15%，灵巧 +10%。",
  "魔涌"=>"最大 SP +10%。", "锐利"=>"攻击力 +10%，暴击率 +5%。", "迷雾"=>"回避修正 +10。",
  "钢壁"=>"物防 +15%。", "坚盾"=>"最大 HP +15%。", "魔铠"=>"魔防 +15%。",
  "重刀"=>"力量 +15%。", "敏锐"=>"灵巧 +15%。", "疾风"=>"速度 +15%。",
  "奥术"=>"魔力 +15%。", "狙击"=>"命中倍率 +30%，灵巧 +10%。",
  "抗揍"=>"提高无属性抗性。", "魔爆"=>"最大 SP +15%。",
  "抗毒"=>"抵抗中毒。", "抗沉默"=>"抵抗沉默。", "抗黑暗"=>"抵抗黑暗。",
  "抗眩晕"=>"抵抗眩晕。", "抗混乱"=>"抵抗混乱。", "抗睡眠"=>"抵抗睡眠。",
  "抗麻痹"=>"抵抗麻痹。", "再生"=>"每回合回复最大 HP 的 5%。",
  "冥想"=>"每回合回复最大 SP 的 5%。", "幻影"=>"回避修正 +5。", "专注"=>"吟唱时间缩短 15%。",
  "巨力"=>"力量 +20%。", "龙鳞"=>"物防 +20%。", "圣盾"=>"魔防 +20%。",
  "瞬影"=>"速度 +20%。", "玄秘"=>"魔力 +20%。", "蒙攻"=>"攻击力 +25%。",
  "心流"=>"吟唱时间缩短 30%。", "嗜血"=>"暴击后回复最大 HP 的 5%。",
  "灵感"=>"暴击后回复最大 SP 的 5%。", "非人"=>"提高对人族特效的抗性。",
  "残忍"=>"暴击倍率 +0.3。", "处决"=>"暴击率 +20%。", "间隙"=>"吟唱时间缩短 50%。",
  "天命"=>"最大 HP、SP、攻防、四维和命中倍率各 +5%。", "虚空"=>"回避修正 +15。",
  "贤者"=>"提高幻属性抗性。", "屠戮"=>"暴击倍率 +0.5。", "永生"=>"每回合回复最大 HP 的 10%。"
}

module EquipmentMenuItems
  def armor_view(id)
    data = $game_system.affix_armors && $game_system.affix_armors[id]
    return $data_armors[id] unless data
    base = $data_armors[data[:base_id]]
    return nil unless base
    item = base.dup
    item.id = id
    item.affix_data = data
    item.name = ([base.name] + (data[:affixes] || [])).join("·")
    item
  end

  def equipped_item(slot)
    id = @actor.get_equip_id(slot)
    slot == 0 ? $data_weapons[id] : armor_view(id)
  end

  def candidates(slot)
    klass = $data_classes[@actor.class_id]
    if slot == 0
      return $data_weapons.compact.select {|w| klass.weapon_set.include?(w.id) && $game_party.weapon_number(w.id)>0}
    end
    items = $data_armors.compact.select do |a|
      a.kind == slot-1 && klass.armor_set.include?(a.id) && $game_party.armor_number(a.id)>0
    end
    if $game_system.affix_armors
      $game_system.get_all_affix_armors.each do |record|
        base = $data_armors[record[:base_id]]
        id = record[:id]
        next unless base && base.kind == slot-1 && @actor.equippable?(base)
        items << armor_view(id) if $game_party.armor_number(id)>0
      end
    end
    items
  end
end

class Scene_Equip
  include EquipmentMenuItems
  INK = Color.new(238,235,222)
  DIM = Color.new(183,199,198)
  JADE = Color.new(150,230,196)
  ROSE = Color.new(238,155,151)
  STATS = [:atk,:pdef,:mdef,:eva,:str,:dex,:agi,:int]
  STAT_NAMES = ["攻击","物防","魔防","回避","力量","灵巧","速度","魔力"]
  def main
    @actor = $game_party.actors[@actor_index]
    @slot = @equip_index
    @choosing = false
    @background = Sprite.new
    @background.z = TouhouMenuLayers::BACKGROUND
    @background.bitmap = RPG::Cache.windowskin("equipmentBackground")
    @layer = Sprite.new
    @layer.z = TouhouMenuLayers::CONTENT
    @canvas = @layer.bitmap = Bitmap.new(640,480)
    @detail_page = 0
    load_slot
    draw
    Graphics.transition
    while $scene == self
      Graphics.update
      Input.update
      update
    end
    Graphics.freeze
  ensure
    @layer.dispose if @layer
    @canvas.dispose if @canvas
    @background.dispose if @background
  end

  def load_slot
    @items = candidates(@slot)
    @index = @top = @detail_page = 0
  end

  def update
    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      return $scene = Scene_Menu.new unless @choosing
      @choosing = false
    elsif Input.trigger?(Input::C)
      if @choosing
        item = @items[@index]
        @actor.equip(@slot,item ? item.id : 0)
        $game_system.se_play($data_system.equip_se)
        @choosing = false
        load_slot
      else
        if @actor.equip_fix?(@slot)
          $game_system.se_play($data_system.buzzer_se)
          return
        end
        $game_system.se_play($data_system.decision_se)
        @choosing = true
        @index = @top = 0
      end
    elsif Input.trigger?(Input::L) || Input.trigger?(Input::R)
      step = Input.trigger?(Input::R) ? 1 : -1
      if !@choosing
        $game_system.se_play($data_system.cursor_se)
        return $scene = Scene_Equip.new((@actor_index+step)%$game_party.actors.size,@slot)
      end
      move_candidate(step*5,false)
    elsif Input.repeat?(Input::UP) || Input.repeat?(Input::DOWN)
      step = Input.repeat?(Input::UP) ? -1 : 1
      if @choosing
        move_candidate(step,Input.trigger?(step<0 ? Input::UP : Input::DOWN))
      else
        @slot = (@slot+step)%5
        load_slot
        $game_system.se_play($data_system.cursor_se)
      end
    elsif @page_count > 1 && (Input.trigger?(Input::LEFT) || Input.trigger?(Input::RIGHT))
      @detail_page = (@detail_page + (Input.trigger?(Input::RIGHT) ? 1 : -1)) % @page_count
      draw
      return
    else
      return
    end
    @detail_page = 0
    draw
  end

  def move_candidate(step,wrap)
    return if @items.empty?
    target = @index + step
    target = wrap ? target % @items.size : [[target,0].max,@items.size-1].min
    return if target == @index
    @index = target
    @top = [[@top,@index].min,@index-4].max
    $game_system.se_play($data_system.cursor_se)
  end

  def text(x,y,w,h,value,size=17,color=INK,align=0)
    @canvas.font.size = size
    @canvas.font.color = color
    @canvas.draw_text(x,y,w,h,value.to_s,align)
  end

  def affixes(item)
    item && item.respond_to?(:affix_data) && item.affix_data ? (item.affix_data[:affixes] || []) : []
  end

  def name_color(names)
    ranks = [:legendary,:epic,:uncommon,:common]
    rank = ranks.find {|r| names.any? {|n| $affix_pool[n] && $affix_pool[n][:rarity]==r}}
    rank ? AFFIX_RARITY[rank][:color] : INK
  end

  def cursor(x,y,width)
    @canvas.blt(x+5,y,RPG::Cache.windowskin("formationSelection"),Rect.new(3,2,[width-5,185].min,24),125)
    6.times {|i| @canvas.fill_rect(x+i,y+5+i,2,2,JADE); @canvas.fill_rect(x+i,y+15-i,2,2,JADE)}
  end

  def draw_item_icon(item,x,y)
    return unless item && !item.icon_name.to_s.empty?
    icon = RPG::Cache.icon(item.icon_name)
    @canvas.blt(x,y,icon,Rect.new(0,0,24,24))
  end

  def draw
    @canvas.clear
    title = RPG::Cache.windowskin("equipmentTitle")
    @canvas.blt(88-title.width/2,21,title,title.rect)
    face = @actor.id.to_s+"_Q"
    if FileTest.exist?("Graphics/Faces/"+face+".png")
      bmp = RPG::Cache.load_bitmap("Graphics/Faces/",face)
      w,h = [bmp.width,140].min,[bmp.height,88].min
      @canvas.blt(88-w/2,103-h/2,bmp,Rect.new((bmp.width-w)/2,(bmp.height-h)/2,w,h))
    else
      bmp = RPG::Cache.character(@actor.character_name,@actor.character_hue)
      w,h = bmp.width/4,bmp.height/4
      @canvas.blt(88-w/2,102-h/2,bmp,Rect.new(0,0,w,h))
    end
    text(17,148,143,28,@actor.name,19,INK,1)
    candidate = @items[@index]
    preview = @actor.equipment_preview(@slot,candidate ? candidate.id : 0) if @choosing
    STATS.each_with_index do |stat,i|
      y = 189+i*30+(i>=4 ? 8 : 0)
      text(26,y,47,28,STAT_NAMES[i],16,DIM)
      old = @actor.send(stat)
      value = preview ? preview.send(stat) : old
      color = value>old ? JADE : (value<old ? ROSE : INK)
      text(62,y,92,28,value==old ? old : "%d → %d" % [old,value],16,color,2)
    end
    words = $data_system.words
    slots = [words.weapon,words.armor1,words.armor2,words.armor3,words.armor4]
    text(186,65,180,32,"装备部位",20)
    text(397,65,218,32,slots[@slot],19)
    slots.each_with_index do |name,i|
      y = 109+i*31
      if i==@slot
        @choosing ? text(175,y,13,24,"◆",12,JADE) : cursor(177,y,202)
      end
      item = equipped_item(i)
      text(188,y,41,26,name,16,DIM)
      draw_item_icon(item,231,y+1)
      text(258,y,128,26,item ? item.name : "未装备",16,name_color(affixes(item)))
    end
    text(402,109,205,26,"无可用装备",16,DIM) if @items.empty?
    @items[@top,5].each_with_index do |item,i|
      y = 109+i*31
      cursor(389,y,229) if @choosing && @index==@top+i
      amount = item.is_a?(RPG::Weapon) ? $game_party.weapon_number(item.id) : $game_party.armor_number(item.id)
      draw_item_icon(item,402,y+1)
      text(430,y,amount>1 ? 146 : 186,26,item.name,17,name_color(affixes(item)))
      text(577,y,39,26,"×"+amount.to_s,14,DIM,2) if amount>1
    end
    draw_details(@choosing ? candidate : equipped_item(@slot))
  end

  def draw_details(item)
    text(186,275,190,26,@choosing ? "准备换上" : "当前装备",16,DIM)
    @page_count = 1
    unless item
      text(188,312,410,30,@choosing ? "卸下此部位装备" : "未装备",18)
      return
    end
    draw_item_icon(item,188,307)
    names = affixes(item)
    text(219,303,395,32,item.name,21,name_color(names))
    rows = []
    @canvas.font.size = 16
    item.description.to_s.split(/\r?\n/).each do |paragraph|
      line = ""
      paragraph.scan(/./mu).each do |ch|
        if @canvas.text_size(line+ch).width>420
          rows << [nil,line]
          line = ""
        end
        line += ch
      end
      rows << [nil,line]
    end
    names.each {|name| rows << [name,EquipAffixHintText.effect_for(name)]}
    @page_count = [(rows.size+4)/5,1].max
    text(458,275,155,25,"← → 翻阅说明",14,DIM,2) if @page_count>1
    rows[@detail_page*5,5].each_with_index do |pair,i|
      name,description = pair
      y = 338+i*23
      if name
        text(188,y,72,23,name,17,name_color([name]))
        text(262,y,350,23,description,16)
      else
        text(188,y,425,23,description,16)
      end
    end
  end
end
