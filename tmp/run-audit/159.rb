#============================================================================== 
# 本脚本来自www.66RPG.com，使用和转载请保留此信息 
#============================================================================== 
#============================================================================== 
# ■ Harts_Window_ItemTitle 
#------------------------------------------------------------------------------ 
# 　アイテム画面で、タイトルを表示するウィンドウ。 
#============================================================================== 
class Harts_Window_ItemTitle < Window_Base 
  def initialize 
    super(0, 0, 160, 64) 
    self.contents = Bitmap.new(width - 32, height - 32) 
    self.contents.clear 
    self.contents.font.color = normal_color 
    self.contents.draw_text(4, 0, 120, 32, $data_system.words.item, 1) 
  end 
end 

#============================================================================== 
# ■ Harts_Window_ItemCommand 
#------------------------------------------------------------------------------ 
# 　アイテムの種別選択を行うウィンドウです。 
#============================================================================== 
class Harts_Window_ItemCommand < Window_Selectable 
  def initialize 
    super(0, 64, 160, 225) 
    self.contents = Bitmap.new(width - 32, height - 32) 
    @item_max = 6 
    @commands = ["药物", "食物", "战斗道具", "装备", "材料", "剧情道具"] 
    refresh 
    self.index = 0 
  end 
  
  def refresh 
    self.contents.clear 
    for i in 0...@item_max 
      draw_item(i, normal_color) 
    end 
  end 
  
  def draw_item(index, color) 
    self.contents.font.color = color 
    y = index * 32 
    self.contents.draw_text(4, y, 128, 32, @commands[index]) 
  end 
  
  def update_help 
    case self.index 
    when 0 
      @text = @commands[0] 
    when 1 
      @text = @commands[1] 
    when 2 
      @text = @commands[2] 
    when 3 
      @text = @commands[3] 
    when 4 
      @text = @commands[4] 
    when 5 
      @text = @commands[5] 
    end 
    @help_window.set_text(@text) 
  end 
end 

