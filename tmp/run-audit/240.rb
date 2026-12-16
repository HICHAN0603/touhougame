# encoding: UTF-8
# RGSS1 / Ruby 1.8. Shared talent display; learning and effects are separate.
# Insert after the menu scripts and before Main.
# 天赋界面共用绘制；后续section处理加点。爱丽丝与魔理沙的战斗效果分别由后续section接入。
# 放在环形菜单等相关脚本之后、Main之前；以下按配置、场景、菜单接入分段说明。

#==============================================================================
# ■ 天赋界面配置与绘图工具
#==============================================================================
module TouhouTalentUI
  # 开关8控制入口；变量4、5分别保存魔理沙、爱丽丝的可用天赋点。
  SWITCH_ID = 8
  POINT_VARIABLES = {1 => 4, 2 => 5}
  # 左下角状态贴图原尺寸显示；三个圆依次为等级、已投入、剩余点数。
  STATUS_IMAGES = {1 => "marisa_status", 2 => "alice_status"}
  STATUS_CIRCLES = [[17,9,40,38],[68,38,40,38],[94,91,39,38]]
  # [icon/name, center x, center y, prerequisites, description lines]
  # 每项依次为：[图标文件名兼天赋名，中心X，中心Y，全部必需的前置编号，说明行数组]。
  # 坐标基于640×480画面；前置列表用于连线、说明及全部满足式解锁。
  NODES = {
    1 => ["流星驱动",219,302,[],["速度增加10%。"]],
    2 => ["星辰狂欢",219,204,[1],["星星相关技能的基础威力增加25%。"]],
    3 => ["小行星带",146,204,[1],["烈火星、寒霜星、极电星增加「多重打击2」属性。"]],
    4 => ["彗星狂飙",66,204,[1],["取消彗星的冷却限制。","星星相关技能的咏唱时间缩短50%。"]],
    5 => ["奥尔特云",146,106,[2,3,4],["天仪下速度、灵巧额外增加15%；受伤后30%概率反击。","咏唱中不会发动反击。"]],
    6 => ["掠日彗星",219,106,[5],["彗星基础威力增加100，暴击后可以连续发动。"]],
    7 => ["黑洞边缘",313,302,[],["日属性伤害增加20%。"]],
    8 => ["广域极限火花",313,204,[7,2,11],["超究极火花消耗剩余全部MP，按消耗的MP增加伤害。"]],
    9 => ["万重花火",313,106,[8,6,15],["习得「万重火花」。"]],
    10 => ["射向幼月",408,302,[],["魔力增加10%。"]],
    11 => ["开放宇宙",408,204,[10],["所有镭射类技能增加无视敌人20%的魔法防御，","且所有镭射技能命中率提高10%。"]],
    12 => ["射击回声",497,204,[10],["使用镭射类技能后，返还实际消耗MP的20%。"]],
    13 => ["声光冲击",575,204,[10],["暴击率增加5个百分点，暴击倍率增加0.2。"]],
    14 => ["无尽镭射",497,106,[11,12,13],["镭射类技能的伤害增加20%。"]],
    15 => ["大十字",408,106,[14],["习得魔十星「大十字」。"]]
  }

  # 爱丽丝按参考图分为左右两支、四排；多前置均须全部满足。
  # 爱丽丝使用独立节点、学习记录和变量5；效果由爱丽丝实现section接入。
  ALICE_NODES = {
    1 => ["少女文乐",278,325,[],["最大体力上升12%。"]],
    2 => ["未来文乐",278,241,[1],["法兰西、荷兰人偶的减伤由12%提高至24%。","这两项技能无需咏唱。"]],
    3 => ["歌利亚人偶",200,241,[1],["双防增加16%。","有10%的概率格挡90%的伤害。"]],
    4 => ["圆桌人偶",110,241,[1],["西藏人偶的基础恢复威力提升至-50。","同时附加净化与自愈状态。"]],
    5 => ["提泰妮娅级",241,160,[2,3],["上海人偶作用于我方全体。","为目标增加20点AT。"]],
    6 => ["玩偶十字军",153,160,[3,4],["露西亚人偶取消灵巧惩罚。","技能改为作用于我方一名角色。"]],
    7 => ["回归虚无",200,87,[5,6],["习得「回归虚无」。"]],
    8 => ["狡猾的献祭",360,325,[],["最大MP下降12%。","速度、灵巧和力量上升6%。"]],
    9 => ["小小军势",360,241,[8],["战操类技能伤害增加15%。","命中率直接增加5%。"]],
    10 => ["萌大千枪",440,241,[8],["有效暴击后获得千枪，持续5次正常行动。","层数从1增长至5；每层暴击率增加1个百分点。","每层暴击倍率增加0.1，追击不推进层数。"]],
    11 => ["陷阱网",515,241,[8],["半自主人偶增加5%的吸血效果。","追击无法回避，并且必定暴击。"]],
    12 => ["自杀协议",402,160,[9,10],["体力低于30%时，力量、速度、灵巧增加20%。","回血越过30%后，按状态配置保留强化。","每场首次死亡时，强化存活队友的双防。"]],
    13 => ["人偶鲸鱼座",482,160,[10,11],["击杀敌方单位后恢复50点AT，并获得速度上升。","每次完整行动至多一次，AT不超过100。"]],
    14 => ["猎奇马戏团",443,87,[12,13],["习得1032号「猎奇剧场」。"]]
  }

  def self.nodes(actor_id=1)
    return actor_id == 2 ? ALICE_NODES : NODES
  end

  def self.enabled?
    return $game_switches && $game_switches[SWITCH_ID]
  end

  def self.points(actor_id)
    # 这里只读取点数用于显示，不修改变量。
    return $game_variables[POINT_VARIABLES[actor_id]].to_i
  end

  # Own drawing primitives; do not replace Bitmap or the project's draw_line.
  # 以下绘图函数仅供天赋界面使用，不覆盖工程现有的Bitmap或draw_line方法。
  def self.line(bitmap,x1,y1,x2,y2,color,width=1)
    steps = [(x2-x1).abs,(y2-y1).abs,1].max.to_i
    for i in 0..steps
      x = (x1+(x2-x1)*i.to_f/steps).round
      y = (y1+(y2-y1)*i.to_f/steps).round
      bitmap.fill_rect(x-width/2,y-width/2,width,width,color)
    end
  end

  def self.text(bitmap,x,y,w,h,value,size=16,color=Color.new(245,231,203),align=0)
    bitmap.font.size = size
    bitmap.font.color = Color.new(0,0,0,210)
    bitmap.draw_text(x+1,y+1,w,h,value,align)
    bitmap.font.color = color
    bitmap.draw_text(x,y,w,h,value,align)
  end

  def self.box(bitmap,x,y,w,h,color=Color.new(230,192,112,200))
    bitmap.fill_rect(x,y,w,1,color)
    bitmap.fill_rect(x,y+h-1,w,1,color)
    bitmap.fill_rect(x,y,1,h,color)
    bitmap.fill_rect(x+w-1,y,1,h,color)
  end

  # All pictures used here belong to this scene, not to RPG::Cache.
  # 独立读取Graphics/Talent中的图片，由本场景负责释放，避免误释放共享缓存。
  def self.picture(name)
    return Bitmap.new("Graphics/Talent/"+name+".png")
  end
