# Formation menu presentation. The game data, unlock switches and equip method
# are defined in the formation system above this scene.
class Scene_Formation
  TYPES = ["双人", "三人", "四人"]
  ROWS = 8
  INK = Color.new(235, 234, 224)
  JADE = Color.new(160, 222, 182)
  ROSE = Color.new(240, 161, 157)
  GOLD = Color.new(230, 204, 157)
  EDGE = Color.new(163, 221, 225)
  FLAVOR = Color.new(201,194,180)
  # Each entry lists party-wide effects followed by the original flavor text.
  EFFECTS = {
    1 => [[["能力","+20%"]],"但是由于受到⑨的影响，似乎用完之后拿不到经验了……"],
    2 => [[["力量","+10%"],["攻击","+5%"],["魔力","-10%"]],"适合短兵相接的战斗。"],
    3 => [[["所有属性","+3%"],["免疫","速度、灵巧下降"]],"适合赏花季节摆布的阵法。"],
    4 => [[["命中","+12%"],["回避","-12%"],["免疫","点燃"]],"似乎是气急败坏了应该叫败火阵。"],
    5 => [[["基础属性","+8%"],["双防","-12%"]],"四个人终于可以被称作“阵”了。"],
    6 => [[["免疫","中毒"]],"多亏了铃兰小姐的帮助呢~"],
    7 => [[["最大生命","+12%"],["免疫","病气"]],"不过不死鸟和凤凰好像不是一种东西吧……"],
    8 => [[["双防","+12%"]],"也许是爱丽丝所铸下的人偶天险吧。"],
    9 => [[["灵巧","+20%"]],"不入虎穴焉得虎子。"],
    10 => [[["力量、魔力","+5%"],["攻击","+10%"],["免疫","力量、魔力下降"],["最大灵力","-10%"]],"鲍信肘击先肘充钱少的再肘官阶低的。"],
    11 => [[["物理防御","+16%"]],"白狼天狗坚不可摧的战线。"],
    12 => [[["力量、魔力","+18%"],["速度、灵巧","+8%"],["闪避率","-50%"]],"叽里咕噜啥呢干就完了。"],
    13 => [[["最大灵力","+12%"]],"真羡慕巫女小姐拿灵力当血条的能力啊~"],
    14 => [[["命中率","+28%"],["魔力、力量","-12%"],["免疫","黑暗"]],"这下总算能打中人了。"],
    15 => [[["七曜抗性","+50%"],["速度、灵巧","-15%"]],"不动的大图书馆的美德。"],
    16 => [[["力量、魔力、灵巧","-10%"],["速度","+22%"],["闪避","+12%"]],"到全世界任何一个地方跑得都是最快的。"],
    17 => [[["魔法防御","+16%"],["物理防御","-16%"],["免疫","死亡"]],"摆这个阵法时也许能体会到摸鱼的日常。"],
    18 => [[["速度","+12%"],["免疫","速度下降"]],"在此过程中也许能领悟到风林火山的奥义。"],
    19 => [[["速度、灵巧","+8%"]],"燕子也许真能当暗器用。"],
    20 => [[["生命、灵力","-10%"],["免疫","睡眠、麻痹、眩晕、混乱"]],"诱敌深入，出奇制胜。"]
  }
  EFFECTS[21] = EFFECTS[20]

  def main
    @background = Sprite.new
    @background.z = TouhouMenuLayers::BACKGROUND
    @background.bitmap = RPG::Cache.windowskin("formationBackground")
    @overlay = Sprite.new
    @overlay.z = TouhouMenuLayers::CONTENT
    @canvas = @overlay.bitmap = Bitmap.new(640,480)
    @walkers = []
    @tick = 0
    @list_focus = false
    select_type([[$game_party.actors.size,2].max,4].min)
    Graphics.transition
    while $scene == self
      Graphics.update
      Input.update
      update
    end
    Graphics.freeze
  ensure
    clear_walkers if @walkers
    @overlay.dispose if @overlay
    @canvas.dispose if @canvas
    @background.dispose if @background
  end

  def select_type(type)
    @type = type
    @items = FORMATION_DATA.select do |data|
      data[2] == type && (data[3].nil? || $game_switches[data[3]])
    end
    @index = @top = 0
    refresh
  end

  def update
    @tick = (@tick + 1) % 24
    animate if @tick % 6 == 0
    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      if @list_focus
        @list_focus = false
        refresh
      else
        $scene = Scene_Menu.new(0)
      end
    elsif Input.trigger?(Input::C)
      if !@list_focus
        @list_focus = true
        $game_system.se_play($data_system.decision_se)
        refresh
      elsif @type == $game_party.actors.size
        apply_formation(@items[@index][0])
        $game_system.se_play($data_system.decision_se)
        $scene = Scene_Menu.new(0)
      else
        $game_system.se_play($data_system.buzzer_se)
      end
    elsif @list_focus
      step = direction(Input::UP, Input::DOWN)
      return if step == 0 || @items.size < 2
      @index = (@index + step) % @items.size
      @top = [[@top, @index].min, @index - ROWS + 1].max
      $game_system.se_play($data_system.cursor_se)
      refresh
    else
      step = direction(Input::LEFT, Input::RIGHT)
      step = direction(Input::UP, Input::DOWN) if step == 0
      return if step == 0
      $game_system.se_play($data_system.cursor_se)
      select_type(2 + (@type - 2 + step) % 3)
    end
  end

  def direction(previous, following)
    return -1 if Input.repeat?(previous)
    return 1 if Input.repeat?(following)
    0
  end

  def label(x,y,width,height,string,size,color=INK)
    @canvas.font.name = Font.default_name
    @canvas.font.size = size
    @canvas.font.color = color
    @canvas.draw_text(x,y,width,height,string)
  end

  def refresh
    @canvas.clear
    title = RPG::Cache.windowskin("formationTitle")
    @canvas.blt(30,35,title,title.rect)
    TYPES.each_with_index do |caption,i|
      x = 34 + 67*i
      selected = i+2 == @type
      label(x,80,54,28,caption,20,selected ? EDGE : INK)
      @canvas.fill_rect(x,107,43,2,EDGE) if selected && !@list_focus
    end
    active_id = current_formation_id
    active_id = get_free_formation_id if active_id == 0
    @items[@top,ROWS].each_with_index do |entry,i|
      y = 119 + 32*i
      if @list_focus && @top+i == @index
        selection = RPG::Cache.windowskin("formationSelection")
        @canvas.blt(30,y,selection,selection.rect)
      end
      label(37,y,20,28,"◆",15,JADE) if active_id == entry[0]
      label(59,y,155,28,entry[1],20)
    end
    label(34,397,87,36,"◆ 已装备",17,JADE)
    label(124,397,108,36,get_current_formation_name,20)
    data = @items[@index]
    label(267,43,167,39,data[1],29,INK)
    rule = RPG::Cache.windowskin("formationTitleRule")
    @canvas.blt(268,84,rule,rule.rect)
    count = $game_party.actors.size
    status = count == @type ? "○可装备" : "×人数不匹配" % [@type,count]
    label(433,49,182,31,status,17,count == @type ? JADE : GOLD)
    rows, flavor = EFFECTS[data[0]] || [[["自由阵","无特殊效果"]],""]
    y = 96
    rows.each do |key,value|
      label(268,y,132,27,key,17)
      color = INK
      color = JADE if value.index("+") == 0
      color = ROSE if value.index("-") == 0
      label(408,y,201,27,value,18,color)
      y += 28
    end
    @canvas.font.name = Font.default_name
    @canvas.font.size = 16
    line = ""
    flavor.scan(/./mu).each do |char|
      if @canvas.text_size(line + char).width > 335
        label(268,y+5,340,23,line,16,FLAVOR)
        y += 22
        line = ""
      end
      line += char
    end
    label(268,y+5,340,23,line,16,FLAVOR)
    build_walkers(data[0])
  end

  def clear_walkers
    @walkers.each {|sprite| sprite.dispose}
    @walkers.clear
  end

  def build_walkers(id)
    clear_walkers
    positions = FORMATION_PREVIEW[id]
    xs = positions.collect {|pos| pos[0]}
    ys = positions.collect {|pos| pos[1]}
    cx = (xs.min + xs.max)/2
    cy = (ys.min + ys.max)/2
    matched = $game_party.actors.size == @type
    positions.each_with_index do |pos,i|
      actor = matched ? $game_party.actors[i] : nil
      name = actor ? actor.character_name : "h_crowd"
      hue = actor ? actor.character_hue : 0
      sprite = Sprite.new
      @walkers << sprite
      sprite.bitmap = RPG::Cache.character(name,hue)
      w,h = sprite.bitmap.width/4,sprite.bitmap.height/4
      sprite.ox,sprite.oy = w/2,h
      sprite.x = 435 + (pos[0]-cx)*1.42
      sprite.y = 368 + (pos[1]-cy)*0.86
      sprite.z = TouhouMenuLayers::CONTENT + sprite.y
      sprite.opacity = actor ? 255 : 145
    end
    animate
  end

  def animate
    @walkers.each do |sprite|
      w,h = sprite.bitmap.width/4,sprite.bitmap.height/4
      sprite.src_rect.set(@tick/6*w,2*h,w,h)
    end
  end
end
