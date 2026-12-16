#==========================================================
# ★ 物品获取提示系统（XP整合版）
#   基于Yana设计理念 + KKME词缀装备支持
#   适用：RMXP
#   显示方式：左下角，不重叠，向上推移
#==========================================================

#==============================================================================
# ■ 配置模块
#==============================================================================
module GetInfo
  #--------------------------------------------------------------------------
  # ● 开关控制（开启 = 禁用）
  #--------------------------------------------------------------------------
  DISABLE_SWITCH = 16           # 总开关：开启此开关禁用所有提示
  SWITCH_GOLD   = 16            # 开启此开关禁用金钱提示
  SWITCH_ITEM   = 16            # 开启此开关禁用物品提示
  SWITCH_WEAPON = 16            # 开启此开关禁用武器提示
  SWITCH_ARMOR  = 16            # 开启此开关禁用防具提示
  
  #--------------------------------------------------------------------------
  # ● 显示位置（左下角）
  #--------------------------------------------------------------------------
  X_OFFSET = 0
  Y_OFFSET = -160
  
  #--------------------------------------------------------------------------
  # ● 显示时间（帧数 1/60秒）
  #--------------------------------------------------------------------------
  FADE_IN_FRAMES  = 8
  DISPLAY_FRAMES  = 80
  FADE_OUT_FRAMES = 12
  
  #--------------------------------------------------------------------------
  # ● 弹窗间距
  #--------------------------------------------------------------------------
  ITEM_SPACING = 36
  
  #--------------------------------------------------------------------------
  # ● 背景颜色（图片加载失败时使用）
  #--------------------------------------------------------------------------
  BG_COLOR = Color.new(0, 10, 90, 200)
  
  #--------------------------------------------------------------------------
  # ● 文字颜色
  #--------------------------------------------------------------------------
  TEXT_COLOR = Color.new(255, 255, 255, 255)
  TITLE_COLOR = Color.new(255, 255, 200, 255)
  
  #--------------------------------------------------------------------------
  # ● 音效（放到 Audio/SE/ 目录）
  #--------------------------------------------------------------------------
  SE_GAIN = "006-System06"
  SE_LOSE = "005-System05"
  
  #--------------------------------------------------------------------------
  # ● 背景图片（放到 Graphics/Titles/ 目录，不需要可以留空）
  #--------------------------------------------------------------------------
  # 注意：原KKME脚本使用的是固定背景图，这里为了简洁，使用纯色背景
  # 如果想用图片，取消注释并放好图片
  # IMAGE_BG = "POPUP_BG"
  
  #--------------------------------------------------------------------------
  # ● 提示文字
  #--------------------------------------------------------------------------
  TEXT_GAIN_GOLD   = "获得金钱："
  TEXT_LOSE_GOLD   = "失去金钱："
  TEXT_GAIN_ITEM   = "获得物品："
  TEXT_LOSE_ITEM   = "失去物品："
  TEXT_GAIN_WEAPON = "获得武器："
  TEXT_LOSE_WEAPON = "失去武器："
  TEXT_GAIN_ARMOR  = "获得装备："
  TEXT_LOSE_ARMOR  = "失去装备："
  TEXT_GAIN_AFFIX  = "获得词缀装备："
  TEXT_LOSE_AFFIX  = "失去词缀装备："
  
  #--------------------------------------------------------------------------
  # ● 词缀分隔符
  #--------------------------------------------------------------------------
  AFFIX_SEPARATOR = "·"
end

