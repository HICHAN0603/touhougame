#==============================================================================
# ■ 词缀装备回收系统
#------------------------------------------------------------------------------
#  功能：
#    1. 打开回收界面，显示所有词缀装备
#    2. 选择单件装备分解，获得魔晶石（存入200号变量）
#    3. 批量分解所有词缀装备
#    4. 穿着中的装备禁止分解
#    5. 分解前弹出确认框
#------------------------------------------------------------------------------
#  使用方式：
#    事件脚本：$scene = Scene_Recycle.new
#==============================================================================

#==============================================================================
# ■ 词缀装备回收系统（修复版）
#------------------------------------------------------------------------------
#  修复内容：
#    1. 所有 self.contents.clear 改为安全清空
#    2. 所有 refresh 方法增加 contents 存在性检查
#==============================================================================

module Recycle_Config
  
  # 分解产出表（稀有度 → 魔晶石数量）
  REWARD_TABLE = {
    :common    => 1,
    :uncommon  => 3,
    :epic      => 7,
    :legendary => 15,
  }
  
  # 存储魔晶石的变量ID
  MAGIC_STONE_VAR = 25
  
  # 分解时的音效
  RECYCLE_SE = "se_pldead01"
  CANCEL_SE = "se_cancel00"
  
  # 窗口位置/大小
  LIST_X = 0
  LIST_Y = 64
  LIST_WIDTH = 320
  LIST_HEIGHT = 368
  
  INFO_X = 336
  INFO_Y = 48
  INFO_WIDTH = 288
  INFO_HEIGHT = 256
  
  ACTION_X = 336
  ACTION_Y = 320
  ACTION_WIDTH = 288
  ACTION_HEIGHT = 112
  
  TITLE_X = 0
  TITLE_Y = 0
  TITLE_WIDTH = 640
  TITLE_HEIGHT = 64
end

#==============================================================================
# ■ Window_Recycle_Title
#==============================================================================
class Window_Recycle_Title < Window_Base
  def initialize
    super(Recycle_Config::TITLE_X, Recycle_Config::TITLE_Y,
          Recycle_Config::TITLE_WIDTH, Recycle_Config::TITLE_HEIGHT)
    self.opacity = 0
    refresh
  end
  
  def refresh
    # ★ 安全清空 ★
    if self.contents != nil && !self.contents.disposed?
      self.contents.clear
    else
      self.contents = Bitmap.new(width - 32, height - 32)
    end
    
    self.contents.font.color = system_color
    self.contents.draw_text(4, 0, 200, 32, "◆ 魔晶石回收炉")
    
    stone = $game_variables[Recycle_Config::MAGIC_STONE_VAR]
    self.contents.font.color = Color.new(255, 215, 0)
    self.contents.draw_text(420, 0, 200, 32, "魔晶石：")
    self.contents.draw_text(460, 0, 120, 32, stone.to_s, 2)
  end
  
  def update_stone
    refresh
  end
end

