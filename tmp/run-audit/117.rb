# ▽△▽ XRXS. 装備属性取得機構 ▽△▽ built 221114
# by 桜雅 在土

#==============================================================================
# --- XRXS. 装備属性取得機構 ---
#==============================================================================
class Game_Battler
  #--------------------------------------------------------------------------
  # ○ スキルの属性取得
  #--------------------------------------------------------------------------
  def skill_element_set(skill)
    return skill.nil? ? [] : skill.element_set
  end
  #--------------------------------------------------------------------------
  # ○ 全装備の属性取得
  #--------------------------------------------------------------------------
  def equip_element_set
    return self.element_set + self.guard_element_set
  end
  #--------------------------------------------------------------------------
  # ○ 全防具の属性取得
  #--------------------------------------------------------------------------
  def guard_element_set
    return []
  end
end
class Game_Actor < Game_Battler
  def guard_element_set
    set = []
    for id in self.armor_ids
      next if id.nil?
      armor = $data_armors[id]
      set += (armor != nil ? armor.guard_element_set : [])
    end
    return set
  end
  #--------------------------------------------------------------------------
  # ○ 武器 ID配列
  #--------------------------------------------------------------------------
  def weapon_ids
    @weapon_ids = [] if @weapon_ids == nil
    @weapon_ids[0] = @weapon_id
    return @weapon_ids
  end
  #--------------------------------------------------------------------------
  # ○ 防具 ID配列
  #--------------------------------------------------------------------------
  def armor_ids
    @armor_ids = [] if @armor_ids == nil
    @armor_ids[0] = @armor1_id
    @armor_ids[1] = @armor2_id
    @armor_ids[2] = @armor3_id
    @armor_ids[3] = @armor4_id
    @armor_ids[4] = @armor5_id
    @armor_ids[5] = @armor6_id
    return @armor_ids
  end
  #--------------------------------------------------------------------------
  # ○ 装備配列の取得
  #--------------------------------------------------------------------------
  def equipments
    equipments = []
    self.weapon_ids.each {|id| equipments.push($data_weapons[id])}
    self.armor_ids.each {|id| equipments.push($data_armors[id])}
    return equipments
  end
  #--------------------------------------------------------------------------
  # ○ 装備中？
  #--------------------------------------------------------------------------
  def equiping?(item)
    case item
    when RPG::Weapon
      return self.weapon_ids.include?(item.id)
    when RPG::Armor
      return self.armor_ids.include?(item.id)
    else
      return false
    end    
  end
  #--------------------------------------------------------------------------
  # ○特殊范围效果设定
  #--------------------------------------------------------------------------  
  def get_special_scope
      # 范围强制值
      set =  self.equip_element_set
      value = 
      XRXS.element_include?(set, XRXS19::AREA_EXTEND)     ? 2 :
      XRXS.element_include?(set, XRXS19::AREA_ACTOR)      ? 3 :
      XRXS.element_include?(set, XRXS19::AREA_ACTOR_ALL)  ? 4 :
      XRXS.element_include?(set, XRXS19::AREA_SELF)       ? 7 :
      XRXS.element_include?(set, XRXS19::AREA_WHOLE)      ? 8 :
      XRXS.element_include?(set, XRXS19::AREA_ENEMY_RAND) ? 9 :
      XRXS.element_include?(set, XRXS19::AREA_ACTOR_RAND) ? 10 :
      XRXS.element_include?(set, XRXS19::AREA_ALL_RAND)   ? 11 :
      1
      return value
    end  
  #--------------------------------------------------------------------------
  #--------------------------------------------------------------------------  
    def hits
      weapon = $data_weapons[@weapon_id]
      return weapon != nil ? weapon.hits : 0
    end
    def jumps
      weapon = $data_weapons[@weapon_id]
      return weapon != nil ? weapon.jumps : 0
    end
    def red
      weapon = $data_weapons[@weapon_id]
      return weapon != nil ? weapon.red : 0
    end
end


