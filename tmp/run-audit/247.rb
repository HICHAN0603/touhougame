# encoding: UTF-8
#==============================================================================
# ■ 天赋弹窗：使用Graphics/Windowskins/皮肤.png，不影响其他菜单的窗口皮肤
#==============================================================================
class Window_TalentSkin < Window_Base
  def initialize
    super(0,0,320,96)
    self.z = 1600
    self.opacity = 255
    self.back_opacity = 210
    self.windowskin = RPG::Cache.windowskin("皮肤")
    self.visible = false
    self.active = false
  end

  def prepare(x,y,width,height)
    self.x,self.y,self.width,self.height = x,y,width,height
    self.contents.dispose if self.contents && !self.contents.disposed?
    self.contents = Bitmap.new(width-32,height-32)
    self.cursor_rect.empty
    self.active = false
    self.visible = true
    self.windowskin = RPG::Cache.windowskin("皮肤")
  end

  def write(x,y,width,height,value,size=16,color=Color.new(245,245,245),align=0)
    TouhouTalentUI.text(self.contents,x,y,width,height,value,size,color,align)
  end

  def update
    super
    self.windowskin = RPG::Cache.windowskin("皮肤")
  end
end

#==============================================================================
# ■ 天赋学习交互
# 空格查看说明 → 再空格询问是否加点 → 选择是后学习。
# 说明中锁定当前天赋；X或任意方向键只关闭说明，本次按键不移动光标。
#==============================================================================
class Scene_Talent
  alias talent_learning_initialize initialize
  def initialize(actor_id=nil)
    talent_learning_initialize(actor_id)
    @talent_scheme = []
    @talent_confirm = false
    @talent_confirm_index = 0
    @point_confirm = false
    @point_confirm_index = 0
  end

  alias talent_popup_create_display create_display
  def create_display
    talent_popup_create_display
    @talent_popup = Window_TalentSkin.new
  end

  def talent_actor
    return $game_actors[@tree_actor_id || 1]
  end

  alias talent_learning_refresh_tree refresh_tree
  def refresh_tree
    talent_learning_refresh_tree
    @cards.each_with_index do |card,i|
      card.tone = Tone.new(0,0,0,talent_actor.talent_lv(i+1)>0 ? 0 : 255)
    end
  end

  # 人物信息改由Scene_Talent的左下角贴图统一绘制，避免覆盖状态刷新。

  # 说明框不遮暗整屏，扇子与地图继续可见。
  def refresh_details
    node = talent_nodes[@selected_id]
    learned = talent_actor.talent_lv(@selected_id)>0
    available = talent_actor.can_learn_talent?(@selected_id)
    show_prerequisite = !learned && !node[3].empty?
    height = 32+28+node[4].size*23+18+(show_prerequisite ? 18 : 0)
    @talent_popup.prepare(48,177,544,height)
    w = @talent_popup.contents.width
    @talent_popup.write(0,0,w-120,26,node[0],20,Color.new(220,85,0,255))
    state = learned ? "已点亮" : (available ? "可学习 · 1点" : "未解锁")
    @talent_popup.write(w-120,0,120,26,state,13,Color.new(232,211,167),2)
    y = 28
    node[4].each do |line|
      @talent_popup.write(0,y,w,23,line,16)
      y += 23
    end
    if show_prerequisite
      @talent_popup.write(0,y,w,18,prerequisite_text(@selected_id),12,Color.new(211,194,158))
      y += 18
    end
    hint = learned ? "已点亮    空格 / X / 方向键 关闭" : "空格 加点确认    X / 方向键 关闭"
    @talent_popup.write(0,y,w,18,hint,12,Color.new(201,190,171),1)
    @detail_open = true
  end

  def hide_talent_popup
    if @talent_popup
      @talent_popup.visible = false
      @talent_popup.active = false
      @talent_popup.cursor_rect.empty
    end
  end

  def close_talent_details
    @detail_open = false
    hide_talent_popup
    sound(:cancel)
  end

  # 独立的单项加点确认框。打开时不学习、不扣点。
  def refresh_point_confirm
    node = talent_nodes[@selected_id]
    @talent_popup.prepare(100,168,440,184)
    w = @talent_popup.contents.width
    @talent_popup.write(0,0,w,30,"是否为「"+node[0]+"」加点？",19,Color.new(245,234,208),1)
    @talent_popup.write(0,34,w,24,"消耗1点天赋，当前剩余 "+talent_actor.tp.to_s+" 点。",16,Color.new(245,245,245),1)
    reason = if talent_actor.talent_lv(@selected_id)>0
      "该天赋已经点亮。"
    elsif talent_actor.tp<=0
      "天赋点不足。"
    elsif !talent_actor.can_learn_talent?(@selected_id)
      "尚未满足全部前置天赋。"
    else
      ""
    end
    @talent_popup.write(0,60,w,19,reason,13,Color.new(245,178,139),1)
    width = w/2
    yes_color = talent_actor.can_learn_talent?(@selected_id) ? Color.new(245,245,245) : Color.new(128,128,128)
    @talent_popup.write(0,86,width,30,"是",19,yes_color,1)
    @talent_popup.write(width,86,width,30,"否",19,Color.new(245,245,245),1)
    @talent_popup.write(0,124,w,18,"方向键 选择    空格 确定    X 返回说明",12,Color.new(201,190,171),1)
    @talent_popup.cursor_rect.set(@point_confirm_index*width+8,86,width-16,30)
    @talent_popup.active = true
  end

  def cancel_point_confirm
    @point_confirm = false
    refresh_details
    sound(:cancel)
  end

  def update_point_confirm
    if Input.trigger?(Input::B)
      cancel_point_confirm
    elsif [Input::LEFT,Input::RIGHT,Input::UP,Input::DOWN].any? {|key| Input.repeat?(key)}
      @point_confirm_index = 1-@point_confirm_index
      sound(:cursor)
      refresh_point_confirm
    elsif Input.trigger?(Input::C)
      if @point_confirm_index == 1
        cancel_point_confirm
      elsif talent_actor.gain_talent(@selected_id)
        @talent_scheme << @selected_id
        @point_confirm = false
        @detail_open = false
        hide_talent_popup
        sound(:decision)
        refresh_tree
      else
        sound(:buzzer)
        refresh_point_confirm
      end
    end
  end

  alias talent_learning_update update
  def update
    unless TouhouTalentUI.enabled?
      undo_talent_scheme
      hide_talent_popup
      return talent_learning_update
    end
    @talent_popup.update if @talent_popup
    return update_talent_confirm if @talent_confirm
    return update_point_confirm if @point_confirm
    return talent_learning_update unless @phase == :tree
    if @detail_open
      # 消耗关闭说明的按键，不把同一次方向输入传给节点导航。
      if Input.trigger?(Input::B) || [Input::LEFT,Input::RIGHT,Input::UP,Input::DOWN].any? {|key| Input.trigger?(key)}
        close_talent_details
      elsif Input.trigger?(Input::C)
        if talent_actor.talent_lv(@selected_id)>0
          close_talent_details
        else
          @point_confirm = true
          @point_confirm_index = 0
          refresh_point_confirm
          sound(:decision)
        end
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
    end
  end

  # 保留离开扇面时的本次方案确认，沿用同一皮肤。
  alias talent_learning_show_chooser show_chooser
  def show_chooser
    if @talent_scheme.empty?
      @detail_open = false
      @point_confirm = false
      hide_talent_popup
      return talent_learning_show_chooser
    end
    @detail_open = false
    @talent_confirm = true
    @talent_confirm_index = 0
    refresh_talent_confirm
    sound(:decision)
  end

  def refresh_talent_confirm
    @talent_popup.prepare(140,137,360,220)
    w = @talent_popup.contents.width
    @talent_popup.write(0,0,w,29,"确认本次加点方案",21,Color.new(249,216,151),1)
    @talent_popup.write(0,31,w,24,"本次使用 "+@talent_scheme.size.to_s+" 点天赋",17,Color.new(245,245,245),1)
    ["全部确定","撤销一次","全部放弃"].each_with_index do |label,i|
      @talent_popup.write(8,64+i*36,w-16,30,label,18,Color.new(245,245,245),1)
    end
    @talent_popup.cursor_rect.set(8,64+@talent_confirm_index*36,w-16,30)
    @talent_popup.active = true
  end

  def update_talent_confirm
    if Input.trigger?(Input::B)
      @talent_confirm = false
      hide_talent_popup
      sound(:cancel)
    elsif Input.repeat?(Input::UP) || Input.repeat?(Input::DOWN)
      step = Input.repeat?(Input::UP) ? -1 : 1
      @talent_confirm_index = (@talent_confirm_index+step)%3
      sound(:cursor)
      refresh_talent_confirm
    elsif Input.trigger?(Input::C)
      case @talent_confirm_index
      when 0
        @talent_scheme.clear
      when 1
        id = @talent_scheme[-1]
        @talent_scheme.pop if id && talent_actor.drop_talent(id)
      when 2
        undo_talent_scheme
      end
      @talent_confirm = false
      hide_talent_popup
      sound(:decision)
      refresh_tree
      talent_learning_show_chooser if @talent_confirm_index != 1
    end
  end

  def undo_talent_scheme
    until @talent_scheme.empty?
      id = @talent_scheme[-1]
      break unless talent_actor.drop_talent(id)
      @talent_scheme.pop
    end
  end

  alias talent_learning_dispose dispose_display
  def dispose_display
    undo_talent_scheme
    if @talent_popup
      @talent_popup.dispose
      @talent_popup = nil
    end
    talent_learning_dispose
  end
end