#==============================================================================
# ■ Window_Recycle_Item
#==============================================================================
class Window_Recycle_Item < Window_Selectable
  attr_reader :data
  
  def initialize
    super(Recycle_Config::LIST_X, Recycle_Config::LIST_Y,
          Recycle_Config::LIST_WIDTH, Recycle_Config::LIST_HEIGHT)
    self.opacity = 0
    @data = []
    @column_max = 1
    refresh
    self.index = 0
  end
  
  def refresh
    @data.clear
    
    $game_system.affix_armors.each do |affix_id, affix_data|
      if $game_party.armor_number(affix_id) > 0
        @data.push(affix_id)
      end
    end
    
    @item_max = @data.size
    
    # ★ 重新创建 Bitmap ★
    if self.contents != nil
      self.contents.dispose
      self.contents = nil
    end
    
    if @item_max > 0
      self.contents = Bitmap.new(width - 32, @item_max * 32)
      for i in 0...@item_max
        draw_item(i)
      end
    else
      self.contents = Bitmap.new(width - 32, 32)
      self.contents.font.color = disabled_color
      self.contents.draw_text(4, 0, 200, 32, "没有可分解的装备")
    end
  end
  
  def draw_item(index)
    item = @data[index]
    y = index * 32
    
    affix_data = $game_system.get_affix_armor(item)
    return if affix_data.nil?
    
    base_armor = $data_armors[affix_data[:base_id]]
    return if base_armor.nil?
    
    name = base_armor.name
    for affix_name in affix_data[:affixes]
      name += "·" + affix_name
    end
    
    color = get_affix_color(affix_data[:affixes])
    
    self.contents.font.color = color
    self.contents.draw_text(4, y, 220, 32, name, 0)
    
    if equipped?(item)
      self.contents.font.color = Color.new(255, 50, 50)
      self.contents.draw_text(224, y, 60, 32, "[已装备]")
    end
    
    count = $game_party.armor_number(item)
    self.contents.font.color = normal_color
    self.contents.draw_text(0, y, self.contents.width - 20, 32, "×" + count.to_s, 2)
  end
  
  def get_affix_color(affixes)
    highest_rarity = :common
    highest_weight = 0
    
    for affix_name in affixes
      affix_data = $affix_pool[affix_name]
      next if affix_data.nil?
      
      current_weight = AFFIX_RARITY[affix_data[:rarity]][:weight] rescue 0
      if current_weight > highest_weight
        highest_weight = current_weight
        highest_rarity = affix_data[:rarity]
      end
    end
    
    return AFFIX_RARITY[highest_rarity][:color] rescue Color.new(255, 255, 255)
  end
  
  def equipped?(affix_id)
    for actor in $game_party.actors
      return true if actor.armor1_id == affix_id
      return true if actor.armor2_id == affix_id
      return true if actor.armor3_id == affix_id
      return true if actor.armor4_id == affix_id
    end
    return false
  end
  
  def current_item
    return @data[self.index] if self.index >= 0 && self.index < @data.size
    return nil
  end
  
  def empty?
    return @data.empty?
  end
end

#==============================================================================
# ■ Window_Recycle_Info
#==============================================================================
class Window_Recycle_Info < Window_Base
  def initialize
    super(Recycle_Config::INFO_X, Recycle_Config::INFO_Y,
          Recycle_Config::INFO_WIDTH, Recycle_Config::INFO_HEIGHT)
    self.opacity = 0
    @affix_id = nil
    refresh
  end
  
  def refresh(affix_id = nil)
    @affix_id = affix_id
    
    # ★ 重新创建 Bitmap ★
    if self.contents != nil
      self.contents.dispose
      self.contents = nil
    end
    self.contents = Bitmap.new(width - 32, height - 32)
    
    if affix_id.nil?
      self.contents.font.color = disabled_color
      self.contents.draw_text(4, 0, 260, 32, "← 选择一件装备")
      return
    end
    
    affix_data = $game_system.get_affix_armor(affix_id)
    if affix_data.nil?
      self.contents.font.color = disabled_color
      self.contents.draw_text(4, 0, 260, 32, "数据不存在")
      return
    end
    
    base_armor = $data_armors[affix_data[:base_id]]
    if base_armor.nil?
      self.contents.font.color = disabled_color
      self.contents.draw_text(4, 0, 260, 32, "母本不存在")
      return
    end
    
    # 图标
    begin
      icon = RPG::Cache.icon(base_armor.icon_name)
      self.contents.blt(4, 4, icon, Rect.new(0, 0, 24, 24), 255)
    rescue
    end
    
    # 名称
    name = base_armor.name
    for affix_name in affix_data[:affixes]
      name += "·" + affix_name
    end
    color = get_affix_color(affix_data[:affixes])
    self.contents.font.color = color
    self.contents.draw_text(32, 4, 220, 32, name, 0)
    
    # 词缀列表
    y = 40
    self.contents.font.color = system_color
    self.contents.draw_text(4, y, 80, 24, "词缀：")
    self.contents.font.color = normal_color
    text = ""
    for affix_name in affix_data[:affixes]
      text += affix_name + "  "
    end
    self.contents.draw_text(64, y, 200, 24, text, 0)
    y += 28
    
    # 稀有度
    self.contents.font.color = system_color
    self.contents.draw_text(4, y, 80, 24, "稀有度：")
    rarity = get_highest_rarity(affix_data[:affixes])
    rarity_name = AFFIX_RARITY[rarity][:name] rescue "未知"
    self.contents.font.color = get_rarity_color(rarity)
    self.contents.draw_text(64, y, 100, 24, rarity_name, 0)
    y += 28
    
    # 分解收益
    reward = get_reward(affix_data[:affixes])
    self.contents.font.color = system_color
    self.contents.draw_text(4, y, 80, 24, "分解收益：")
    self.contents.font.color = Color.new(255, 215, 0)
    self.contents.draw_text(80, y, 80, 24, reward.to_s + " 魔晶石", 0)
    y += 28
    
    # 持有数量
    count = $game_party.armor_number(affix_id)
    self.contents.font.color = system_color
    self.contents.draw_text(4, y, 80, 24, "持有数量：")
    self.contents.font.color = normal_color
    self.contents.draw_text(80, y, 60, 24, count.to_s, 0)
    y += 28
    
    # 是否已装备
    if equipped?(affix_id)
      self.contents.font.color = Color.new(255, 50, 50)
      self.contents.draw_text(4, y, 200, 24, "⚠ 正在装备中，无法分解")
    end
  end
  
  def get_highest_rarity(affixes)
    highest = :common
    highest_weight = 0
    for affix_name in affixes
      data = $affix_pool[affix_name]
      next if data.nil?
      w = AFFIX_RARITY[data[:rarity]][:weight] rescue 0
      if w > highest_weight
        highest_weight = w
        highest = data[:rarity]
      end
    end
    return highest
  end
  
  def get_affix_color(affixes)
    highest_rarity = :common
    highest_weight = 0
    
    for affix_name in affixes
      affix_data = $affix_pool[affix_name]
      next if affix_data.nil?
      
      current_weight = AFFIX_RARITY[affix_data[:rarity]][:weight] rescue 0
      if current_weight > highest_weight
        highest_weight = current_weight
        highest_rarity = affix_data[:rarity]
      end
    end
    
    return AFFIX_RARITY[highest_rarity][:color] rescue Color.new(255, 255, 255)
  end
  
  def get_rarity_color(rarity)
    return AFFIX_RARITY[rarity][:color] rescue Color.new(255, 255, 255)
  end
  
  def get_reward(affixes)
    rarity = get_highest_rarity(affixes)
    return Recycle_Config::REWARD_TABLE[rarity] || 1
  end
  
  def equipped?(affix_id)
    for actor in $game_party.actors
      return true if actor.armor1_id == affix_id
      return true if actor.armor2_id == affix_id
      return true if actor.armor3_id == affix_id
      return true if actor.armor4_id == affix_id
    end
    return false
  end
