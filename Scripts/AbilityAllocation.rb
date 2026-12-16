# Uses the project's default Bitmap font and the existing level-up point variable.
class Scene_Lvup
  # Columns: maximum HP, maximum SP, strength, dexterity, agility, intellect.
  GAINS = [[10,5,0,0,0,0], [5,-2,3,0,0,0], [1,1,0,3,0,0],
           [-2,-1,0,0,2,0], [-1,2,0,0,0,3]]
  STATS = [:maxhp,:maxsp,:str,:dex,:agi,:int]
  AXES = [2,5,4,3]
  COMMANDS = ["体质","力量","灵巧","速度","魔力","确认加点","点数重置"]
  AXIS_NAMES = ["力量","魔力","速度","灵巧"]
  INK = Color.new(237,236,228)
  MUTED = Color.new(185,196,198)
  JADE = Color.new(145,234,201)
  ROSE = Color.new(241,169,160)
  CX, CY, RADIUS = 417,306,84

  def initialize(actor_index=0, menu_index=0)
    @actor_index, @index = actor_index, menu_index
  end

  def main
    @actor = $game_party.actors[@actor_index]
    reset_preview
    @shown = axis_values
    @background = Sprite.new
    @background.z = TouhouMenuLayers::BACKGROUND
    @background.bitmap = RPG::Cache.windowskin("abilityAllocationBackground")
    @layer = Sprite.new
    @layer.z = TouhouMenuLayers::CONTENT
    @canvas = @layer.bitmap = Bitmap.new(640,480)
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

  def reset_preview
    @delta = Array.new(6,0)
    @points = $game_variables[@actor.id + LEVEL_UP_VARIABLE]
  end

  def base_values
    STATS.collect {|stat| @actor.send(stat)}
  end

  def axis_values
    base = base_values
    AXES.collect {|i| base[i]+@delta[i]}
  end

  def update
    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      $scene = Scene_Menu.new
      return
    elsif Input.trigger?(Input::C)
      choose
    elsif Input.trigger?(Input::R) || Input.trigger?(Input::L)
      step = Input.trigger?(Input::R) ? 1 : -1
      $game_system.se_play($data_system.cursor_se)
      $scene = Scene_Lvup.new((@actor_index+step) % $game_party.actors.size,@index)
      return
    elsif Input.repeat?(Input::UP) || Input.repeat?(Input::DOWN)
      step = Input.repeat?(Input::UP) ? -1 : 1
      @index = (@index+step) % COMMANDS.size
      $game_system.se_play($data_system.cursor_se)
      draw
    end
    if @frames && @frames > 0
      target = axis_values
      4.times {|i| @shown[i] += (target[i]-@shown[i]).to_f/@frames}
      @frames -= 1
      draw
    end
  end

  def choose
    if @index < 5 && @points <= 0
      $game_system.se_play($data_system.buzzer_se)
      return
    end
    if @index == 5
      $game_variables[@actor.id + LEVEL_UP_VARIABLE] = @points
      # Same setters and order as the original confirmation.
      [2,3,4,5,0,1].each do |i|
        stat = STATS[i]
        @actor.send(stat.to_s+"=", @actor.send(stat)+@delta[i])
      end
      reset_preview
    elsif @index == 6
      reset_preview
    else
      GAINS[@index].each_with_index {|gain,i| @delta[i] += gain}
      @points -= 1
    end
    $game_system.se_play(@index == 6 ? $data_system.cancel_se : $data_system.decision_se)
    @frames = 5
    draw
  end

  def text(x,y,w,h,str,size=18,color=INK,align=0)
    @canvas.font.size = size
    @canvas.font.color = color
    @canvas.draw_text(x,y,w,h,str.to_s,align)
  end

  def image(name,x,y)
    bitmap = RPG::Cache.windowskin(name)
    @canvas.blt(x,y,bitmap,bitmap.rect)
  end

  def draw
    @canvas.clear
    large_face = draw_actor
    image("abilityAllocationTitle",33,large_face ? 8 : 34)
    COMMANDS.each_with_index do |name,i|
      y = i < 5 ? (large_face ? 230+i*28 : 192+i*36) : 384+(i-5)*29
      if i == @index
        sel = RPG::Cache.windowskin("formationSelection")
        @canvas.stretch_blt(Rect.new(29,y,155,26),sel,sel.rect)
      end
      text(44,y,132,26,name,19,i<5 && @points==0 ? MUTED : INK)
    end
    draw_meter(100,"HP","hp",@actor.hp,@actor.maxhp,@delta[0])
    draw_meter(142,"SP","sp",@actor.sp,@actor.maxsp,@delta[1])
    draw_hint
    draw_radar
  end

  def draw_actor
    large = false
    name = @actor.id.to_s+"_Q"
    if FileTest.exist?("Graphics/Faces/"+name+".png")
      bmp = RPG::Cache.load_bitmap("Graphics/Faces/",name)
      large = bmp.height > 102
      center_y = large ? 138 : 135
      @canvas.blt(106-bmp.width/2,center_y-bmp.height/2,bmp,bmp.rect)
    else
      bmp = RPG::Cache.character(@actor.character_name,@actor.character_hue)
      w,h = bmp.width/4,bmp.height/4
      @canvas.blt(106-w/2,135-h/2,bmp,Rect.new(0,0,w,h))
    end
    text(425,96,181,32,@actor.name,21)
    text(425,140,91,29,"剩余点数",18,MUTED)
    text(520,140,83,29,@points,22,JADE)
    large
  end

  def draw_meter(y,label,key,current,maximum,delta)
    text(219,y,40,28,label,20)
    x = 258
    width = 139
    bar = key+"_bar"
    bar = "sp_bar_yumemi" if key=="sp" && @actor.id==11
    bmp = RPG::Cache.windowskin(bar)
    blank = RPG::Cache.windowskin("bar_blank")
    @canvas.stretch_blt(Rect.new(x+4,y+6,width,blank.height),blank,blank.rect)
    ratio = [[current.to_f/[maximum+delta,1].max,0].max,1].min
    pixels = (bmp.width*ratio).round
    if pixels > 0
      @canvas.stretch_blt(Rect.new(x+4,y+6,(width*ratio).round,bmp.height),
        bmp,Rect.new(0,0,pixels,bmp.height))
    end
    image(key+"_border",x,y)
    number = delta==0 ? maximum.to_s : "%d → %d" % [maximum,maximum+delta]
    text(x+30,y+3,width-28,24,number,18,INK,1)
  end

  def draw_hint
    x = 221
    text(x,350,135,24,"说明",17,MUTED)
    if @index < 5
      names = ["HP","SP","力量","灵巧","速度","魔力"]
      changes = []
      GAINS[@index].each_with_index {|v,i| changes << "%s%+d" % [names[i],v] if v!=0}
      text(x,377,142,22,changes[0,2].join("  "),16)
      text(x,399,142,22,changes[2].to_s,16)
    else
      hint = @index==5 ? "保存本次分配" : "撤回未确认的加点"
      text(x,377,142,25,hint,16)
    end
  end

  def points_for(values)
    dirs = [[0,-1],[1,0],[0,1],[-1,0]]
    (0...values.size).collect do |i|
      v = values[i]
      r = [[v,0].max,999].min*RADIUS/999.0
      [(CX+dirs[i][0]*r).round,(CY+dirs[i][1]*r).round]
    end
  end

  def outline(points,color,dashed)
    4.times do |i|
      x,y = points[i]
      u,v = points[(i+1)%4]
      steps = [(x-u).abs,(y-v).abs,1].max
      (0..steps).each do |j|
        next if dashed && j%5 >= 2
        @canvas.set_pixel(x+((u-x)*j.to_f/steps).round,y+((v-y)*j.to_f/steps).round,color)
      end
    end
  end

  def draw_radar
    base = base_values
    original = AXES.collect {|i| base[i]}
    points = points_for(@shown)
    # Each half is bounded by two straight edges meeting the vertical axis.
    top,right,bottom,left = points
    fill = Color.new(75,189,159,110)
    (top[1]..bottom[1]).each do |y|
      tip = y<CY ? top : bottom
      t = y==CY ? 1.0 : (y-tip[1]).to_f/(CY-tip[1])
      x = (CX+(left[0]-CX)*t).round
      u = (CX+(right[0]-CX)*t).round
      @canvas.fill_rect(x,y,u-x+1,1,fill)
    end
    outline(points,JADE,false)
    outline(points_for(original),Color.new(212,221,226),true) if original!=axis_values
    points.each {|x,y| @canvas.fill_rect(x-1,y,3,1,JADE); @canvas.fill_rect(x,y-1,1,3,JADE)}
    positions = [[367,185],[510,281],[367,391],[222,281]]
    AXES.each_with_index do |stat,i|
      x,y = positions[i]
      text(x,y,100,20,AXIS_NAMES[i],16,MUTED,1)
      delta = @delta[stat]
      value = delta==0 ? base[stat].to_s : "%d → %d" % [base[stat],base[stat]+delta]
      text(x,y+19,100,22,value,18,delta==0 ? INK : (delta>0 ? JADE : ROSE),1)
    end
  end
end