#============================================================================== 
# ■ Window_Item（词缀装备兼容版） 
#------------------------------------------------------------------------------ 
# 　アイテム画面で、所持アイテムの一覧を表示するウィンドウです。 
#============================================================================== 
class Harts_Window_ItemList < Window_Selectable 
  #-------------------------------------------------------------------------- 
  # ● オブジェクト初期化 
  #-------------------------------------------------------------------------- 
  def initialize 
    super(160, 0, 480, 416) 
    refresh 
    self.index = 0 
  end 
  
  #-------------------------------------------------------------------------- 
  # ● アイテムの取得 
  #-------------------------------------------------------------------------- 
  def item 
    return @data[self.index] 
  end 
  
  #-------------------------------------------------------------------------- 
  # ● リフレッシュ 
  #-------------------------------------------------------------------------- 
  def refresh 
    if self.contents != nil 
      self.contents.dispose 
      self.contents = nil 
    end 
    @data = [] 
  end 
  
  #-------------------------------------------------------------------------- 
  # ● アイテム一覧設定（支持词缀装备） 
  # command : 選択中のコマンド 
  #-------------------------------------------------------------------------- 
  def set_item(command) 
    refresh 
    case command 
    when 0 #药品【分散度0】
      for i in 1...$data_items.size 
        if ($data_items[i].variance == 0 or $data_items[i].occasion == 2) and $game_party.item_number(i) > 0 
          @data.push($data_items[i]) 
        end 
      end 
    when 1 #食物【分散度1】
      for i in 1...$data_items.size 
        if ($data_items[i].variance == 1 or $data_items[i].occasion == 2) and $game_party.item_number(i) > 0 
          @data.push($data_items[i]) 
        end 
      end 
    when 2 #战斗道具【分散度15】
      for i in 1...$data_items.size 
        if ($data_items[i].variance == 15 and $game_party.item_number(i) > 0) 
          @data.push($data_items[i]) 
        end 
      end 
    when 3 #装备（武器 + 普通防具 + 词缀防具）
      # 1. 武器
      for i in 1...$data_weapons.size 
        if $game_party.weapon_number(i) > 0
          @data.push($data_weapons[i]) 
        end
      end
  
      # 2. 普通防具（排除词缀母本）
      for i in 1...$data_armors.size
        if $game_party.armor_number(i) > 0
          unless RANDOM_ARMOR_BASES.include?(i)
            @data.push($data_armors[i])
          end
        end
      end
  
      # 3. 词缀装备
      affix_list = $game_system.get_all_affix_armors
      for affix_data in affix_list
        next unless $game_party.armor_number(affix_data[:id]) > 0
        base_armor = $data_armors[affix_data[:base_id]]
        next if base_armor.nil?
        
        affix_item = base_armor.dup
        affix_item.id = affix_data[:id]
        affix_item.name = get_affix_display_name(affix_data)
        affix_item.affix_data = affix_data
        @data.push(affix_item)
      end
      
    when 4 #材料【分散度3】
      for i in 1...$data_items.size 
        if $data_items[i].variance == 3 and $game_party.item_number(i) > 0 
          @data.push($data_items[i]) 
        end 
      end 
    when 5 #道具【分散度4】
      for i in 1...$data_items.size 
        if $data_items[i].variance == 4 and $game_party.item_number(i) > 0 
          @data.push($data_items[i]) 
        end 
      end 
    end 
    
    # 項目数が 0 でなければビットマップを作成し、全項目を描画 
    @item_max = @data.size 
    if @item_max > 0 
      self.contents = Bitmap.new(width - 32, row_max * 32) 
      self.contents.clear 
      for i in 0...@item_max 
        draw_item(i) 
      end 
    end 
  end 
  
  #-------------------------------------------------------------------------- 
  # ● 種類別アイテム数の取得 
  #-------------------------------------------------------------------------- 
  def item_number 
    return @item_max 
  end 
  
  #-------------------------------------------------------------------------- 
  # ● 項目の描画（支持词缀装备颜色） 
  # index : 項目番号 
  #-------------------------------------------------------------------------- 
  def draw_item(index) 
    item = @data[index] 
    case item 
    when RPG::Item 
      number = $game_party.item_number(item.id) 
    when RPG::Weapon 
      number = $game_party.weapon_number(item.id) 
    when RPG::Armor 
      number = $game_party.armor_number(item.id) 
    end 
    
    # 判断是否为词缀装备
    is_affix = item.is_a?(RPG::Armor) && item.respond_to?(:affix_data) && !item.affix_data.nil?
    
    # === 绘制图标 ===
    x = 4 
    y = index * 32 
    bitmap = RPG::Cache.icon(item.icon_name) 
    
    # === 确定颜色 ===
    if is_affix
      self.contents.font.color = get_affix_color(item.affix_data[:affixes])
    elsif item.is_a?(RPG::Item) and $game_party.item_can_use?(item.id) 
      self.contents.font.color = normal_color 
    else 
      self.contents.font.color = disabled_color 
    end 
    
    opacity = self.contents.font.color == normal_color ? 255 : 128 
    self.contents.blt(x, y + 4, bitmap, Rect.new(0, 0, 24, 24), opacity) 
    self.contents.draw_text(x + 28, y, 212, 32, item.name, 0) 
    
    # === 绘制数量 ===
    self.contents.font.color = normal_color
    self.contents.draw_text(x + 400, y, 16, 32, ":", 1) 
    self.contents.draw_text(x + 416, y, 24, 32, number.to_s, 2) 
  end 
  
  #-------------------------------------------------------------------------- 
  # ● ヘルプテキスト更新 
  #-------------------------------------------------------------------------- 
  def update_help 
    @help_window.set_text(self.item == nil ? "" : self.item.description) 
  end 
end 