end

#==============================================================================
# ■ 天赋场景：选人、展开动画、节点浏览、说明与资源释放
#==============================================================================
class Scene_Talent
  attr_reader :selected_id, :opening_tick

  def initialize(actor_id=nil)
    # 不传角色ID时先选人；支持传入角色ID1或2直接进入对应天赋树。
    @actor_id = actor_id
    @selected_id = 1
  end

  def main
    # 即使通过事件脚本直接调用，也必须通过开关8检查。
    return_to_menu unless TouhouTalentUI.enabled?
    return if $scene != self
    begin
      create_display
      # 选人页首次进入的过渡由后续「天赋立绘选人」section统一处理。
      play_entry_transition
      loop do
        Graphics.update
        Input.update
        update
        break if $scene != self
      end
      Graphics.freeze
    ensure
      dispose_display
    end
  end

  def add_sprite(bitmap,z,x=0,y=0)
    # 统一登记本场景的精灵和位图，退出时集中释放；重复使用的位图只登记一次。
    sprite = Sprite.new(@viewport)
    sprite.bitmap = bitmap
    sprite.x,sprite.y,sprite.z = x,y,z
    @sprites << sprite
    @bitmaps << bitmap unless @bitmaps.include?(bitmap)
    return sprite
  end

  def talent_nodes
    return TouhouTalentUI.nodes(@tree_actor_id || 1)
  end

  def switch_talent_actor(actor_id)
    return if @tree_actor_id == actor_id
    # 两人的卡片数量不同，切换时释放旧卡片；扇子动画、连线和弹窗继续复用。
    @cards.each do |sprite|
      bitmap = sprite.bitmap
      @sprites.delete(sprite)
      sprite.dispose
      @bitmaps.delete(bitmap)
      bitmap.dispose unless bitmap.disposed?
    end
    @cards = []
    @tree_actor_id = actor_id
    @selected_id = 1
    talent_nodes.keys.sort.each do |id|
      node = talent_nodes[id]
      card = add_sprite(TouhouTalentUI.picture(node[0]),3,node[1]-20,node[2]-32)
      card.tone = Tone.new(0,0,0,255)
      card.visible = false
      @cards << card
    end
    set_tree_visible(false)
  end

  def create_display
    # 界面放在独立视口内，整体高于地图事件图片；内部按z值分层。
    @sprites,@bitmaps = [],[]
    # 重建当前地图的显示对象，作为选人、扇子展开及天赋浏览的共同背景。
    # 与现有环形菜单一致，只显示进入时的地图，不持续更新地图事件、弹幕或玩家移动。
    @map_spriteset = Spriteset_Map.new
    @viewport = Viewport.new(0,0,640,480)
    @viewport.z = 1100
    # 不再绘制整屏深色底板，扇子图片的透明区域直接透出地图。
    @fan = add_sprite(TouhouTalentUI.picture("fan_bg"),1)
    @fan.visible = false
    @links = add_sprite(Bitmap.new(640,390),2)
    @cards = []
    @tree_actor_id = 1
    for id in talent_nodes.keys.sort
      node = talent_nodes[id]
      card = add_sprite(TouhouTalentUI.picture(node[0]),3,node[1]-20,node[2]-32)
      # 未点亮图标完全去色，保留原图亮度与透明度；不修改原始素材。
      # 学习界面会依据当前角色的记录恢复已点亮图标颜色。
      card.tone = Tone.new(0,0,0,255)
      @cards << card
    end
    @marks = add_sprite(Bitmap.new(640,390),4)
    # 可学习边框与选中光标独立于图标灰度，保留贴图本色；光标位于边框上层。
    @talent_accord_bitmap = TouhouTalentUI.picture("talent_accord")
    # 三种节点边框互斥：不可加点normal、可加点accord、已点亮over。
    @talent_frame_bitmaps = {
      :normal => TouhouTalentUI.picture("talent_normal"),
      :accord => @talent_accord_bitmap,
      :over => TouhouTalentUI.picture("talent_over")}
    @talent_frame_bitmaps.each {|state,bitmap| @bitmaps << bitmap}
    @talent_cursor = add_sprite(TouhouTalentUI.picture("talent_cursor"),5)
    @talent_cursor.visible = false
    @header = add_sprite(Bitmap.new(141,141),6,0,339)
    @chooser = add_sprite(Bitmap.new(640,480),8)
    @details = add_sprite(Bitmap.new(640,480),9)
    @details.visible = false
    @detail_open = false
    @phase = :choose
    # 只显示当前队伍中的魔理沙和爱丽丝，不把其他角色列入天赋选人界面。
    @actor_ids = $game_party.actors.collect {|actor| actor.id}.select {|id| [1,2].include?(id)}
    @actor_index = @actor_ids.index(@actor_id) || 0
    set_tree_visible(false)
    if @actor_id && @actor_ids.include?(@actor_id)
      begin_actor
    else
      refresh_chooser
    end
  end

  def set_tree_visible(value)
    # 图标与连线同步显示或隐藏；底部不再创建常驻介绍框。
    [@links,@marks].each {|sprite| sprite.visible = value}
    @header.visible = value if @header
    @talent_cursor.visible = value if @talent_cursor
    @cards.each {|sprite| sprite.visible = value}
  end

  def refresh_chooser
    # 重绘选人面板：魔理沙显示点数，爱丽丝暂时显示尚未开放。
    b = @chooser.bitmap
    b.clear
    # 只保留选人框的半透明底色，框外不铺遮罩，地图保持可见。
    b.fill_rect(115,122,410,228,Color.new(29,19,30,190))
    TouhouTalentUI.box(b,115,122,410,228)
    TouhouTalentUI.text(b,140,138,360,32,"天赋 · 选择角色",24,Color.new(249,216,151),1)
    if @actor_ids.empty?
      TouhouTalentUI.text(b,140,214,360,30,"当前队伍中没有拥有天赋的角色",18,nil_color,1)
    else
      @actor_ids.each_with_index do |id,i|
        y = 191+i*53
        selected = i == @actor_index
        b.fill_rect(139,y,362,43,Color.new(116,69,52,160)) if selected
        TouhouTalentUI.box(b,139,y,362,43,Color.new(217,174,98,200)) if selected
        name = $game_actors[id].name
        note = id == 1 ? "天赋点 "+TouhouTalentUI.points(id).to_s : "尚未开放"
        TouhouTalentUI.text(b,155,y+5,220,32,(selected ? "〉" : "  ")+name,20)
        TouhouTalentUI.text(b,362,y+7,120,28,note,16,Color.new(204,185,154),2)
      end
    end
    TouhouTalentUI.text(b,134,307,372,28,"↑↓ 选择    确定 进入    取消 返回",16,Color.new(204,185,154),1)
    @header.bitmap.clear
  end

  def nil_color
    return Color.new(245,231,203)
  end

  def begin_actor
    # 两名角色共用12帧扇子展开，节点与学习记录由当前角色决定。
    @actor_id = @actor_ids[@actor_index]
    @chooser.visible = false
    @frames ||= (1..12).collect do |i|
      bitmap = TouhouTalentUI.picture(sprintf("fan_open_%02d",i))
      @bitmaps << bitmap
      bitmap
    end
    @opening ||= add_sprite(@frames[0],5)
    @opening.visible = true
    @opening.bitmap = @frames[0]
    @opening_tick = 0
    @phase = :opening
    refresh_header
  end

  def refresh_header
    # 沿用原信息刷新入口；顶部不再绘制横条、姓名或操作提示。
    actor = $game_actors[@tree_actor_id || 1]
    @talent_status_artworks ||= {}
    unless @talent_status_artworks[actor.id]
      art = TouhouTalentUI.picture(TouhouTalentUI::STATUS_IMAGES[actor.id])
      @talent_status_artworks[actor.id] = art
      @bitmaps << art
    end
    b = @header.bitmap
    b.clear
    art = @talent_status_artworks[actor.id]
    b.blt(0,0,art,art.rect)
    @header.x,@header.y = 0,480-b.height
    # used_tp已包含本次待确认记录；学习、撤销均由refresh_tree同步刷新。
    @talent_status_values = [actor.level,actor.used_tp,actor.tp]
    @talent_status_values.each_with_index do |value,index|
      x,y,w,h = TouhouTalentUI::STATUS_CIRCLES[index]
      text = index==0 ? "Lv."+value.to_s : value.to_s
      b.font.size = 24
      b.font.bold = true
      b.font.size -= 2 while b.text_size(text).width>w-4 && b.font.size>12
      # RGSS1无字体描边接口，用八方向一像素黑边保证地图上数字清晰。
      b.font.color = Color.new(0,0,0,255)
      [-1,0,1].each do |dx|
        [-1,0,1].each do |dy|
          next if dx==0 && dy==0
          b.draw_text(x+dx,y+dy,w,h,text,1)
        end
      end
      b.font.color = Color.new(255,255,255,255)
      b.draw_text(x,y,w,h,text,1)
    end
    # 仅扇面完成展开后显示，选人页与展开动画中隐藏。
    @header.visible = @phase==:tree
  end

  def update
    # 阶段依次为：:choose选人、:opening展开、:tree浏览。
    # 详情弹层使用@detail_open单独控制，打开时暂停节点导航。
    unless TouhouTalentUI.enabled?
      return_to_menu
      return
    end
    if @phase == :opening
      # The current bitmap has just been presented by Graphics.update.
      # 01..11: one update each; 12: eight updates; then fan_bg + icons.
      # 01～11各显示1帧，第12张显示8帧；累计19帧后切换fan_bg并显示天赋图标。
      @opening_tick += 1
      if @opening_tick >= 19
        @opening.visible = false
        @fan.visible = true
        set_tree_visible(true)
        @phase = :tree
        refresh_tree
      else
        @opening.bitmap = @frames[[@opening_tick,11].min]
      end
      return
    end
    if @phase == :choose
      if Input.trigger?(Input::B)
        sound(:cancel)
        return_to_menu
      elsif !@actor_ids.empty?
        if Input.repeat?(Input::UP) || Input.repeat?(Input::DOWN)
          @actor_index = (@actor_index+1)%@actor_ids.size
          sound(:cursor)
          refresh_chooser
        elsif Input.trigger?(Input::C)
          sound(:decision)
          begin_actor
        end
      end
      return
    end
    if @detail_open
      if Input.trigger?(Input::B) || Input.trigger?(Input::C)
        @detail_open = false
        @details.visible = false
        sound(:cancel)
      end
      return
    end
    if Input.trigger?(Input::B)
      show_chooser
      return
    end
    for key,dx,dy in [[Input::LEFT,-1,0],[Input::RIGHT,1,0],[Input::UP,0,-1],[Input::DOWN,0,1]]
      if Input.repeat?(key)
        move_selection(dx,dy)
        return
      end
    end
    if Input.trigger?(Input::C)
      sound(:decision)
      refresh_details
      @detail_open = true
      @details.visible = true
    end
  end

  def move_selection(dx,dy)
    # 只在按键指向的一侧寻找节点，优先选择与移动方向对齐且距离较近的节点。
    # 两棵树的排数和节点数量不同，统一按方向和距离导航。
    here = talent_nodes[@selected_id]
    best,score = nil,nil
    for id in talent_nodes.keys.sort
      next if id == @selected_id
      node = talent_nodes[id]
      vx,vy = node[1]-here[1],node[2]-here[2]
      forward = vx*dx+vy*dy
      next if forward <= 0
      side = (vx*dy-vy*dx).abs
      distance = forward+side*3
      if score.nil? || distance < score
        best,score = id,distance
      end
    end
    if best
      @selected_id = best
      sound(:cursor)
      refresh_tree
    end
  end

  def refresh_tree
    # 重绘连线、三种节点状态边框和选中光标；不再绘制原金色双层框或角标。
    @links.bitmap.clear
    @marks.bitmap.clear
    for id in talent_nodes.keys.sort
      node = talent_nodes[id]
      node[3].each {|parent| draw_connection(parent,id)}
      card = @cards[id-1]
      card.opacity = 255
    end
    # 每个节点始终有一种状态边框；已点亮优先，不因剩余点数变化而退回normal。
    actor = $game_actors[@tree_actor_id || 1]
    @learnable_talent_ids = []
    @talent_frame_states = {}
    talent_nodes.keys.sort.each do |id|
      state = if actor.talent_lv(id)>0
        :over
      elsif actor.can_learn_talent?(id)
        @learnable_talent_ids << id
        :accord
      else
        :normal
      end
      @talent_frame_states[id] = state
      frame = @talent_frame_bitmaps[state]
      card = @cards[id-1]
      x = card.x+(card.bitmap.width-frame.width)/2
      y = card.y+(card.bitmap.height-frame.height)/2
      @marks.bitmap.blt(x,y,frame,frame.rect)
    end
    # 任意状态的当前节点都显示静态光标，说明／询问弹窗打开时也保留。
    card = @cards[@selected_id-1]
    @talent_cursor.x = card.x+(card.bitmap.width-@talent_cursor.bitmap.width)/2
    @talent_cursor.y = card.y+(card.bitmap.height-@talent_cursor.bitmap.height)/2
    @talent_cursor.visible = @phase==:tree
    refresh_info
    refresh_header
  end

  def draw_connection(parent,child)
    # 从前置卡片边缘连到后续卡片边缘，箭头表示解锁方向。
    # 与当前选中节点相关的连线高亮；先完成阴影，再画金色线条，避免出现断点。
    a,b = talent_nodes[parent],talent_nodes[child]
    # Join card edges with gently curved paths; cards cover any crossings.
    dx,dy = b[1]-a[1],b[2]-a[2]
    scale = [dx.abs/24.0,dy.abs/37.0,1].max
    sx,sy = a[1]+dx/scale,a[2]+dy/scale
    ex,ey = b[1]-dx/scale,b[2]-dy/scale
    selected = parent == @selected_id || child == @selected_id
    color = selected ? Color.new(255,223,151,245) : Color.new(197,158,102,175)
    path = [[sx,sy]]
    for i in 1..32
      t = i/32.0
      x = sx+(ex-sx)*t
      y = sy+(ey-sy)*(t*t*(3-2*t))
      path << [x,y]
    end
    # Finish the shadow before drawing the gold stroke, so adjacent segments
    # do not erase one another and leave a dotted outline.
    [[Color.new(19,10,17,180),4],[color,selected ? 2 : 1]].each do |ink,width|
      for i in 1...path.size
        p,q = path[i-1],path[i]
        TouhouTalentUI.line(@links.bitmap,p[0],p[1],q[0],q[1],ink,width)
      end
    end
    # A small arrow shows prerequisite -> dependent direction.
    px = sx+(ex-sx)*0.94
    py = sy+(ey-sy)*(0.94*0.94*(3-2*0.94))
    angle = Math.atan2(ey-py,ex-px)
    [-0.48,0.48].each do |delta|
      TouhouTalentUI.line(@links.bitmap,ex,ey,ex-7*Math.cos(angle+delta),ey-7*Math.sin(angle+delta),color,2)
    end
  end

  def prerequisite_text(id)
    # 前置编号转换成名称，明确标注为“全部满足”；空列表表示起始天赋。
    parents = talent_nodes[id][3]
    return "起始天赋 · 无前置要求" if parents.empty?
    return "前置（全部满足）："+parents.collect {|i| sprintf("%02d",i)+" "+talent_nodes[i][0]}.join(" / ")
  end

  def refresh_info
    # 说明改为空格选中后弹出，由后续学习界面section负责绘制。
  end

  def refresh_details
    # 确定键只打开详情弹层，不执行学习、扣点或技能习得。
    b = @details.bitmap
    b.clear
    b.fill_rect(0,0,640,480,Color.new(6,5,12,180))
    b.fill_rect(48,139,544,208,Color.new(31,21,31,250))
    TouhouTalentUI.box(b,48,139,544,208)
    node = talent_nodes[@selected_id]
    TouhouTalentUI.text(b,68,151,504,32,sprintf("%02d  ",@selected_id)+node[0],23,Color.new(249,216,151))
    node[4].each_with_index {|line,i| TouhouTalentUI.text(b,68,197+i*24,504,24,line,15)}
    TouhouTalentUI.text(b,68,261,504,24,prerequisite_text(@selected_id),13,Color.new(217,189,139))
    TouhouTalentUI.text(b,68,308,504,22,"确定 / 取消  关闭详情",15,Color.new(201,179,145),1)
  end

  def show_chooser
    # 返回选人时隐藏扇子及节点；再次进入魔理沙会重新播放展开动画。
    sound(:cancel)
    @phase = :choose
    @fan.visible = false
    @opening.visible = false if @opening
    @details.visible = false
    set_tree_visible(false)
    @chooser.visible = true
    refresh_chooser
  end

  def sound(kind)
    file = case kind
      when :cursor; $data_system.cursor_se
      when :decision; $data_system.decision_se
      when :cancel; $data_system.cancel_se
      else; $data_system.buzzer_se
    end
    $game_system.se_play(file)
  end

  def return_to_menu
    # 返回系统子菜单，并在下一次菜单更新时恢复到“天赋”选项。
    $scene = Scene_Menu.new(1)
    $scene.talent_return = true
  end

  def dispose_display
    # 确保正常返回或初始化异常时，已创建的精灵、独立位图及视口都得到释放。
    (@sprites || []).reverse_each {|s| s.dispose unless s.disposed?}
    (@bitmaps || []).each {|b| b.dispose unless b.disposed?}
    # RGSS1 Viewport has dispose but no disposed? query.
    # RGSS1的Viewport没有disposed?方法，释放后置nil，避免重复释放。
    @viewport.dispose if @viewport
    @viewport = nil
    # 退出时同步释放地图显示对象，返回菜单后由菜单自行重建地图画面。
    @map_spriteset.dispose if @map_spriteset
    @map_spriteset = nil
  end
