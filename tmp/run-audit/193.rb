#==============================================================================
# ■ 词缀装备系统（独立版）
#------------------------------------------------------------------------------
#  功能：
#   1. 获得防具时随机附加 1个词缀（盾/头/身体）
#   2. 装备穿上时自动附加对应状态，脱下时自动移除
#   3. 每件装备完全独立，不叠加（即使词缀完全相同）
#   4. 装备名称显示词缀，不同稀有度不同颜色
#   5. 装备详情显示词缀效果说明
#------------------------------------------------------------------------------
#  使用说明：
#   1. 在数据库中设置词缀状态（在状态栏中配置效果）
#   2. 在 $affix_pool 中配置词缀数据
#   3. 在 RANDOM_ARMOR_BASES 中设置哪些防具 ID 会生成词缀
#   4. 事件中使用 "获得防具" 指令即可获得随机词缀装备
#   5. 如需主动生成，可调用 $game_system.gain_affix_armor(base_id, amount)
#==============================================================================

#==============================================================================
# ■ 词缀配置
#==============================================================================

# 稀有度定义（权重越高出现概率越大）
AFFIX_RARITY = {
  :common    => { :name => "普通", :color => Color.new(0, 255, 0),    :weight => 60 },
  :uncommon  => { :name => "精良", :color => Color.new(30, 144, 255),  :weight => 27 },
  :epic      => { :name => "史诗", :color => Color.new(218, 122, 214), :weight => 10 },
  :legendary => { :name => "梦幻", :color => Color.new(255, 50, 50),   :weight => 3 },
}

# 词缀池
# 格式：词缀名 => { :state_id => 状态ID, :rarity => 稀有度键名 }
$affix_pool = {
  # 示例词缀（请根据你的数据库状态ID修改）
# ===== 普通（绿色）19条 =====
"铁壁"   => { :state_id => 601, :rarity => :common },
"韧性"   => { :state_id => 602, :rarity => :common },
"活力"   => { :state_id => 603, :rarity => :common },
"强力"   => { :state_id => 604, :rarity => :common },
"睿智"   => { :state_id => 605, :rarity => :common },
"强韧"   => { :state_id => 606, :rarity => :common },
"抗火"   => { :state_id => 607, :rarity => :common },
"抗金"   => { :state_id => 608, :rarity => :common },
"抗土"   => { :state_id => 609, :rarity => :common },
"抗木"   => { :state_id => 610, :rarity => :common },
"抗水"   => { :state_id => 611, :rarity => :common },
"抗日"   => { :state_id => 612, :rarity => :common },
"抗月"   => { :state_id => 613, :rarity => :common },
"强攻"   => { :state_id => 614, :rarity => :common },
"精准"   => { :state_id => 615, :rarity => :common },
"轻盈"   => { :state_id => 616, :rarity => :common },
"魔盾"   => { :state_id => 617, :rarity => :common },
"瞄准"   => { :state_id => 618, :rarity => :common },
"魔涌"   => { :state_id => 619, :rarity => :common },
"锐利"   => { :state_id => 620, :rarity => :common },
"迷雾"   => { :state_id => 621, :rarity => :common },
  # ... 在这里继续添加词缀
# ===== 精良（蓝色）21条 =====
"钢壁"   => { :state_id => 631, :rarity => :uncommon },
"坚盾"   => { :state_id => 632, :rarity => :uncommon },
"魔铠"   => { :state_id => 633, :rarity => :uncommon },
"重刀"   => { :state_id => 634, :rarity => :uncommon },
"敏锐"   => { :state_id => 635, :rarity => :uncommon },
"疾风"   => { :state_id => 636, :rarity => :uncommon },
"奥术"   => { :state_id => 637, :rarity => :uncommon },
"狙击" => { :state_id => 638, :rarity => :uncommon },
"抗揍" => { :state_id => 639, :rarity => :uncommon },
"魔爆"   => { :state_id => 640, :rarity => :uncommon },
"抗毒"   => { :state_id => 641, :rarity => :uncommon },
"抗沉默" => { :state_id => 642, :rarity => :uncommon },
"抗黑暗" => { :state_id => 643, :rarity => :uncommon },
"抗眩晕" => { :state_id => 644, :rarity => :uncommon },
"抗混乱" => { :state_id => 645, :rarity => :uncommon },
"抗睡眠" => { :state_id => 646, :rarity => :uncommon },
"抗麻痹" => { :state_id => 647, :rarity => :uncommon },
"再生"   => { :state_id => 648, :rarity => :uncommon },
"冥想"   => { :state_id => 649, :rarity => :uncommon },
"幻影"   => { :state_id => 650, :rarity => :uncommon },
"专注"   => { :state_id => 651, :rarity => :uncommon },  
# ===== 史诗（紫色）11条 =====
"巨力"   => { :state_id => 661, :rarity => :epic },
"龙鳞"     => { :state_id => 662, :rarity => :epic },
"圣盾"   => { :state_id => 663, :rarity => :epic },
"瞬影" => { :state_id => 664, :rarity => :epic },
"玄秘" => { :state_id => 665, :rarity => :epic },
"蒙攻" => { :state_id => 666, :rarity => :epic },
"心流"   => { :state_id => 667, :rarity => :epic },
"嗜血"   => { :state_id => 668, :rarity => :epic },
"灵感" => { :state_id => 669, :rarity => :epic },
"非人" => { :state_id => 670, :rarity => :epic },
"残忍" => { :state_id => 671, :rarity => :epic },
# ===== 梦幻（红色）7条 =====
"处决"   => { :state_id => 681, :rarity => :legendary },   # 暴击率+25%
"间隙"   => { :state_id => 682, :rarity => :legendary },   # 咏唱速度-5
"天命"   => { :state_id => 683, :rarity => :legendary },   # 全属性+5%
"虚空" => { :state_id => 684, :rarity => :legendary }, # 回避+15%
"贤者"   => { :state_id => 685, :rarity => :legendary },   # 拉门属性（特殊）
"屠戮"   => { :state_id => 686, :rarity => :legendary },   # 暴击倍率+?
"永生"   => { :state_id => 687, :rarity => :legendary },   # 每回合恢复（建议改名）
}