end

#==============================================================================
# ■ Window_Recycle_Action
#==============================================================================
class Window_Recycle_Action < Window_Selectable
  COMMANDS = ["分解此装备", "批量分解全部", "取消"]
  
  def initialize
    super(Recycle_Config::ACTION_X, Recycle_Config::ACTION_Y,
          Recycle_Config::ACTION_WIDTH, Recycle_Config::ACTION_HEIGHT)
    self.opacity = 0
    @item_max = COMMANDS.size
    @column_max = 1
    @index = 0
    self.contents = Bitmap.new(width - 32, @item_max * 32)
    refresh
  end
  
  def refresh
    if self.contents != nil && !self.contents.disposed?
      self.contents.clear
    else
      self.contents = Bitmap.new(width - 32, @item_max * 32)
    end
    
    for i in 0...COMMANDS.size
      x = 4
      y = i * 32
      self.contents.font.color = normal_color
      self.contents.draw_text(x, y, 240, 32, COMMANDS[i], 0)
    end
  end
  
  def current_command
    return COMMANDS[@index]
  end
  
  def current_index
    return @index
  end
end

#==============================================================================
# ■ Window_Recycle_Confirm
#==============================================================================
class Window_Recycle_Confirm < Window_Base
  def initialize
    super(160, 160, 320, 120)
    self.z = 1000
    self.opacity = 0
    @frame_sprite = Sprite.new
    @frame_sprite.bitmap = RPG::Cache.windowskin("Scene_Recycle_Confirm")
    @frame_sprite.x = self.x
    @frame_sprite.y = self.y
    @frame_sprite.z = self.z - 1
    @frame_sprite.visible = false
    @visible = false
    self.visible = false
    @affix_id = nil
    @reward = 0
    @name = ""
    refresh
  end
  
  def show(affix_id, name, reward)
    @affix_id = affix_id
    @name = name
    @reward = reward
    @visible = true
    self.visible = true
    @frame_sprite.visible = true
    refresh
  end
  
  def hide
    @visible = false
    self.visible = false
    @frame_sprite.visible = false
  end

  def dispose
    @frame_sprite.dispose if @frame_sprite != nil
    super
  end
  
  def refresh
    if self.contents != nil && !self.contents.disposed?
      self.contents.clear
    else
      self.contents = Bitmap.new(width - 32, height - 32)
    end
    
    if !@visible
      return
    end
    
    self.contents.font.color = Color.new(255, 255, 255)
    self.contents.draw_text(0, 0, 280, 28, "确定分解以下装备吗？", 1)
    
    self.contents.font.color = Color.new(255, 215, 0)
    self.contents.draw_text(0, 28, 280, 28, "「" + @name + "」", 1)
    
    self.contents.font.color = Color.new(255, 255, 255)
    self.contents.draw_text(0, 56, 280, 28, "→ 获得 " + @reward.to_s + " 魔晶石", 1)
  end
  
  def visible?
    return @visible
  end
  
  def affix_id
    return @affix_id
  end