#==============================================================================
# ■ 弹窗精灵类（左下角，不重叠）
#==============================================================================
class PopupSprite < Sprite
  attr_reader :finished
  attr_accessor :target_y        # 目标Y坐标（用于队列推移）
  attr_accessor :current_y       # 当前Y坐标
  
  def initialize(title, content, icon_name = nil, is_gain = true, color = nil)
    super()
    
    @finished = false
    @frame_count = 0
    @fade_in = GetInfo::FADE_IN_FRAMES
    @display = GetInfo::DISPLAY_FRAMES
    @fade_out = GetInfo::FADE_OUT_FRAMES
    @total_frames = @fade_in + @display + @fade_out
    
    # 设置z坐标，确保在最上层
    self.z = 9999
    
    # 创建弹窗内容
    create_popup(title, content, icon_name, is_gain, color)
    
    # 初始透明度
    self.opacity = 0
    @title_sprite.opacity = 0 if @title_sprite
    @content_sprite.opacity = 0 if @content_sprite
    @icon_sprite.opacity = 0 if @icon_sprite
    
    # 播放音效
    play_se(is_gain)
    
    # 设置初始Y坐标（从底部进入）
    @current_y = Graphics.height
    @target_y = Graphics.height + GetInfo::Y_OFFSET
    self.y = @current_y
  end
  
  #--------------------------------------------------------------------------
  # ● 创建弹窗
  #--------------------------------------------------------------------------
  def create_popup(title, content, icon_name, is_gain, color)
    # 计算所需宽度
    temp_bitmap = Bitmap.new(1, 1)
    temp_bitmap.font.size = 18
    
    title_width = temp_bitmap.text_size(title).width
    content_width = temp_bitmap.text_size(content).width
    icon_width = icon_name ? 28 : 0
    
    total_width = [title_width, content_width + icon_width].max + 40
    total_width = [total_width, 200].max
    total_width = [total_width, 480].min
    
    height = 52
    
    # 主背景
    self.bitmap = Bitmap.new(total_width, height)
    
    # 背景色（带圆角效果，简化版用矩形）
    self.bitmap.fill_rect(0, 0, total_width, height, Color.new(0, 0, 0, 200))
    self.bitmap.fill_rect(2, 2, total_width - 4, height - 4, Color.new(20, 20, 40, 220))
    
    # 左边框颜色（根据获得/失去）
    border_color = is_gain ? Color.new(255, 200, 50, 255) : Color.new(255, 80, 80, 255)
    self.bitmap.fill_rect(0, 0, 4, height, border_color)
    self.bitmap.fill_rect(2, height - 2, total_width - 4, 2, Color.new(255, 255, 255, 60))
    
    # 设置位置（左下角）
    self.x = 10 + GetInfo::X_OFFSET
    
    # 创建标题精灵
    @title_sprite = Sprite.new
    @title_sprite.bitmap = Bitmap.new(total_width - 20, 20)
    @title_sprite.bitmap.font.size = 16
    @title_sprite.bitmap.font.color = GetInfo::TITLE_COLOR
    @title_sprite.bitmap.draw_text(0, 0, total_width - 20, 20, title)
    @title_sprite.x = self.x + 10
    @title_sprite.z = 10000
    
    # 创建内容精灵（含图标）
    @content_sprite = Sprite.new
    @content_sprite.bitmap = Bitmap.new(total_width - 20, 24)
    @content_sprite.bitmap.font.size = 18
    @content_sprite.z = 10000
    
    text_x = 0
    
    # 加载小图标
    if icon_name
      begin
        small_icon = RPG::Cache.icon(icon_name)
        @content_sprite.bitmap.blt(0, 0, small_icon, Rect.new(0, 0, 24, 24), 255)
        small_icon.dispose
        text_x = 28
      rescue
        text_x = 0
      end
    end
    
    # 绘制内容文字
    if color
      @content_sprite.bitmap.font.color = color
    else
      @content_sprite.bitmap.font.color = GetInfo::TEXT_COLOR
    end
    @content_sprite.bitmap.draw_text(text_x, 0, total_width - 20 - text_x, 24, content)
    
    @content_sprite.x = self.x + 10
    @content_sprite.z = 10000
    
    # 保存高度供队列计算
    @height = height
  end
  
  #--------------------------------------------------------------------------
  # ● 播放音效
  #--------------------------------------------------------------------------
  def play_se(is_gain)
    se_name = is_gain ? GetInfo::SE_GAIN : GetInfo::SE_LOSE
    begin
      Audio.se_play("Audio/SE/" + se_name, 80, 100)
    rescue
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 更新
  #--------------------------------------------------------------------------
  def update
    @frame_count += 1
    
    # 平滑移动到目标Y
    if @current_y != @target_y
      diff = @target_y - @current_y
      if diff.abs < 1
        @current_y = @target_y
      else
        @current_y += diff * 0.15
      end
      self.y = @current_y
      @title_sprite.y = @current_y + 6 if @title_sprite
      @content_sprite.y = @current_y + 28 if @content_sprite
    end
    
    # 透明度动画
    if @frame_count <= @fade_in
      rate = @frame_count.to_f / @fade_in
      set_opacity(255 * rate)
    elsif @frame_count <= @fade_in + @display
      set_opacity(255)
    elsif @frame_count <= @total_frames
      rate = 1 - (@frame_count - @fade_in - @display).to_f / @fade_out
      set_opacity(255 * rate)
    else
      @finished = true
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 设置透明度
  #--------------------------------------------------------------------------
  def set_opacity(opacity)
    self.opacity = opacity
    @title_sprite.opacity = opacity if @title_sprite && !@title_sprite.disposed?
    @content_sprite.opacity = opacity if @content_sprite && !@content_sprite.disposed?
  end
  
  #--------------------------------------------------------------------------
  # ● 获取弹窗高度
  #--------------------------------------------------------------------------
  def height
    @height || 52
  end
  
  #--------------------------------------------------------------------------
  # ● 设置Y坐标（直接设置，用于队列推移）
  #--------------------------------------------------------------------------
  def y=(value)
    super
    if @title_sprite && !@title_sprite.disposed?
      @title_sprite.y = value + 6
    end
    if @content_sprite && !@content_sprite.disposed?
      @content_sprite.y = value + 28
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 释放
  #--------------------------------------------------------------------------
  def dispose
    @title_sprite.dispose if @title_sprite && !@title_sprite.disposed?
    @content_sprite.dispose if @content_sprite && !@content_sprite.disposed?
    super
  end
