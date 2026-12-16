# encoding: UTF-8
#==============================================================================
# ■ 天赋立绘选人 / 放在Scene_Talent之后
# 静态扇子 + 角色立绘 + 姓名图；透明区域直接显示当前地图。
# 左右切换时整组素材横向滑动。两人未入队也能显示，各自进入对应天赋树。
#==============================================================================
module TouhouTalentUI
  SELECTION_ACTORS = [1,2]
  SELECTION_IMAGES = {1 => ["marisa","name_marisa"],2 => ["alice","name_alice"]}
  SELECTION_NAME_X = 80
  SELECTION_NAME_Y = 416
  SELECTION_SLIDE_FRAMES = 12
  SELECTION_TRANSITION_FRAMES = 20
  SELECTION_TRANSITION = "Graphics/Transitions/右渦巻き"
end

class Scene_Talent
  alias talent_selection_create_display create_display
  def create_display
    requested_actor = @actor_id
    # 先统一建立立绘选人页，不沿用旧的队伍成员列表和爱丽丝占位弹框。
    @actor_id = nil
    talent_selection_create_display
    @actor_id = requested_actor
    @actor_ids = TouhouTalentUI::SELECTION_ACTORS.dup
    @actor_index = @actor_ids.index(requested_actor) || 0
    refresh_chooser
    # 保留事件脚本直接进入对应角色天赋树的用法，正常菜单入口不传角色ID。
    begin_actor if [1,2].include?(requested_actor)
  end

  def play_entry_transition
    if @phase == :choose && !@selection_transition_played
      Graphics.transition(TouhouTalentUI::SELECTION_TRANSITION_FRAMES,
        TouhouTalentUI::SELECTION_TRANSITION,40)
    else
      Graphics.transition(0)
    end
    @selection_transition_played = true
  end

  def create_selection_layers
    return if @selection_groups
    @selection_groups = {}
    @selection_fan_bitmap = TouhouTalentUI.picture("fan_rotation")
    TouhouTalentUI::SELECTION_ACTORS.each do |id|
      images = TouhouTalentUI::SELECTION_IMAGES[id]
      fan = add_sprite(@selection_fan_bitmap,10)
      portrait = add_sprite(TouhouTalentUI.picture(images[0]),11)
      name = add_sprite(TouhouTalentUI.picture(images[1]),12,
        TouhouTalentUI::SELECTION_NAME_X,TouhouTalentUI::SELECTION_NAME_Y)
      @selection_groups[id] = [fan,portrait,name]
    end
  end

  def position_selection_group(id,offset,visible=true)
    @selection_groups[id].each_with_index do |sprite,index|
      sprite.x = offset.round+(index == 2 ? TouhouTalentUI::SELECTION_NAME_X : 0)
      sprite.y = index == 2 ? TouhouTalentUI::SELECTION_NAME_Y : 0
      sprite.visible = visible
    end
  end

  def hide_selection_layers
    return unless @selection_groups
    @selection_groups.each {|id,group| group.each {|sprite| sprite.visible = false}}
  end

  def refresh_chooser
    create_selection_layers
    @actor_ids = TouhouTalentUI::SELECTION_ACTORS.dup
    @actor_index = 0 if @actor_index.nil? || @actor_index >= @actor_ids.size
    @selection_sliding = false
    @phase = :choose
    # 不绘制边框、点数、操作提示或整屏遮罩；姓名直接使用素材图片。
    @chooser.bitmap.clear
    @chooser.visible = false
    @header.bitmap.clear
    @header.visible = false
    hide_selection_layers
    position_selection_group(@actor_ids[@actor_index],0)
  end

  def start_selection_slide(direction)
    return if @selection_sliding
    @selection_from = @actor_ids[@actor_index]
    @actor_index = (@actor_index+direction)%@actor_ids.size
    @selection_to = @actor_ids[@actor_index]
    @selection_direction = direction
    @selection_slide_tick = 0
    @selection_sliding = true
    position_selection_group(@selection_from,0)
    position_selection_group(@selection_to,direction*640)
    sound(:cursor)
  end

  def update_selection_slide
    @selection_slide_tick += 1
    t = [@selection_slide_tick.to_f/TouhouTalentUI::SELECTION_SLIDE_FRAMES,1.0].min
    progress = t*t*(3-2*t)
    position_selection_group(@selection_from,-@selection_direction*640*progress)
    position_selection_group(@selection_to,@selection_direction*640*(1-progress))
    if t >= 1.0
      position_selection_group(@selection_from,0,false)
      position_selection_group(@selection_to,0)
      @selection_sliding = false
    end
  end

  alias talent_selection_begin_actor begin_actor
  def begin_actor
    # 切换到当前角色的节点配置，两人继续共用同一套展开与交互流程。
    switch_talent_actor(@actor_ids[@actor_index])
    hide_selection_layers
    @selection_sliding = false
    talent_selection_begin_actor
  end

  alias talent_selection_update update
  def update
    return talent_selection_update unless TouhouTalentUI.enabled? && @phase == :choose
    if Input.trigger?(Input::B)
      sound(:cancel)
      return_to_menu
      return
    end
    if @selection_sliding
      update_selection_slide
      return
    end
    if Input.repeat?(Input::LEFT)
      start_selection_slide(-1)
    elsif Input.repeat?(Input::RIGHT)
      start_selection_slide(1)
    elsif Input.trigger?(Input::C)
      sound(:decision)
      begin_actor
    end
  end

  alias talent_selection_show_chooser show_chooser
  def show_chooser
    @selection_sliding = false
    talent_selection_show_chooser
    # 返回仍在同一场景的选人阶段，不再次调用进入过渡。
  end
end