# 可以附加词缀的防具母本 ID 范围
# 只有在这个范围内的防具，获得时才会生成词缀
RANDOM_ARMOR_BASES = (51..200).to_a

#==============================================================================
# ■ Game_System
#==============================================================================

class Game_System
  attr_accessor :affix_armors      # 词缀装备存储
  attr_accessor :affix_next_id     # 下一个可用 ID
  
  alias affix_system_initialize initialize
  def initialize
    affix_system_initialize
    @affix_armors = {}
    @affix_next_id = 10000
  end

  # ★★★ 兼容旧存档：如果读档后没有初始化，强制初始化 ★★★
if $game_system && $game_system.affix_armors.nil?
  $game_system.affix_armors = {}
  $game_system.affix_next_id = 10000
end
  #--------------------------------------------------------------------------
  # ● 获取装备数据（通过数字 ID）
  #--------------------------------------------------------------------------
  def get_affix_armor(id)
    return @affix_armors[id]
  end
  
  #--------------------------------------------------------------------------
  # ● 获得词缀装备（独立版，每件独立不叠加）
  #    返回：装备的数字 ID（单件）或 ID 数组（多件）
  #--------------------------------------------------------------------------
  def gain_affix_armor(base_id, amount = 1)
    result_ids = []
    
    amount.times do
      affixes = generate_affix_list
      
      # 直接分配新 ID，不做查重
      id = @affix_next_id
      @affix_next_id += 1
      
      @affix_armors[id] = {
        :base_id => base_id,
        :affixes => affixes,
        :count => 1
      }
      
      #$game_party.armors[id] = 1
      $game_party.gain_armor(id, 1)
      result_ids.push(id)
    end
    
    # 如果只获得 1 件，返回 ID；多件返回 ID 数组
    return amount == 1 ? result_ids[0] : result_ids
  end
  
  #--------------------------------------------------------------------------
  # ● 失去词缀装备（直接删除）
  #--------------------------------------------------------------------------
  def lose_affix_armor(id, amount = 1)
    data = @affix_armors[id]
    return false if data.nil?
    
    @affix_armors.delete(id)
    #$game_party.armors.delete(id)
    $game_party.lose_armor(id, amount)
    return true
  end
  
  #--------------------------------------------------------------------------
  # ● 获取所有词缀装备（用于显示）
  #--------------------------------------------------------------------------
  def get_all_affix_armors
    result = []
    @affix_armors.each do |id, data|
      result.push({
        :id => id,
        :base_id => data[:base_id],
        :affixes => data[:affixes],
        :count => 1
      })
    end
    return result
  end
  
  #--------------------------------------------------------------------------
  # ● 生成随机词缀列表
  #--------------------------------------------------------------------------
   def generate_affix_list
  # 固定只有 1 个词缀
    result = []
    affix_name = pick_affix_by_rarity
    result.push(affix_name) if affix_name
    return result
   end
=begin
  def generate_affix_list
    # 1. 决定词缀数量
    rand_num = rand(100)
    if rand_num < 70
      count = 1
    elsif rand_num < 95
      count = 2
    else
      count = 3
    end
    
    # 2. 抽取词缀
    result = []
    count.times do
      affix_name = pick_affix_by_rarity
      result.push(affix_name) if affix_name
    end
    return result
  end
