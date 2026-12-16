# RPG Maker XP / RGSS1. Packed as SaveLoad_Ornate_UI in Data/Scripts.rxdata.
# The shared background lives in Windowskins; fixed labels reuse the original Pictures.
module SaveLoadOrnate
  SLOT_COUNT = 50
  SLOT_WIDTH = 212
  SLOT_HEIGHT = 352

  def self.filename(index)
    BBS_66RPG_DIR + "Save#{index}.rxdata"
  end

  def self.picture(name)
    RPG::Cache.picture("SaveLoad_" + name)
  end
end

class Window_SaveSlots < Window_Selectable
  def initialize
    super(-2, 104, SaveLoadOrnate::SLOT_WIDTH, SaveLoadOrnate::SLOT_HEIGHT)
    @item_max = SaveLoadOrnate::SLOT_COUNT
    @column_max = 1
    self.contents = Bitmap.new(width - 32, @item_max * 32)
    self.opacity = 0
    self.back_opacity = 0
    self.z = 1010
    @cursor_sprite = Sprite.new
    @cursor_sprite.bitmap = SaveLoadOrnate.picture("Cursor")
    @cursor_sprite.z = 1011
    @cursor_sprite.x = self.x + 16
    refresh
    self.index = 0
  end

  def refresh
    self.contents.clear
    for i in 0...@item_max
      path = SaveLoadOrnate.filename(i)
      has_save = FileTest.exist?(path)
      self.contents.font.size = 18
      self.contents.font.color = has_save ? Color.new(228, 226, 206) : Color.new(126, 145, 151)
      self.contents.draw_text(13, i * 32, 32, 32, sprintf("%02d", i + 1))
      self.contents.font.size = 14
      date = has_save ? File.mtime(path).strftime("%m/%d %H:%M") : "— 空档 —"
      self.contents.draw_text(51, i * 32, 124, 32, date)
    end
  end

  def update_cursor_rect
    super
    self.cursor_rect.empty
    return if @cursor_sprite.nil?
    @cursor_sprite.x = self.x + 16
    @cursor_sprite.y = self.y + 16 + @index * 32 - self.oy
    first_y = self.y + 16
    last_y = self.y + self.height - 16 - 32
    @cursor_sprite.visible = @index >= 0 &&
      @cursor_sprite.y >= first_y && @cursor_sprite.y <= last_y
  end

  def dispose
    @cursor_sprite.dispose if @cursor_sprite && !@cursor_sprite.disposed?
    super
  end
end

class Window_SaveDetails < Window_Base
  attr_reader :index

  PREVIEW_X = 221
  PREVIEW_Y = 29
  PREVIEW_WIDTH = 400
  PREVIEW_HEIGHT = 300

  def initialize(index)
    super(204, 12, 432, 464)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.opacity = 0
    self.back_opacity = 0
    self.z = 1010
    @preview = Sprite.new
    @preview.z = 1012
    @walkers = Array.new(4) do
      sprite = Sprite.new
      sprite.z = 1013
      sprite.visible = false
      sprite
    end
    @index = index
    refresh
  end

  def index=(index)
    @index = index
  end

  def clear_preview
    if @preview.bitmap
      @preview.bitmap.dispose
      @preview.bitmap = nil
    end
    @preview.visible = false
  end

  def refresh
    self.contents.clear
    clear_preview
    @walkers.each {|sprite| sprite.visible = false; sprite.bitmap = nil}
    @ticks = 0
    path = SaveLoadOrnate.filename(@index)
    unless FileTest.exist?(path)
      draw_preview_message("此槽位尚未存档")
      return
    end

    characters = []
    begin
      File.open(path, "rb") do |file|
        # The first object already records the saved party in formation order.
        # Both the two-field XP header and the extended five-field header work.
        characters = Marshal.load(file)
        draw_metadata(file.mtime, Marshal.load(file))
      end
    rescue StandardError
      self.contents.font.size = 18
      self.contents.draw_text(0, 374, 400, 32, "存档信息暂不可用", 1)
    end
    draw_preview(path)
    show_walkers(characters) if characters.is_a?(Array)
  end

  def draw_metadata(stamp, frame_count)
    seconds = frame_count / Graphics.frame_rate
    duration = sprintf("%02d:%02d:%02d", seconds/3600, seconds/60%60, seconds%60)
    # Reuse the save-time and play-time rows at native resolution.
    labels = SaveLoadOrnate.picture("Labels")
    self.contents.font.size = 19
    self.contents.font.color = Color.new(232, 231, 216)
    [stamp.strftime("%Y/%m/%d %H:%M"), duration].each_with_index do |value,i|
      y = 353 + i*37
      self.contents.blt(20, y, labels, Rect.new(8, 47+i*42, 100, 32))
      self.contents.draw_text(141, y, 237, 32, value)
    end
  end

  def show_walkers(characters)
    characters[0,4].each_with_index do |entry,i|
      next unless entry.is_a?(Array) && entry[0].is_a?(String) && entry[0] != ""
      begin
        bitmap = RPG::Cache.character(entry[0],entry[1].to_i)
      rescue StandardError
        next   # A removed character graphic must not hide the rest of the party.
      end
      sprite = @walkers[i]
      w,h = bitmap.width/4,bitmap.height/4
      next if w == 0 || h == 0
      sprite.bitmap = bitmap
      scale = [1.0, 60.0/w, 64.0/h].min
      sprite.zoom_x = sprite.zoom_y = scale
      sprite.x = PREVIEW_X + (i%2 == 0 ? 4 : PREVIEW_WIDTH-4-(w*scale).round)
      sprite.y = PREVIEW_Y + (i<2 ? 4 : PREVIEW_HEIGHT-4-(h*scale).round)
      sprite.src_rect.set(rand(4)*w,rand(4)*h,w,h)
      sprite.visible = true
    end
  end

  def update
    super
    @ticks += 1
    return unless @ticks % 8 == 0
    @walkers.each_with_index do |sprite,i|
      next unless sprite.visible
      rect = sprite.src_rect
      w,h = rect.width,rect.height
      row = rect.y/h
      # Each member takes several steps before choosing a new direction.
      row = (row + 1 + rand(3)) % 4 if (@ticks/8 + i*3) % 12 == 0
      rect.set((rect.x/w+1)%4*w,row*h,w,h)
    end
  end

  def draw_preview(path)
    shot_path = BBS_66RPG_DIR + "Save#{@index}.jpg"
    if !FileTest.exist?(shot_path) || File.mtime(shot_path) < File.mtime(path) - 86400
      draw_preview_message("此存档暂无可用截图")
      return
    end
    begin
      @preview.bitmap = Bitmap.new(shot_path)
      scale = [PREVIEW_WIDTH.to_f / @preview.bitmap.width, PREVIEW_HEIGHT.to_f / @preview.bitmap.height].min
      image_width = (@preview.bitmap.width * scale).to_i
      image_height = (@preview.bitmap.height * scale).to_i
      @preview.zoom_x = scale
      @preview.zoom_y = scale
      @preview.x = PREVIEW_X + (PREVIEW_WIDTH - image_width) / 2
      @preview.y = PREVIEW_Y + (PREVIEW_HEIGHT - image_height) / 2
      @preview.visible = true
    rescue StandardError
      clear_preview
      draw_preview_message("此存档暂无可用截图")
    end
  end

  def draw_preview_message(message)
    self.contents.font.size = 20
    self.contents.font.color = Color.new(180, 190, 188)
    self.contents.draw_text(0, 134, 400, 32, message, 1)
  end

  def dispose
    clear_preview
    @walkers.each {|sprite| sprite.dispose}
    @preview.dispose
    super
  end
