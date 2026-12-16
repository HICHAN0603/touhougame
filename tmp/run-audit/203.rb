# Original icon-command script: www.66RPG.com. Attribution retained.
# Actor-side command panel: attack, skill, guard, item, escape.
module Momo_IconCommand
  BUTTONS = ["B_Menu_01", "B_Menu_02", "B_Menu_03", "B_Menu_04", "B_Menu_06"]
  ROW_HEIGHT = 32
  RIGHT_GAP = 12
  SCREEN_MARGIN = 6
  # 头像原尺寸显示；右下角与首个按钮重叠，由按钮遮住。
  PORTRAIT_OVERLAP_X = 20
  PORTRAIT_OVERLAP_Y = 12
end

class Window_CommandIcon < Window_Selectable
  attr_accessor :last_index
  def initialize(x, y, commands)
    super(x, y, 32, 32)
    self.opacity = 0
    self.back_opacity = 0
    @commands = commands
    @item_max = commands.size
    @column_max = 1
    @index = 0
    @last_index = nil
    @portrait = Sprite.new
    @portrait.visible = false
    @portrait_actor_id = nil
    @buttons = []
    @normal = []
    @selected = []
    commands.each do |name|
      @normal << RPG::Cache.load_bitmap("Graphics/Battlestatus/", name)
      @selected << RPG::Cache.load_bitmap("Graphics/Battlestatus/", name + "A")
      @buttons << Sprite.new
    end
    icon_update
  end

  # 按数据库角色 ID 读取，不使用队伍序号；缺少素材时清空旧头像。
  def command_actor=(actor)
    actor_id = actor == nil ? nil : actor.id
    if actor_id != @portrait_actor_id
      @portrait_actor_id = actor_id
      @portrait.bitmap = nil
      if actor_id != nil
        name = "actor_" + actor_id.to_s
        if FileTest.exist?("Graphics/Battlestatus/" + name + ".png")
          @portrait.bitmap = RPG::Cache.load_bitmap("Graphics/Battlestatus/", name)
        end
      end
    end
    update_command_portrait
  end
  
  def update_command_portrait
    return if @portrait == nil
    @portrait.visible = self.visible && @portrait.bitmap != nil
    return if @portrait.bitmap == nil
    # 左上角原尺寸显示：横向重叠40、纵向重叠32像素，越过素材透明边距，让攻击按钮实际盖住图标右下角。
    @portrait.zoom_x = @portrait.zoom_y = 1.0
    @portrait.x = self.x - @portrait.bitmap.width + 40
    @portrait.y = self.y - @portrait.bitmap.height + 32
    @portrait.z = self.z + 99
  end
  
  def panel_width
    return @normal.collect { |b| b.width }.max
  end

  def panel_height
    return (@item_max - 1) * Momo_IconCommand::ROW_HEIGHT + @normal[-1].height
  end

  def update
    # Keep the existing up/down controls; do not process input twice.
    if self.active && self.visible
      if Input.repeat?(Input::DOWN)
        self.index = (self.index + 1) % @item_max
        $game_system.se_play($data_system.cursor_se)
      elsif Input.repeat?(Input::UP)
        self.index = (self.index - 1 + @item_max) % @item_max
        $game_system.se_play($data_system.cursor_se)
      end
    end
    icon_update
    @last_index = self.index
  end

  def icon_update
    update_command_portrait
    return if @buttons == nil
    @buttons.each_with_index do |sprite, i|
      sprite.bitmap = (self.index == i) ? @selected[i] : @normal[i]
      sprite.x = self.x
      sprite.y = self.y + i * Momo_IconCommand::ROW_HEIGHT
      sprite.z = self.z + 100
      sprite.visible = self.visible
      sprite.opacity = (i == 4 && !$game_temp.battle_can_escape) ? 112 : 255
    end
  end

  def visible=(value)
    super(value)
    icon_update
  end

  def need_reset
    icon_update
  end

  def dispose
    # 只释放精灵，头像位图由 RPG::Cache 持有，避免其他地方引用失效。
    @portrait.dispose if @portrait && !@portrait.disposed?
    @buttons.each { |sprite| sprite.dispose } if @buttons
    # Bitmaps belong to RPG::Cache and must not be disposed here.
    super
  end
end

class Scene_Battle
  alias scene_battle_icon_command_start_phase1 start_phase1
  def start_phase1
    if @actor_command_window && !@actor_command_window.disposed?
      @actor_command_window.dispose
    end
    @actor_command_window = Window_CommandIcon.new(0, 0, Momo_IconCommand::BUTTONS)
    @actor_command_window.active = false
    @actor_command_window.visible = false
    scene_battle_icon_command_start_phase1
  end

  alias scene_battle_icon_command_phase3_setup_command_window phase3_setup_command_window
  def phase3_setup_command_window
    scene_battle_icon_command_phase3_setup_command_window
    update_actor_command_anchor
  end

  def update_actor_command_anchor
    window = @actor_command_window
    return unless window.is_a?(Window_CommandIcon)
    return if window.disposed?
    window.command_actor = @active_actor
    return if !window.visible || @active_actor == nil
    x = @active_actor.screen_x
    y = @active_actor.screen_y
    right = x + 24
    center_y = y - 32
    if @spriteset
      sprites = @spriteset.instance_variable_get(:@actor_sprites)
      sprite = sprites.find { |s| s.battler == @active_actor } if sprites
      if sprite && !sprite.disposed? && sprite.bitmap
        right = sprite.x + (sprite.src_rect.width - sprite.ox) * sprite.zoom_x
        center_y = sprite.y + (sprite.src_rect.height / 2.0 - sprite.oy) * sprite.zoom_y
      end
    end
    width = Graphics.respond_to?(:width) ? Graphics.width : 640
    height = Graphics.respond_to?(:height) ? Graphics.height : 480
    margin = Momo_IconCommand::SCREEN_MARGIN
    window.x = [[right + Momo_IconCommand::RIGHT_GAP, margin].max,
                width - window.panel_width - margin].min.to_i
    window.y = [[center_y - window.panel_height / 2, margin].max,
                height - window.panel_height - margin].min.to_i
    window.icon_update
  end
end

class Spriteset_Battle
  alias momo_command_anchor_update update
  def update
    momo_command_anchor_update
    # Run after sprite/camera updates, without processing menu input again.
    if $scene.is_a?(Scene_Battle) && $scene.spriteset.equal?(self)
      $scene.update_actor_command_anchor
    end
  end
end
