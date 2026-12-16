#==============================================================================
# ■ Window_EquipRight
#------------------------------------------------------------------------------
# 　装备画面、显示角色现在装备的物品的窗口。
#==============================================================================

class Window_EquipRight < Window_Selectable
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     actor : 角色
  #--------------------------------------------------------------------------
  def initialize(actor)
    super(272, 64, 368, 192)
    self.contents = Bitmap.new(width - 32, height - 32)
    @actor = actor
    refresh
    self.index = 0
  end
  
  #--------------------------------------------------------------------------
  # ● 获取物品
  #--------------------------------------------------------------------------
  def item
    return @data[self.index]
  end
  
  #--------------------------------------------------------------------------
  # ● 刷新（支持词缀装备）
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear
    @data = []
    
    # 1. 武器（暂时不支持词缀）
    @data.push($data_weapons[@actor.weapon_id])
    
    # 2-5. 四个防具位（支持词缀）
    @data.push(get_equip_item(@actor.armor1_id))
    @data.push(get_equip_item(@actor.armor2_id))
    @data.push(get_equip_item(@actor.armor3_id))
    @data.push(get_equip_item(@actor.armor4_id))
    
    @item_max = @data.size
    self.contents.font.color = system_color
    self.contents.draw_text(4, 32 * 0, 92, 32, $data_system.words.weapon)
    self.contents.draw_text(4, 32 * 1, 92, 32, $data_system.words.armor1)
    self.contents.draw_text(4, 32 * 2, 92, 32, $data_system.words.armor2)
    self.contents.draw_text(4, 32 * 3, 92, 32, $data_system.words.armor3)
    self.contents.draw_text(5, 32 * 4, 92, 32, $data_system.words.armor4)
    
    draw_item_name(@data[0], 92, 32 * 0)
    draw_item_name(@data[1], 92, 32 * 1)
    draw_item_name(@data[2], 92, 32 * 2)
    draw_item_name(@data[3], 92, 32 * 3)
    draw_item_name(@data[4], 92, 32 * 4)
  end
  
  #--------------------------------------------------------------------------
  # ● 获取装备对象（支持词缀装备）
  #     equip_id : 装备 ID（可能是动态 ID）
  #--------------------------------------------------------------------------
  def get_equip_item(equip_id)
    return nil if equip_id.nil? or equip_id == 0
    
    # 如果是词缀装备
    if $game_system.is_affix_armor?(equip_id)
      data = $game_system.get_affix_armor(equip_id)
      return nil if data.nil?
      base_armor = $data_armors[data[:base_id]]
      return nil if base_armor.nil?
      
      # 创建副本，设置词缀数据
      affix_item = base_armor.dup
      affix_item.id = equip_id
      affix_item.name = get_affix_display_name(data)
      affix_item.affix_data = data
      return affix_item
    end
    
    # 普通装备
    return $data_armors[equip_id]
  end
  
  #--------------------------------------------------------------------------
  # ● 刷新帮助文本
  #--------------------------------------------------------------------------
  def update_help
    @help_window.set_text(self.item == nil ? "" : self.item.description)
  end
end