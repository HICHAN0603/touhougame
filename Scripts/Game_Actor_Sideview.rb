#==============================================================================
# ■ Game_Actor
#------------------------------------------------------------------------------
# 　处理角色的类。本类在 Game_Actors 类 ($game_actors)
# 的内部使用、Game_Party 类请参考 ($game_party) 。
#==============================================================================

class Game_Actor < Game_Battler
  #--------------------------------------------------------------------------
  # ● 定义实例变量
  #--------------------------------------------------------------------------
  attr_reader   :name                     # 名称
  attr_reader   :character_name           # 角色 文件名
  attr_reader   :character_hue            # 角色 色相
  attr_reader   :class_id                 # 职业 ID
  attr_reader   :weapon_id                # 武器 ID
  attr_reader   :armor1_id                # 盾 ID
  attr_reader   :armor2_id                # 头防具 ID
  attr_reader   :armor3_id                # 身体体防具 ID
  attr_reader   :armor4_id                # 装饰品 ID
  attr_reader   :level                    # 等级
  attr_reader   :exp                      # EXP
  attr_reader   :skills                   # 特技
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     actor_id : 角色 ID
  #--------------------------------------------------------------------------
  def initialize(actor_id)
    super()
    setup(actor_id)
  end
  #--------------------------------------------------------------------------
  # ● 设置
  #     actor_id : 角色 ID
  #--------------------------------------------------------------------------
  def setup(actor_id)
    actor = $data_actors[actor_id]
    @actor_id = actor_id
    @name = actor.name
    @character_name = actor.character_name
    @character_hue = actor.character_hue
    @battler_name = actor.battler_name
    @battler_hue = actor.battler_hue
    @class_id = actor.class_id
    @weapon_id = actor.weapon_id
    @armor1_id = actor.armor1_id
    @armor2_id = actor.armor2_id
    @armor3_id = actor.armor3_id
    @armor4_id = actor.armor4_id
    @level = actor.initial_level
    @exp_list = Array.new(101)
    make_exp_list
    @exp = @exp_list[@level]
    @skills = []
    @hp = maxhp
    @sp = maxsp
    @states = []
    @states_turn = {}
    @maxhp_plus = 0
    @maxsp_plus = 0
    @str_plus = 0
    @dex_plus = 0
    @agi_plus = 0
    @int_plus = 0
    # 学会特技
    for i in 1..@level
      for j in $data_classes[@class_id].learnings
        if j.level == i
          learn_skill(j.skill_id)
        end
      end
    end
    # 刷新自动状态
    update_auto_state(nil, $data_armors[@armor1_id])
    update_auto_state(nil, $data_armors[@armor2_id])
    update_auto_state(nil, $data_armors[@armor3_id])
    update_auto_state(nil, $data_armors[@armor4_id])
  end
  #--------------------------------------------------------------------------
  # ● 获取角色 ID 
  #--------------------------------------------------------------------------
  def id
    return @actor_id
  end
  #--------------------------------------------------------------------------
  # ● 获取索引
  #--------------------------------------------------------------------------
  def index
    return $game_party.actors.index(self)
  end
  #--------------------------------------------------------------------------
  # ● 计算 EXP
  #--------------------------------------------------------------------------
  def make_exp_list
    actor = $data_actors[@actor_id]
    @exp_list[1] = 0
    pow_i = 2.4 + actor.exp_inflation / 100.0
    for i in 2..100
      if i > actor.final_level
        @exp_list[i] = 0
      else
        n = actor.exp_basis * ((i + 3) ** pow_i) / (5 ** pow_i)
        @exp_list[i] = @exp_list[i-1] + Integer(n)
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● 取得属性修正值
  #     element_id : 属性 ID
  #--------------------------------------------------------------------------
  def element_rate(element_id)
    # 获取对应属性有效度的数值
    table = [0,200,150,100,50,0,-100]
    result = table[$data_classes[@class_id].element_ranks[element_id]]
         # ★状态为35号状态时，角色的炎属性有效度变成A。
   for i in @states
     if $data_states[i].id==125 and element_id==14
       result = table[1]
     end
   end
    # 防具能防御本属性的情况下效果减半
    for i in [@armor1_id, @armor2_id, @armor3_id, @armor4_id]
      armor = $data_armors[i]
      if armor != nil and armor.guard_element_set.include?(element_id)
        result /= 2
      end
    end
    # 状态能防御本属性的情况下效果减半
    for i in @states
      if $data_states[i].guard_element_set.include?(element_id)
        result /= 2
      end
    end
    # 过程结束
    return result
  end
  #--------------------------------------------------------------------------
  # ● 获取属性有效度
  #--------------------------------------------------------------------------
  def state_ranks
    return $data_classes[@class_id].state_ranks
  end
  #--------------------------------------------------------------------------
  # ● 判定防御属性
  #     state_id : 属性 ID
  #--------------------------------------------------------------------------
  def state_guard?(state_id)
    for i in [@armor1_id, @armor2_id, @armor3_id, @armor4_id]
      armor = $data_armors[i]
      if armor != nil
        if armor.guard_state_set.include?(state_id)
          return true
        end
      end
    end
    return false
  end
  #--------------------------------------------------------------------------
  # ● 获取普通攻击属性
  #--------------------------------------------------------------------------
  def element_set
    weapon = $data_weapons[@weapon_id]
    return weapon != nil ? weapon.element_set : []
  end
  #--------------------------------------------------------------------------
  # ● 获取普通攻击状态变化 (+)
  #--------------------------------------------------------------------------
  def plus_state_set
    weapon = $data_weapons[@weapon_id]
    return weapon != nil ? weapon.plus_state_set : []
  end
  #--------------------------------------------------------------------------
  # ● 获取普通攻击状态变化 (-)
  #--------------------------------------------------------------------------
  def minus_state_set
    weapon = $data_weapons[@weapon_id]
    return weapon != nil ? weapon.minus_state_set : []
  end
  #--------------------------------------------------------------------------
  # ● 获取 MaxHP
  #--------------------------------------------------------------------------
  def maxhp
    n = [[base_maxhp + @maxhp_plus, 1].max, 9999].min
    for i in @states
      # b选项：与其他能力一致，按状态计数放大增减幅度。
      maxhp_rate = $data_states[i].maxhp_rate
      if $data_states[i].options.include?("b")
        multiplier = @states_turn[i].to_i + 1
        if multiplier > 0
          maxhp_rate = 100 + (maxhp_rate - 100) * multiplier
        end
      end
      n *= maxhp_rate / 100.0
    end
    n = [[Integer(n), 1].max, 9999].min
    return n
  end
  #--------------------------------------------------------------------------
  # ● 获取基本 MaxHP
  #--------------------------------------------------------------------------
  def base_maxhp
    return $data_actors[@actor_id].parameters[0, @level]
  end
  #--------------------------------------------------------------------------
  # ● 获取基本 MaxSP
  #--------------------------------------------------------------------------
  def base_maxsp
    return $data_actors[@actor_id].parameters[1, @level]
  end
  #============================================================================
  # ■ 词缀装备属性读取（支持动态 ID）
  #============================================================================
  
  #--------------------------------------------------------------------------
  # ● 获取防具属性（支持词缀装备）
  #--------------------------------------------------------------------------
  def get_armor_attribute(armor_id, attribute)
    return 0 if armor_id.nil? or armor_id == 0
    
    # 如果是词缀装备
    if $game_system.is_affix_armor?(armor_id)
      data = $game_system.get_affix_armor(armor_id)
      return 0 if data.nil?
      base_armor = $data_armors[data[:base_id]]
      return base_armor.nil? ? 0 : base_armor.send(attribute)
    end
    
    # 如果是普通装备
    armor = $data_armors[armor_id]
    return armor.nil? ? 0 : armor.send(attribute)
  end
  
  #--------------------------------------------------------------------------
  # ● 获取武器属性（支持词缀装备）
  #--------------------------------------------------------------------------
  def get_weapon_attribute(weapon_id, attribute)
    return 0 if weapon_id.nil? or weapon_id == 0
     #p "get_armor_attribute called: armor_id=#{armor_id}, attribute=#{attribute}"
    weapon = $data_weapons[weapon_id]
    return weapon.nil? ? 0 : weapon.send(attribute)
  end
  
  #--------------------------------------------------------------------------
  # ● 获取基本攻击力
  #--------------------------------------------------------------------------
  def base_atk
    return get_weapon_attribute(@weapon_id, :atk)
  end
  
  #--------------------------------------------------------------------------
  # ● 获取基本物理防御
  #--------------------------------------------------------------------------
  def base_pdef
    result = get_weapon_attribute(@weapon_id, :pdef)
    result += get_armor_attribute(@armor1_id, :pdef)
    result += get_armor_attribute(@armor2_id, :pdef)
    result += get_armor_attribute(@armor3_id, :pdef)
    result += get_armor_attribute(@armor4_id, :pdef)
    return result
  end
  
  #--------------------------------------------------------------------------
  # ● 获取基本魔法防御
  #--------------------------------------------------------------------------
  def base_mdef
    result = get_weapon_attribute(@weapon_id, :mdef)
    result += get_armor_attribute(@armor1_id, :mdef)
    result += get_armor_attribute(@armor2_id, :mdef)
    result += get_armor_attribute(@armor3_id, :mdef)
    result += get_armor_attribute(@armor4_id, :mdef)
    return result
  end
  
  #--------------------------------------------------------------------------
  # ● 获取基本回避修正
  #--------------------------------------------------------------------------
  def base_eva
    result = 0
    result += get_armor_attribute(@armor1_id, :eva)
    result += get_armor_attribute(@armor2_id, :eva)
    result += get_armor_attribute(@armor3_id, :eva)
    result += get_armor_attribute(@armor4_id, :eva)
    return result
  end
  
  #--------------------------------------------------------------------------
  # ● 获取基本力量
  #--------------------------------------------------------------------------
  def base_str
    n = $data_actors[@actor_id].parameters[2, @level]
    n += get_weapon_attribute(@weapon_id, :str_plus)
    n += get_armor_attribute(@armor1_id, :str_plus)
    n += get_armor_attribute(@armor2_id, :str_plus)
    n += get_armor_attribute(@armor3_id, :str_plus)
    n += get_armor_attribute(@armor4_id, :str_plus)
    return [[n, 1].max, 999].min
  end
  
  #--------------------------------------------------------------------------
  # ● 获取基本灵巧
  #--------------------------------------------------------------------------
  def base_dex
    n = $data_actors[@actor_id].parameters[3, @level]
    n += get_weapon_attribute(@weapon_id, :dex_plus)
    n += get_armor_attribute(@armor1_id, :dex_plus)
    n += get_armor_attribute(@armor2_id, :dex_plus)
    n += get_armor_attribute(@armor3_id, :dex_plus)
    n += get_armor_attribute(@armor4_id, :dex_plus)
    return [[n, 1].max, 999].min
  end
  
  #--------------------------------------------------------------------------
  # ● 获取基本速度
  #--------------------------------------------------------------------------
  def base_agi
    n = $data_actors[@actor_id].parameters[4, @level]
    n += get_weapon_attribute(@weapon_id, :agi_plus)
    n += get_armor_attribute(@armor1_id, :agi_plus)
    n += get_armor_attribute(@armor2_id, :agi_plus)
    n += get_armor_attribute(@armor3_id, :agi_plus)
    n += get_armor_attribute(@armor4_id, :agi_plus)
    return [[n, 1].max, 999].min
  end
  
  #--------------------------------------------------------------------------
  # ● 获取基本魔力
  #--------------------------------------------------------------------------
  def base_int
    n = $data_actors[@actor_id].parameters[5, @level]
    n += get_weapon_attribute(@weapon_id, :int_plus)
    n += get_armor_attribute(@armor1_id, :int_plus)
    n += get_armor_attribute(@armor2_id, :int_plus)
    n += get_armor_attribute(@armor3_id, :int_plus)
    n += get_armor_attribute(@armor4_id, :int_plus)
    return [[n, 1].max, 999].min
  end
  #--------------------------------------------------------------------------
  # ● 普通攻击 获取攻击方动画 ID
  #--------------------------------------------------------------------------
  def animation1_id
    weapon = $data_weapons[@weapon_id]
    return weapon != nil ? weapon.animation1_id : 0
  end
  #--------------------------------------------------------------------------
  # ● 普通攻击 获取对像方动画 ID
  #--------------------------------------------------------------------------
  def animation2_id
    weapon = $data_weapons[@weapon_id]
    return weapon != nil ? weapon.animation2_id : 0
  end
  #--------------------------------------------------------------------------
  # ● 获取类名
  #--------------------------------------------------------------------------
  def class_name
    return $data_classes[@class_id].name
  end
  #--------------------------------------------------------------------------
  # ● 获取 EXP 字符串
  #--------------------------------------------------------------------------
  def exp_s
    return @exp_list[@level+1] > 0 ? @exp.to_s : "-------"
  end
  #--------------------------------------------------------------------------
  # ● 获取下一等级的 EXP 字符串
  #--------------------------------------------------------------------------
  def next_exp_s
    return @exp_list[@level+1] > 0 ? @exp_list[@level+1].to_s : "-------"
  end
  #--------------------------------------------------------------------------
  # ● 获取离下一等级还需的 EXP 字符串
  #--------------------------------------------------------------------------
  def next_rest_exp_s
    return @exp_list[@level+1] > 0 ?
      (@exp_list[@level+1] - @exp).to_s : "-------"
  end
  #--------------------------------------------------------------------------
  # ● 更新自动状态
  #     old_armor : 卸下防具
  #     new_armor : 装备防具
  #--------------------------------------------------------------------------
  def update_auto_state(old_armor, new_armor)
    # 强制解除卸下防具的自动状态
    if old_armor != nil and old_armor.auto_state_id != 0
      remove_state(old_armor.auto_state_id, true)
    end
    # 强制附加装备防具的自动状态
    if new_armor != nil and new_armor.auto_state_id != 0
      add_state(new_armor.auto_state_id, true)
    end
  end
  #--------------------------------------------------------------------------
  # ● 装备固定判定
  #     equip_type : 装备类型
  #--------------------------------------------------------------------------
  def equip_fix?(equip_type)
    case equip_type
    when 0  # 武器
      return $data_actors[@actor_id].weapon_fix
    when 1  # 盾
      return $data_actors[@actor_id].armor1_fix
    when 2  # 头
      return $data_actors[@actor_id].armor2_fix
    when 3  # 身体
      return $data_actors[@actor_id].armor3_fix
    when 4  # 装饰品
      return $data_actors[@actor_id].armor4_fix
    end
    return false
  end
  #--------------------------------------------------------------------------
  # ● 变更装备
  #     equip_type : 装备类型
  #     id    : 武器 or 防具 ID  (0 为解除装备)
  #--------------------------------------------------------------------------
  def equip(equip_type, id)
    case equip_type
    when 0  # 武器
      if id == 0 or $game_party.weapon_number(id) > 0
        $game_party.gain_weapon(@weapon_id, 1)
        @weapon_id = id
        $game_party.lose_weapon(id, 1)
      end
    when 1  # 盾
      if id == 0 or $game_party.armor_number(id) > 0
        update_auto_state($data_armors[@armor1_id], $data_armors[id])
        $game_party.gain_armor(@armor1_id, 1)
        @armor1_id = id
        $game_party.lose_armor(id, 1)
      end
    when 2  # 头
      if id == 0 or $game_party.armor_number(id) > 0
        update_auto_state($data_armors[@armor2_id], $data_armors[id])
        $game_party.gain_armor(@armor2_id, 1)
        @armor2_id = id
        $game_party.lose_armor(id, 1)
      end
    when 3  # 身体
      if id == 0 or $game_party.armor_number(id) > 0
        update_auto_state($data_armors[@armor3_id], $data_armors[id])
        $game_party.gain_armor(@armor3_id, 1)
        @armor3_id = id
        $game_party.lose_armor(id, 1)
      end
    when 4  # 装饰品
      if id == 0 or $game_party.armor_number(id) > 0
        update_auto_state($data_armors[@armor4_id], $data_armors[id])
        $game_party.gain_armor(@armor4_id, 1)
        @armor4_id = id
        $game_party.lose_armor(id, 1)
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● 可以装备判定
  #     item : 物品
  #--------------------------------------------------------------------------
  def equippable?(item)
    # 武器的情况
    if item.is_a?(RPG::Weapon)
      # 包含当前的职业可以装备武器的场合
      if $data_classes[@class_id].weapon_set.include?(item.id)
        return true
      end
    end
    # 防具的情况
    if item.is_a?(RPG::Armor)
      # 不包含当前的职业可以装备武器的场合
      if $data_classes[@class_id].armor_set.include?(item.id)
        return true
      end
    end
    return false
  end
  #--------------------------------------------------------------------------
  # ● 更改 EXP
  #     exp : 新的 EXP
  #--------------------------------------------------------------------------
  def exp=(exp)
    @exp = [[exp, 9999999].min, 0].max
    # 升级
    while @exp >= @exp_list[@level+1] and @exp_list[@level+1] > 0
      @level += 1
      # 学会特技
      for j in $data_classes[@class_id].learnings
        if j.level == @level
          learn_skill(j.skill_id)
        end
      end
    end
    # 降级
    while @exp < @exp_list[@level]
      @level -= 1
    end
    # 修正当前的 HP 与 SP 超过最大值
    @hp = [@hp, self.maxhp].min
    @sp = [@sp, self.maxsp].min
  end
  #--------------------------------------------------------------------------
  # ● 更改等级
  #     level : 新的等级
  #--------------------------------------------------------------------------
  def level=(level)
    # 检查上下限
    level = [[level, $data_actors[@actor_id].final_level].min, 1].max
    # 更改 EXP
    self.exp = @exp_list[level]
  end
  #--------------------------------------------------------------------------
  # ● 觉悟特技
  #     skill_id : 特技 ID
  #--------------------------------------------------------------------------
  def learn_skill(skill_id)
    if skill_id > 0 and not skill_learn?(skill_id)
      @skills.push(skill_id)
      @skills.sort!
    end
  end
  #--------------------------------------------------------------------------
  # ● 遗忘特技
  #     skill_id : 特技 ID
  #--------------------------------------------------------------------------
  def forget_skill(skill_id)
    @skills.delete(skill_id)
  end
  #--------------------------------------------------------------------------
  # ● 已经学会的特技判定
  #     skill_id : 特技 ID
  #--------------------------------------------------------------------------
  def skill_learn?(skill_id)
    return @skills.include?(skill_id)
  end
  #--------------------------------------------------------------------------
  # ● 可以使用特技判定
  #     skill_id : 特技 ID
  #--------------------------------------------------------------------------
  def skill_can_use?(skill_id)
    if not skill_learn?(skill_id)
      return false
    end
    return super
  end
  #--------------------------------------------------------------------------
  # ● 更改名称
  #     name : 新的名称
  #--------------------------------------------------------------------------
  def name=(name)
    @name = name
  end
  #--------------------------------------------------------------------------
  # ● 更改职业 ID
  #     class_id : 新的职业 ID
  #--------------------------------------------------------------------------
  def class_id=(class_id)
    if $data_classes[class_id] != nil
      @class_id = class_id
      # 避开无法装备的物品
      unless equippable?($data_weapons[@weapon_id])
        equip(0, 0)
      end
      unless equippable?($data_armors[@armor1_id])
        equip(1, 0)
      end
      unless equippable?($data_armors[@armor2_id])
        equip(2, 0)
      end
      unless equippable?($data_armors[@armor3_id])
        equip(3, 0)
      end
      unless equippable?($data_armors[@armor4_id])
        equip(4, 0)
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● 更改图形
  #     character_name : 新的角色 文件名
  #     character_hue  : 新的角色 色相
  #     battler_name   : 新的战斗者 文件名
  #     battler_hue    : 新的战斗者 色相
  #--------------------------------------------------------------------------
  def set_graphic(character_name, character_hue, battler_name, battler_hue)
    @character_name = character_name
    @character_hue = character_hue
    @battler_name = battler_name
    @battler_hue = battler_hue
  end