end

#==============================================================================
# ■ 环形菜单接入：系统组新增天赋、五角星排列、未开启状态提示
#==============================================================================
class Window_RingMenu
  # 保留原菜单数据，在系统组末尾追加天赋，不改变其他分组的配置。
  alias talent_ui_setup_menu_data setup_menu_data
  def setup_menu_data
    talent_ui_setup_menu_data
    @main_data[1][:items] << {:name => "天赋", :icon => RPG::Cache.icon("天赋-扇子"),
      :scene => Scene_Talent, :need_actor => false}
  end

  # The system group is a five-point layout. Other groups retain their drawing.
  # 仅重画系统组：五个选项分布于五个顶点，其余组继续使用原来的绘制方法。
  alias talent_ui_refresh_sub refresh_sub
  def refresh_sub
    return talent_ui_refresh_sub unless @main_index == 1
    count = @main_data[1][:items].size
    progress = @mode == MODE_START ? [[1.0-@steps.to_f/MOVING_FRAMES,0].max,1].min : 1.0
    offset = 0.0
    if @mode == MODE_SUB_MOVER || @mode == MODE_SUB_MOVEL
      offset = 2*Math::PI/count/MOVING_FRAMES*@steps
      offset *= -1 if @mode == MODE_SUB_MOVER
    end
    radius = MAIN_RING_R+(SUB_RING_R-MAIN_RING_R)*progress
    # Keep the whole pentagon inside the window, even near map edges.
    # 地图主角靠近屏幕边缘时，限制菜单中心位置，避免五角星和名称超出画面。
    cx = [[@cx,radius+20].max,self.contents.width-radius-20].min
    cy = [[@cy,radius+20].max,self.contents.height-radius-48].min
    points = []
    for i in 0...count
      angle = (i-@sub_index)*2*Math::PI/count+offset
      points << [cx+radius*Math.sin(angle),cy-radius*Math.cos(angle)]
    end
    for i in 0...count
      a,b = points[i],points[(i+2)%count]
      TouhouTalentUI.line(self.contents,a[0],a[1],b[0],b[1],Color.new(219,187,126,90))
    end
    draw_icon(cx,cy,ICON_SYSTEM,100)
    @main_data[1][:items].each_with_index do |item,i|
      opacity = i == @sub_index ? 255 : 160
      opacity = 65 if item[:scene] == Scene_Talent && !TouhouTalentUI.enabled?
      draw_icon(points[i][0].round,points[i][1].round,item[:icon],opacity)
    end
    @talent_label_center = [cx,cy+radius+12]
  end

  alias talent_ui_draw_selected_name draw_selected_name
  def draw_selected_name
    return talent_ui_draw_selected_name unless @layer == :sub && @main_index == 1
    item = get_selected_item
    name = item[:name]
    name += "（尚未开启）" if item[:scene] == Scene_Talent && !TouhouTalentUI.enabled?
    cx,cy = @talent_label_center
    TouhouTalentUI.text(self.contents,cx-112,cy,224,28,name,19,Color.new(248,221,166),1)
  end

  def restore_talent_group
    # main_index=1为系统组，sub_index=4为追加的第5项天赋。
    @main_index,@sub_index,@layer,@mode,@steps = 1,4,:sub,MODE_WAIT,0
    refresh
  end
end

#==============================================================================
# ■ 菜单确认处理：恢复光标位置、检查天赋系统开关
#==============================================================================
class Scene_Menu
  attr_accessor :talent_return
  alias talent_ui_update_command update_command
  def update_command
    # 先恢复返回位置；天赋入口关闭时播放无效音并停止，其他命令沿用原处理。
    if @talent_return
      @command_window.restore_talent_group
      @talent_return = false
    end
    if @command_window.layer == :sub && Input.trigger?(Input::C)
      item = @command_window.get_selected_item
      if item[:scene] == Scene_Talent
        return if @command_window.animation?
        unless TouhouTalentUI.enabled?
          $game_system.se_play($data_system.buzzer_se)
          return
        end
      end
    end
    talent_ui_update_command
  end
end