#============================================================================== 
# ■ Harts_Scene_Item 
#------------------------------------------------------------------------------ 
# 　アイテム画面の処理を行うクラスです。再定義 
#============================================================================== 
class Scene_Item 
  #-------------------------------------------------------------------------- 
  # ● メイン処理 
  #-------------------------------------------------------------------------- 
  def main 
    @bg_sprite = BG_Sprite.new(["Scene_Item"])
    @bg_sprite.z = TouhouMenuLayers::BACKGROUND
    # タイトルウィンドウを作成 
    @itemtitle_window = Harts_Window_ItemTitle.new 
    #コマンドウィンドウを作成 
    @itemcommand_window = Harts_Window_ItemCommand.new 
    @command_index = @itemcommand_window.index 
    #アイテムウィンドウを作成 
    @itemlist_window = Harts_Window_ItemList.new 
    @itemlist_window.active = false 
    #ヘルプウィンドウを作成 
    @help_window = Window_Help.new 
    @help_window.x = 0 
    @help_window.y = 416 
    # ヘルプウィンドウを関連付け 
    @itemcommand_window.help_window = @help_window 
    @itemlist_window.help_window = @help_window 
    # ターゲットウィンドウを作成 (不可視?非アクティブに設定) 
    @target_window = Window_Target.new
    TouhouMenuLayers.set_windows([@itemtitle_window, @itemcommand_window,
      @itemlist_window, @help_window])
    TouhouMenuLayers.set_target(@target_window) 
    @target_window.visible = false 
    @target_window.active = false 
    # アイテムウィンドウ内容表示 
    @itemlist_window.set_item(@command_index) 
    # トランジション実行 
    Graphics.transition 
    # メインループ 
    loop do 
      Graphics.update 
      Input.update 
      update 
      if $scene != self 
        break 
      end 
    end 
    Graphics.freeze 
    @itemtitle_window.dispose 
    @itemcommand_window.dispose 
    @itemlist_window.dispose 
    @help_window.dispose 
    @bg_sprite.dispose
    @target_window.dispose 
  end 
  
  #-------------------------------------------------------------------------- 
  # ● フレーム更新 
  #-------------------------------------------------------------------------- 
  def update 
    @itemtitle_window.update 
    @itemcommand_window.update 
    @itemlist_window.update 
    @help_window.update 
    @target_window.update 
    if @command_index != @itemcommand_window.index 
      @command_index = @itemcommand_window.index 
      @itemlist_window.set_item(@command_index) 
    end 
    if @itemcommand_window.active 
      update_itemcommand 
      return 
    end 
    if @itemlist_window.active 
      update_itemlist 
      return 
    end 
    if @target_window.active 
      update_target 
      return 
    end 
  end 
  
  #-------------------------------------------------------------------------- 
  # ● フレーム更新 (コマンドウィンドウがアクティブの場合) 
  #-------------------------------------------------------------------------- 
  def update_itemcommand 
    if Input.trigger?(Input::B) 
      $game_system.se_play($data_system.cancel_se) 
      $scene = Scene_Menu.new
      return 
    end 
    if Input.trigger?(Input::C) 
      if @itemlist_window.item_number == 0 
        $game_system.se_play($data_system.buzzer_se) 
        return 
      end 
      $game_system.se_play($data_system.decision_se) 
      @itemcommand_window.active = false 
      @itemlist_window.active = true 
      @itemlist_window.index = 0 
      return 
    end 
  end 
  
  #-------------------------------------------------------------------------- 
  # ● フレーム更新 (アイテムウィンドウがアクティブの場合) 
  #-------------------------------------------------------------------------- 
  def update_itemlist 
    if Input.trigger?(Input::B) 
      $game_system.se_play($data_system.cancel_se) 
      @itemcommand_window.active = true 
      @itemlist_window.active = false 
      @itemlist_window.index = 0 
      @itemcommand_window.index = @command_index 
      return 
    end 
    if Input.trigger?(Input::C) 
      @item = @itemlist_window.item 
      unless @item.is_a?(RPG::Item) 
        $game_system.se_play($data_system.buzzer_se) 
        return 
      end 
      unless $game_party.item_can_use?(@item.id) 
        $game_system.se_play($data_system.buzzer_se) 
        return 
      end 
      $game_system.se_play($data_system.decision_se) 
      if @item.scope >= 3 
        @itemlist_window.active = false 
        @target_window.x = 304 
        @target_window.visible = true 
        @target_window.active = true 
        if @item.scope == 4 || @item.scope == 6 
          @target_window.index = -1 
        else 
          @target_window.index = 0 
        end 
      else 
        if @item.common_event_id > 0 
          $game_temp.common_event_id = @item.common_event_id 
          $game_system.se_play(@item.menu_se) 
          if @item.consumable 
            $game_party.lose_item(@item.id, 1) 
            @itemlist_window.draw_item(@itemlist_window.index) 
          end 
          $scene = Scene_Map.new 
          return 
        end 
      end 
      return 
    end 
  end 
  
  #-------------------------------------------------------------------------- 
  # ● フレーム更新 (ターゲットウィンドウがアクティブの場合) 
  #-------------------------------------------------------------------------- 
  def update_target 
    if Input.trigger?(Input::B) 
      $game_system.se_play($data_system.cancel_se) 
      unless $game_party.item_can_use?(@item.id) 
        @itemlist_window.refresh 
      end 
      @itemlist_window.active = true 
      @target_window.visible = false 
      @target_window.active = false 
      @itemlist_window.set_item(@command_index) 
      return 
    end 
    if Input.trigger?(Input::C) 
      if $game_party.item_number(@item.id) == 0 
        $game_system.se_play($data_system.buzzer_se) 
        return 
      end 
      if @target_window.index == -1 
        used = false 
        for i in $game_party.actors 
          used |= i.item_effect(@item) 
        end 
      end 
      if @target_window.index >= 0 
        target = $game_party.actors[@target_window.index] 
        used = target.item_effect(@item) 
      end 
      if used 
        $game_system.se_play(@item.menu_se) 
        if @item.consumable 
          $game_party.lose_item(@item.id, 1) 
          @itemlist_window.draw_item(@itemlist_window.index) 
          @itemlist_window.set_item(@command_index) 
        end 
        @target_window.refresh 
        if $game_party.all_dead? 
          $scene = Scene_Gameover.new 
          return 
        end 
        if @item.common_event_id > 0 
          $game_temp.common_event_id = @item.common_event_id 
          $scene = Scene_Map.new 
          return 
        end 
      end 
      unless used 
        $game_system.se_play($data_system.buzzer_se) 
      end 
      return 
    end 
  end 
end 
#============================================================================== 
# 本脚本来自www.66RPG.com，使用和转载请保留此信息 
#==============================================================================