end

#==============================================================================
# ■ 弹窗管理器（支持队列，不重叠）
#==============================================================================
module PopupManager
  @sprites = []
  
  #--------------------------------------------------------------------------
  # ● 显示通用提示
  #--------------------------------------------------------------------------
  def self.show(title, content, icon_name = nil, is_gain = true, color = nil)
    return if $game_switches[GetInfo::DISABLE_SWITCH] == true
    
    # 创建新弹窗
    new_sprite = PopupSprite.new(title, content, icon_name, is_gain, color)
    
    # 计算新弹窗的位置
    base_y = Graphics.height - 80 + GetInfo::Y_OFFSET
    new_sprite.target_y = base_y
    
    # 检查已有弹窗，向上推移
    @sprites.each do |s|
      next if s.disposed? || s.finished
      # 将已有弹窗的目标Y向上移动
      s.target_y -= (new_sprite.height + 4)
    end
    
    @sprites << new_sprite
  end
  
  #--------------------------------------------------------------------------
  # ● 显示金钱
  #--------------------------------------------------------------------------
  def self.show_gold(amount)
    return if $game_switches[GetInfo::SWITCH_GOLD] == true
    if amount >= 0
      title = GetInfo::TEXT_GAIN_GOLD
    else
      title = GetInfo::TEXT_LOSE_GOLD
    end
    content = amount.abs.to_s + " " + $data_system.words.gold
    show(title, content, "SYSTEM_MONEY", amount >= 0)
  end
  
  #--------------------------------------------------------------------------
  # ● 显示物品
  #--------------------------------------------------------------------------
  def self.show_item(item, amount, is_gain)
    return if $game_switches[GetInfo::SWITCH_ITEM] == true
    return if item.nil?
    title = is_gain ? GetInfo::TEXT_GAIN_ITEM : GetInfo::TEXT_LOSE_ITEM
    content = item.name + " ×" + amount.abs.to_s
    show(title, content, item.icon_name, is_gain)
  end
  
  #--------------------------------------------------------------------------
  # ● 显示武器
  #--------------------------------------------------------------------------
  def self.show_weapon(weapon, amount, is_gain)
    return if $game_switches[GetInfo::SWITCH_WEAPON] == true
    return if weapon.nil?
    title = is_gain ? GetInfo::TEXT_GAIN_WEAPON : GetInfo::TEXT_LOSE_WEAPON
    content = weapon.name + " ×" + amount.abs.to_s
    show(title, content, weapon.icon_name, is_gain)
  end
  
  #--------------------------------------------------------------------------
  # ● 显示普通防具
  #--------------------------------------------------------------------------
  def self.show_armor(armor, amount, is_gain)
    return if $game_switches[GetInfo::SWITCH_ARMOR] == true
    return if armor.nil?
    title = is_gain ? GetInfo::TEXT_GAIN_ARMOR : GetInfo::TEXT_LOSE_ARMOR
    content = armor.name + " ×" + amount.abs.to_s
    show(title, content, armor.icon_name, is_gain)
  end
  
  #--------------------------------------------------------------------------
  # ● 显示词缀装备（从外部调用）
  #--------------------------------------------------------------------------
  def self.show_affix(title, content, icon_name, is_gain, color)
    show(title, content, icon_name, is_gain, color)
  end
  
  #--------------------------------------------------------------------------
  # ● 更新
  #--------------------------------------------------------------------------
  def self.update
    @sprites.each do |s|
      s.update unless s.disposed?
    end
    @sprites.reject! { |s| s.disposed? || s.finished }
    
    # 重新整理队列位置（当有弹窗消失时）
    rearrange_sprites
  end
  
  #--------------------------------------------------------------------------
  # ● 重新整理弹窗位置
  #--------------------------------------------------------------------------
  def self.rearrange_sprites
    active_sprites = @sprites.select { |s| !s.disposed? && !s.finished }
    return if active_sprites.empty?
    
    base_y = Graphics.height - 80 + GetInfo::Y_OFFSET
    
    # 从下往上排列
    active_sprites.reverse_each do |s|
      s.target_y = base_y
      base_y -= (s.height + 4)
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 清空
  #--------------------------------------------------------------------------
  def self.clear
    return if @sprites.nil?
    @sprites.each { |s| s.dispose unless s.disposed? }
    @sprites.clear
  end