end
#==============================================================================
# ■ 阵型配置（变量版）
#==============================================================================

# 使用变量 24 来存储当前阵型ID
FORMATION_VARIABLE_ID = 24

# 阵型位置配置
# 格式: 阵型ID => [ [x0, x1, x2, x3], [y0, y1, y2, y3] ]
FORMATION_POSITIONS = {
  # 默认（无阵型）
  0 => [[150, 130, 110, 90], [370, 410, 450, 490]],
  
  # 阵型1
  1 => [[150, 130, 110, 90], [370, 410, 450, 490]],
  
  # 阵型2
  2 => [[200, 150, 100, 50], [350, 300, 250, 200]],
  
  # 阵型3
  3 => [[100, 200, 100, 200], [200, 200, 350, 350]],
  
  # 阵型4
  4 => [[60, 160, 60, 160], [180, 180, 300, 300]],
  
  # 阵型5
  5 => [[50, 150, 50, 150], [160, 160, 280, 280]],
  
  # 阵型6
  6 => [[80, 180, 80, 180], [170, 170, 290, 290]],
  
  # 阵型7
  7 => [[40, 140, 40, 140], [150, 150, 270, 270]],
  
  # 阵型8
  8 => [[100, 100, 100, 100], [200, 300, 200, 300]],
  
  # 阵型9
  9 => [[200, 50, 200, 50], [200, 200, 300, 300]],
  
  # 阵型10
  10 => [[50, 50, 50, 50], [200, 300, 200, 300]],
  
  # 阵型11
  11 => [[150, 150, 150, 150], [200, 300, 200, 300]],
  
  # 阵型12
  12 => [[30, 210, 30, 210], [180, 180, 320, 320]],
  
  # 阵型13
  13 => [[70, 170, 70, 170], [180, 180, 320, 320]],
  
  # 阵型14
  14 => [[30, 210, 30, 210], [200, 200, 300, 300]],
  
  # 阵型15
  15 => [[50, 190, 50, 190], [190, 190, 310, 310]],
  
  # 阵型16
  16 => [[40, 200, 40, 200], [170, 170, 330, 330]],
  
  # 阵型17
  17 => [[60, 180, 60, 180], [170, 170, 330, 330]],
  
  # 阵型18
  18 => [[30, 210, 30, 210], [160, 160, 340, 340]],
  
  # 阵型19
  19 => [[50, 190, 50, 190], [160, 160, 340, 340]],
  
  # 阵型20
  20 => [[80, 160, 80, 160], [160, 160, 340, 340]],
  
  # 阵型21
  21 => [[40, 200, 40, 200], [150, 150, 350, 350]],
}