end

module SaveLoadOrnateScene
  def run_save_load_ui(load_mode)
    # Use the menu-entry snapshot when available; title loading has its own backdrop.
    @scene_backdrop = Sprite.new
    @scene_backdrop.z = 999
    if load_mode && !@from_menu
      @scene_backdrop.bitmap = RPG::Cache.title("LostRecord/background")
    elsif Screen.instance_variable_get(:@shot_ready) && FileTest.exist?(BBS_66RPG_DIR+"shot.jpg")
      begin
        @map_snapshot = Bitmap.new(BBS_66RPG_DIR+"shot.jpg")
        @scene_backdrop.bitmap = @map_snapshot
      rescue StandardError
        @scene_backdrop.bitmap = nil
      end
    end
    if @scene_backdrop.bitmap
      @scene_backdrop.zoom_x = 640.0 / @scene_backdrop.bitmap.width
      @scene_backdrop.zoom_y = 480.0 / @scene_backdrop.bitmap.height
    end
    @background_sprite = Sprite.new
    @background_sprite.bitmap = RPG::Cache.windowskin("saveLoadBackground")
    @background_sprite.z = 1000
    @title_sprite = Sprite.new
    @title_sprite.bitmap = SaveLoadOrnate.picture("Titles")
    @title_sprite.src_rect.set(0, load_mode ? 48 : 0, 180, 48)
    @title_sprite.x = 26
    @title_sprite.y = 17
    @title_sprite.z = 1020
    @count_sprite = Sprite.new
    @count_sprite.bitmap = SaveLoadOrnate.picture("Counts")
    @count_sprite.x = 54
    @count_sprite.y = 78
    @count_sprite.z = 1020
    @shade_sprite = Sprite.new
    @shade_sprite.bitmap = SaveLoadOrnate.picture("ListShade")
    @shade_sprite.x = 13
    @shade_sprite.y = 116
    @shade_sprite.z = 1005
    @command_window = Window_SaveSlots.new
    initial_index = $game_temp.last_file_index
    initial_index = 0 if initial_index.nil?
    initial_index = [[initial_index, 0].max, SaveLoadOrnate::SLOT_COUNT - 1].min
    @command_window.index = initial_index
    @content_window = Window_SaveDetails.new(initial_index)
    update_slot_count
    Graphics.transition
    loop do
      Graphics.update
      Input.update
      update
      @content_window.update
      update_slot_count
      break if $scene != self
    end
    Graphics.freeze
  ensure
    @command_window.dispose if @command_window && !@command_window.disposed?
    @content_window.dispose if @content_window && !@content_window.disposed?
    [@shade_sprite, @count_sprite, @title_sprite, @background_sprite, @scene_backdrop].each do |sprite|
      sprite.dispose if sprite && !sprite.disposed?
    end
    @map_snapshot.dispose if @map_snapshot && !@map_snapshot.disposed?
  end

  def update_slot_count
    return if @count_sprite.nil? || @command_window.nil?
    @count_sprite.src_rect.set(0, @command_window.index * 34, 164, 34)
  end
end

class Scene_Save
  include SaveLoadOrnateScene
  def main
    run_save_load_ui(false)
  end
end

class Scene_Load
  include SaveLoadOrnateScene
  def main
    run_save_load_ui(true)
  end
end