end

#==============================================================================
# ■ 词缀装备显示模块
#==============================================================================
module AffixDisplay
  #--------------------------------------------------------------------------
  # ● 获取词缀稀有度颜色
  #--------------------------------------------------------------------------
  def get_affix_color(affixes)
    unless defined?(AFFIX_RARITY) && defined?($affix_pool)
      return Color.new(255, 255, 255)
    end
    
    highest_rarity = :common
    highest_weight = 0
    
    for affix_name in affixes
      affix_data = $affix_pool[affix_name] rescue nil
      next if affix_data.nil?
      
      current_weight = AFFIX_RARITY[affix_data[:rarity]][:weight] rescue 0
      if current_weight > highest_weight
        highest_weight = current_weight
        highest_rarity = affix_data[:rarity]
      end
    end
    
    return AFFIX_RARITY[highest_rarity][:color] rescue Color.new(255, 255, 255)
  end
  
  #--------------------------------------------------------------------------
  # ● 显示词缀装备提示
  #--------------------------------------------------------------------------
  def show_affix_message(affix_id, amount)
    return if $game_switches[GetInfo::DISABLE_SWITCH] == true
    
    affix_data = $game_system.get_affix_armor(affix_id)
    return if affix_data.nil?
    
    base_armor = $data_armors[affix_data[:base_id]]
    return if base_armor.nil?
    
    # 拼接名称
    display_name = base_armor.name
    affixes = affix_data[:affixes] || []
    for affix_name in affixes
      display_name += GetInfo::AFFIX_SEPARATOR + affix_name
    end
    
    affix_color = get_affix_color(affixes)
    is_gain = amount > 0
    title = is_gain ? GetInfo::TEXT_GAIN_AFFIX : GetInfo::TEXT_LOSE_AFFIX
    content = display_name + " ×" + amount.abs.to_s
    
    PopupManager.show_affix(title, content, base_armor.icon_name, is_gain, affix_color)
  end