=end
  #--------------------------------------------------------------------------
  # ● 按稀有度权重抽取词缀
  #--------------------------------------------------------------------------
  def pick_affix_by_rarity
    # 1. 按权重选稀有度
    total_weight = 0
    AFFIX_RARITY.each { |key, val| total_weight += val[:weight] }
    
    rand_val = rand(total_weight)
    selected_rarity = nil
    
    AFFIX_RARITY.each do |key, val|
      rand_val -= val[:weight]
      if rand_val < 0
        selected_rarity = key
        break
      end
    end
    
    return nil if selected_rarity.nil?
    
    # 2. 从该稀有度的词缀池中随机选一个
    pool = []
    $affix_pool.each do |name, data|
      pool.push(name) if data[:rarity] == selected_rarity
    end
    
    return nil if pool.empty?
    return pool[rand(pool.size)]
  end
  
  #--------------------------------------------------------------------------
  # ● 判断装备是否为词缀装备
  #--------------------------------------------------------------------------
  def is_affix_armor?(id)
    return @affix_armors.key?(id)
  end
end

#==============================================================================
# ■ Game_Actor（扩展）
#==============================================================================

class Game_Actor < Game_Battler
  alias equip_without_affix equip
  
  def equip(equip_type, id)
    # 1. 获取旧装备 ID
    old_id = get_equip_id(equip_type)
    
    # 2. 移除旧装备的词缀状态
    if old_id != 0 and old_id != nil
      remove_affix_states(old_id)
    end
    
    # 3. 执行原有的装备逻辑
    equip_without_affix(equip_type, id)
    
    # 4. 附加新装备的词缀状态
    if id != 0 and id != nil
      add_affix_states(id)
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 获取当前装备 ID
  #--------------------------------------------------------------------------
  def get_equip_id(equip_type)
    case equip_type
    when 0 then return @weapon_id
    when 1 then return @armor1_id
    when 2 then return @armor2_id
    when 3 then return @armor3_id
    when 4 then return @armor4_id
    else return nil
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 移除词缀状态
  #--------------------------------------------------------------------------
  def remove_affix_states(equip_id)
    data = $game_system.get_affix_armor(equip_id)
    return if data.nil?
    
    for affix_name in data[:affixes]
      state_data = $affix_pool[affix_name]
      next if state_data.nil?
      state_id = state_data[:state_id]
      remove_state(state_id) if state_id != nil
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 附加词缀状态
  #--------------------------------------------------------------------------
  def add_affix_states(equip_id)
    data = $game_system.get_affix_armor(equip_id)
    return if data.nil?
    
    for affix_name in data[:affixes]
      state_data = $affix_pool[affix_name]
      next if state_data.nil?
      state_id = state_data[:state_id]
      add_state(state_id) if state_id != nil
    end
  end
end

#==============================================================================
# ■ Window_Base（扩展）
#==============================================================================

class Window_Base < Window
  #--------------------------------------------------------------------------
  # ● 判断是否为词缀装备
  #--------------------------------------------------------------------------
  def affix_armor?(id)
    return $game_system.is_affix_armor?(id)
  end
  
  #--------------------------------------------------------------------------
  # ● 获取词缀装备数据
  #--------------------------------------------------------------------------
  def get_affix_data(id)
    return $game_system.get_affix_armor(id)
  end
  
  #--------------------------------------------------------------------------
  # ● 获取词缀装备的显示名称
  #--------------------------------------------------------------------------
  def get_affix_display_name(data)
    base_armor = $data_armors[data[:base_id]]
    return "" if base_armor.nil?
    
    name = base_armor.name
    
    # 追加词缀名
    for affix_name in data[:affixes]
      name += "·" + affix_name
    end
    
    return name
  end
  
  #--------------------------------------------------------------------------
  # ● 获取词缀装备的最高稀有度颜色
  #--------------------------------------------------------------------------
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
    
    return AFFIX_RARITY[highest_rarity][:color] rescue normal_color
  end
end

#==============================================================================
# ■ 使用示例
#==============================================================================

=begin

  【事件脚本中使用】
  
  1. 获得 1 件随机词缀装备：
     ◆脚本：$game_system.gain_affix_armor(101, 1)
     # 返回：新装备的数字 ID
  
  2. 获得 3 件随机词缀装备：
     ◆脚本：$game_system.gain_affix_armor(101, 3)
     # 返回：[ID1, ID2, ID3]（3 件独立装备）
  
  3. 查看所有词缀装备：
     ◆脚本：p $game_system.get_all_affix_armors
  
  4. 失去词缀装备：
     ◆脚本：$game_system.lose_affix_armor(10001, 1)

=end

#==============================================================================
# ■ 结束
#==============================================================================