end

#==============================================================================
# ■ Scene_Recycle
#==============================================================================
class Scene_Recycle
  def main
    @bg_sprite = Sprite.new
    @bg_sprite.bitmap = RPG::Cache.windowskin("Scene_Recycle")
    @bg_sprite.z = 0
    @title_window = Window_Recycle_Title.new
    @item_window = Window_Recycle_Item.new
    @info_window = Window_Recycle_Info.new
    @action_window = Window_Recycle_Action.new
    @confirm_window = Window_Recycle_Confirm.new
    
    @item_window.active = true
    @action_window.active = false
    
    Graphics.transition
    loop do
      Graphics.update
      Input.update
      update
      if $scene != self
        break
      end
    end
    Graphics.freeze
    
    @title_window.dispose
    @item_window.dispose
    @info_window.dispose
    @action_window.dispose
    @confirm_window.dispose
    @bg_sprite.dispose
  end
  
  def update
    if @confirm_window.visible?
      update_confirm
      return
    end
    
    @title_window.update
    @item_window.update
    @info_window.update
    @action_window.update
    
    update_info
    
    if @item_window.active
      update_item_input
    elsif @action_window.active
      update_action_input
    end
  end
  
  def update_info
    if @item_window.index >= 0 && @item_window.index < @item_window.data.size
      id = @item_window.data[@item_window.index]
      @info_window.refresh(id)
    else
      @info_window.refresh(nil)
    end
  end
  
  def update_item_input
    if Input.trigger?(Input::B)
      Audio.se_play("Audio/SE/" + Recycle_Config::CANCEL_SE, 80, 100)
      $scene = Scene_Map.new
      return
    end
    
    if Input.trigger?(Input::C)
      if @item_window.empty?
        Audio.se_play("Audio/SE/" + Recycle_Config::CANCEL_SE, 80, 100)
        return
      end
      
      affix_id = @item_window.current_item
      if affix_id.nil?
        return
      end
      
      if equipped?(affix_id)
        Audio.se_play("Audio/SE/" + Recycle_Config::CANCEL_SE, 80, 100)
        return
      end
      
      @item_window.active = false
      @action_window.active = true
      @action_window.index = 0
      return
    end
  end
  
  def update_action_input
    if Input.trigger?(Input::B)
      @action_window.active = false
      @item_window.active = true
      Audio.se_play("Audio/SE/" + Recycle_Config::CANCEL_SE, 80, 100)
      return
    end
    
    if Input.trigger?(Input::C)
      case @action_window.current_index
      when 0
        execute_single_recycle
      when 1
        execute_batch_recycle
      when 2
        @action_window.active = false
        @item_window.active = true
        Audio.se_play("Audio/SE/" + Recycle_Config::CANCEL_SE, 80, 100)
      end
    end
  end
  
  def execute_single_recycle
    affix_id = @item_window.current_item
    return if affix_id.nil?
    
    if equipped?(affix_id)
      Audio.se_play("Audio/SE/" + Recycle_Config::CANCEL_SE, 80, 100)
      @action_window.active = false
      @item_window.active = true
      return
    end
    
    affix_data = $game_system.get_affix_armor(affix_id)
    return if affix_data.nil?
    
    base_armor = $data_armors[affix_data[:base_id]]
    return if base_armor.nil?
    
    name = base_armor.name
    for affix_name in affix_data[:affixes]
      name += "·" + affix_name
    end
    
    reward = get_reward(affix_data[:affixes])
    
    @confirm_window.show(affix_id, name, reward)
    @action_window.active = false
    @item_window.active = false
  end
  
  def execute_batch_recycle
    recyclable = []
    $game_system.affix_armors.each do |affix_id, affix_data|
      next unless $game_party.armor_number(affix_id) > 0
      next if equipped?(affix_id)
      recyclable.push(affix_id)
    end
    
    if recyclable.empty?
      Audio.se_play("Audio/SE/" + Recycle_Config::CANCEL_SE, 80, 100)
      return
    end
    
    total_reward = 0
    for affix_id in recyclable
      affix_data = $game_system.get_affix_armor(affix_id)
      next if affix_data.nil?
      total_reward += get_reward(affix_data[:affixes])
    end
    
    name = "所有装备（共" + recyclable.size.to_s + "件）"
    
    @confirm_window.show(-1, name, total_reward)
    @action_window.active = false
    @item_window.active = false
  end
  
  def update_confirm
    if Input.trigger?(Input::B)
      Audio.se_play("Audio/SE/" + Recycle_Config::CANCEL_SE, 80, 100)
      @confirm_window.hide
      @action_window.active = true
      @item_window.active = false
      return
    end
    
    if Input.trigger?(Input::C)
      affix_id = @confirm_window.affix_id
      
      if affix_id == -1
        execute_batch_recycle_confirm
      else
        execute_single_recycle_confirm(affix_id)
      end
    end
  end
  
  def execute_single_recycle_confirm(affix_id)
    affix_data = $game_system.get_affix_armor(affix_id)
    if affix_data.nil?
      @confirm_window.hide
      @action_window.active = true
      @item_window.active = false
      return
    end
    
    reward = get_reward(affix_data[:affixes])
    
    $game_variables[Recycle_Config::MAGIC_STONE_VAR] += reward
    $game_system.lose_affix_armor(affix_id, 1)
    
    Audio.se_play("Audio/SE/" + Recycle_Config::RECYCLE_SE, 80, 100)
    
    @confirm_window.hide
    @item_window.refresh
    @title_window.update_stone
    @info_window.refresh(@item_window.current_item)
    
    @action_window.active = false
    @item_window.active = true
  end
  
  def execute_batch_recycle_confirm
    recyclable = []
    $game_system.affix_armors.each do |affix_id, affix_data|
      next unless $game_party.armor_number(affix_id) > 0
      next if equipped?(affix_id)
      recyclable.push(affix_id)
    end
    
    total_reward = 0
    for affix_id in recyclable
      affix_data = $game_system.get_affix_armor(affix_id)
      next if affix_data.nil?
      total_reward += get_reward(affix_data[:affixes])
    end
    
    $game_variables[Recycle_Config::MAGIC_STONE_VAR] += total_reward
    
    for affix_id in recyclable
      $game_system.lose_affix_armor(affix_id, 1)
    end
    
    Audio.se_play("Audio/SE/" + Recycle_Config::RECYCLE_SE, 80, 100)
    
    @confirm_window.hide
    @item_window.refresh
    @title_window.update_stone
    @info_window.refresh(nil)
    
    @action_window.active = false
    @item_window.active = true
  end
  
  def equipped?(affix_id)
    for actor in $game_party.actors
      return true if actor.armor1_id == affix_id
      return true if actor.armor2_id == affix_id
      return true if actor.armor3_id == affix_id
      return true if actor.armor4_id == affix_id
    end
    return false
  end
  
  def get_highest_rarity(affixes)
    highest = :common
    highest_weight = 0
    for affix_name in affixes
      data = $affix_pool[affix_name]
      next if data.nil?
      w = AFFIX_RARITY[data[:rarity]][:weight] rescue 0
      if w > highest_weight
        highest_weight = w
        highest = data[:rarity]
      end
    end
    return highest
  end
  
  def get_reward(affixes)
    rarity = get_highest_rarity(affixes)
    return Recycle_Config::REWARD_TABLE[rarity] || 1
  end
end
#==============================================================================
# ■ 使用示例
#==============================================================================

=begin

  【事件脚本中使用】
  
  打开回收界面：
    ◆脚本：$scene = Scene_Recycle.new

  查看当前魔晶石数量：
    ◆脚本：p $game_variables[200]

  直接增加魔晶石（调试用）：
    ◆脚本：$game_variables[200] += 10

=end

#==============================================================================
# ■ 结束
#==============================================================================