end

#==============================================================================
# ■ Game_System（词缀装备提示扩展）
#==============================================================================
class Game_System
  include AffixDisplay
  
  alias_method :affix_gain_with_popup, :gain_affix_armor
  def gain_affix_armor(base_id, amount = 1)
    result = affix_gain_with_popup(base_id, amount)
    return result if $game_switches[GetInfo::DISABLE_SWITCH] == true
    
    if amount > 0
      if result.is_a?(Array)
        for id in result
          show_affix_message(id, 1)
        end
      else
        show_affix_message(result, amount)
      end
    end
    
    return result
  end
  
  alias_method :affix_lose_with_popup, :lose_affix_armor
  def lose_affix_armor(id, amount = 1)
    show_affix_message(id, -amount) unless $game_switches[GetInfo::DISABLE_SWITCH] == true
    return affix_lose_with_popup(id, amount)
  end
end

#==============================================================================
# ■ Interpreter（事件指令拦截）
#==============================================================================
class Interpreter
  include AffixDisplay
  
  #--------------------------------------------------------------------------
  # ● 增减金钱
  #--------------------------------------------------------------------------
  alias_method :popup_command_125, :command_125
  def command_125
    value = operate_value(@parameters[0], @parameters[1], @parameters[2])
    result = popup_command_125
    PopupManager.show_gold(value)
    return result
  end
  
  #--------------------------------------------------------------------------
  # ● 增减物品
  #--------------------------------------------------------------------------
  alias_method :popup_command_126, :command_126
  def command_126
    value = operate_value(@parameters[1], @parameters[2], @parameters[3])
    result = popup_command_126
    item_id = @parameters[0]
    item = $data_items[item_id]
    PopupManager.show_item(item, value, value >= 0)
    return result
  end
  
  #--------------------------------------------------------------------------
  # ● 增减武器
  #--------------------------------------------------------------------------
  alias_method :popup_command_127, :command_127
  def command_127
    value = operate_value(@parameters[1], @parameters[2], @parameters[3])
    result = popup_command_127
    weapon_id = @parameters[0]
    weapon = $data_weapons[weapon_id]
    PopupManager.show_weapon(weapon, value, value >= 0)
    return result
  end
  
  #--------------------------------------------------------------------------
  # ● 增减防具（支持词缀装备）
  #--------------------------------------------------------------------------
  alias_method :popup_command_128, :command_128
  def command_128
    armor_id = @parameters[0]
    
    # 安全判断：是否为词缀装备
    is_affix = false
    if $game_system.respond_to?(:is_affix_armor?)
      is_affix = $game_system.is_affix_armor?(armor_id)
    end
    
    # 如果是词缀装备，由词缀系统完全处理
    if is_affix
      value = operate_value(@parameters[1], @parameters[2], @parameters[3])
      if value >= 0
        $game_system.gain_affix_armor(armor_id, value) if $game_system.respond_to?(:gain_affix_armor)
      else
        $game_system.lose_affix_armor(armor_id, value.abs) if $game_system.respond_to?(:lose_affix_armor)
      end
      return true
    end
    
    # 普通防具使用原方法
    value = operate_value(@parameters[1], @parameters[2], @parameters[3])
    result = popup_command_128
    armor = $data_armors[armor_id]
    PopupManager.show_armor(armor, value, value >= 0)
    return result
  end
end

#==============================================================================
# ■ Scene_Map（更新循环）
#==============================================================================
class Scene_Map
  alias_method :popup_update, :update
  def update
    popup_update
    PopupManager.update
  end
  
  alias_method :popup_main, :main
  def main
    popup_main
    PopupManager.clear
  end
end

#==========================================================
# 脚本结束
#==========================================================