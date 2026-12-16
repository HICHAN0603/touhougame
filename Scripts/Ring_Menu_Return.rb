# encoding: UTF-8
#==============================================================================
# ■ 环形菜单·返回层级
# 放在其他菜单扩展之后、Main之前。记录仅属于本次场景访问，不写入存档。
#==============================================================================
module TouhouRingReturn
  SCENES = [Scene_Item, Scene_Skill, Scene_Equip, Scene_Status,
    Scene_Formation, Scene_Task, Scene_Lvup, Scene_MonsterBook, Scene_Talent,
    Scene_Save, Scene_End, Scene_Load, Scene_Setting]

  def self.supported?(scene)
    SCENES.any? {|klass| scene.is_a?(klass)}
  end

  # 子场景结束后传递来源；去地图、标题或退出时自然丢弃，不污染下次菜单。
  def self.finish(scene)
    context = scene.instance_variable_get(:@ring_return_context)
    return unless context
    target = $scene
    return if target.equal?(scene)
    # 原结束界面的X、原存档取消可能直接回地图，仅菜单来源需要改回环形菜单。
    if target.is_a?(Scene_Map) && (scene.is_a?(Scene_End) || scene.is_a?(Scene_Save))
      target = $scene = Scene_Menu.new
    end
    return unless target.is_a?(Scene_Menu) || supported?(target)
    context = context.dup
    # 角色切换会重建场景；记录当前角色，退回选人时保持光标位置。
    if context[:need_actor]
      index = scene.instance_variable_get(:@actor_index)
      context[:actor_index] = index if index.is_a?(Integer)
    end
    target.instance_variable_set(:@ring_return_context, context)
    scene.instance_variable_set(:@ring_return_context, nil)
  end
end

#==============================================================================
# ■ 子环位置恢复：保持原分组、原选项，直接处于可操作状态
#==============================================================================
class Window_RingMenu
  def ring_return_context
    return nil unless @layer == :sub
    item = get_selected_item
    return {:main_index => @main_index, :sub_index => @sub_index,
      :scene => item[:scene], :need_actor => item[:need_actor]}
  end

  def restore_ring_context(context)
    main = context[:main_index]
    return false unless main.is_a?(Integer) && main >= 0 && main < @main_data.size
    items = @main_data[main][:items]
    # 优先按场景找回选项，之后调整菜单顺序也不会误选到别的功能。
    sub = items.index(items.find {|item| item[:scene] == context[:scene]})
    return false unless sub
    @main_index, @sub_index = main, sub
    @layer, @mode, @steps = :sub, MODE_WAIT, 0
    refresh
    return true
  end
end

#==============================================================================
# ■ 菜单来源登记与选人恢复
#==============================================================================
class Scene_Menu
  alias ring_return_original_update update
  def update
    context = @command_window.ring_return_context
    context[:actor_index] = @status_window.index if context
    ring_return_original_update
    # 只有真正离开环形菜单进入功能场景，才给新场景登记来源。
    if context && !$scene.equal?(self) && TouhouRingReturn.supported?($scene)
      $scene.instance_variable_set(:@ring_return_context, context)
    end
  end

  # 由环形菜单main在首次Graphics.transition之前调用，避免闪现第一层。
  def restore_ring_return_context
    context = @ring_return_context
    @ring_return_context = nil
    return unless context && @command_window.restore_ring_context(context)
    @talent_return = false # 统一恢复后，不再重复执行旧的天赋专用恢复。
    @command_window.active = true
    @status_window.active = false
    @status_window.visible = false
    @selected_scene_class = nil
    if context[:need_actor] && !$game_party.actors.empty?
      @selected_scene_class = context[:scene]
      @command_window.active = false
      @status_window.active = true
      @status_window.visible = true
      index = context[:actor_index] || 0
      @status_window.index = [[index, 0].max, $game_party.actors.size - 1].min
    end
  end
end

#==============================================================================
# ■ 场景出口接入
# 包装最终main，保留各界面的内部返回、窗口释放、存读档和过渡流程。
#==============================================================================
TouhouRingReturn::SCENES.each do |klass|
  klass.class_eval do
    alias ring_return_original_main main
    def main
      ring_return_original_main
      TouhouRingReturn.finish(self)
    end
  end
end