#==============================================================================
# ■ Game_Actor
#------------------------------------------------------------------------------
# 　处理角色的类。
#==============================================================================

class Game_Actor < Game_Battler
  #--------------------------------------------------------------------------
  # ● 获取当前阵型ID（从变量读取）
  #--------------------------------------------------------------------------
  def current_formation_id
    return $game_variables[FORMATION_VARIABLE_ID] || 0
  end
  
  #--------------------------------------------------------------------------
  # ● 获取阵型位置
  #--------------------------------------------------------------------------
  def formation_position
    id = current_formation_id
    return FORMATION_POSITIONS[id] || FORMATION_POSITIONS[0]
  end
  
  #--------------------------------------------------------------------------
  # ● 取得战斗画面 X 坐标
  #--------------------------------------------------------------------------
  # RTAB camera transform; preserve formation coordinates outside battle.
  # Do not gate on zoom != 1: a camera can pan without zooming.
  def actor_drive_camera
    return nil unless $scene.is_a?(Scene_Battle)
    return nil unless $scene.drive
    camera = $scene.spriteset
    return nil if camera == nil || camera.real_zoom == nil ||
                  camera.real_x == nil || camera.real_y == nil
    return camera
  end
  
  def screen_x
    pos = formation_position
    base_x = pos[0][self.index] || 260
    camera = actor_drive_camera
    return base_x unless camera
    return 320 + (base_x - 320) * camera.real_zoom + camera.real_x
  end
  
  #--------------------------------------------------------------------------
  # ● 取得战斗画面 Y 坐标
  #--------------------------------------------------------------------------
  def screen_y
    pos = formation_position
    base_y = pos[1][self.index] || 430
    camera = actor_drive_camera
    return base_y unless camera
    return base_y * camera.real_zoom + camera.real_y
  end
  
#--------------------------------------------------------------------------
# ● 取得战斗画面的 Z 坐标
#--------------------------------------------------------------------------
def screen_z
  # 根据 Y 坐标排序，Y 越大 Z 越大（保持在 1~4）
  # 获取所有队员按 screen_y 排序后的索引
  actors = $game_party.actors
  sorted = actors.sort_by { |a| a.screen_y }
  rank = sorted.index(self) + 1  # 1~4
  return rank
end
end