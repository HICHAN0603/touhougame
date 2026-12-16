#相关脚本
# ★怪物图鉴； -RTAB战斗特效 Ver 1.03;|-RTAB连击+连击数-计算部分；★战斗属性查看+特定职业禁止防御
 #             ★物品分类; |-战斗基本公式及定义（魔法盾、链接等）

 # 2011 10 15 战斗临时记录
 # 相关脚本：★天赋实现，
 
DETAIL_STATS_COUNT = 10 #对每个技能维持的详细记录的数目,正式发布游戏时可设为0
 
#==============================================================================
# ■ Game_Party
#------------------------------------------------------------------------------
#==============================================================================
class Game_Party
  attr_accessor :enemies_statistic  #敌人统计
  attr_accessor :actions_statistic  #技能使用统计
  attr_accessor :misc_statistic     #其它统计
  attr_accessor :battle_statistic   #战斗统计(临时的)
  attr_accessor :battle_archive     #战斗档案
  attr_reader   :battle_count       #战斗次数
  attr_reader   :gold_obtain        #历史金钱总数
  
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #--------------------------------------------------------------------------
  alias statistic_initialize_zunk20110912 initialize
  def initialize
    statistic_initialize_zunk20110912
    @enemies_statistic = {}
    @actions_statistic = {}
    @misc_statistic = {}
    @battle_statistic = {}
    @battle_archive = {}
    @gold_obtain=0
    @battle_count=0
  end
  
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #--------------------------------------------------------------------------
  def gold_obtain=(val)
    @gold_obtain=0 if @gold_obtain.nil?
    @gold_obtain=val
  end
  
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #--------------------------------------------------------------------------
  def battle_count=(val)
    @battle_count=0 if @battle_count.nil?
    @battle_count=val
  end
  
  #--------------------------------------------------------------------------
  # ● 记录战斗伤害
  #--------------------------------------------------------------------------
  def add_stats_damage(user_id,damage,damage_sp,target,suffer=false)
    @battle_statistic = {} if @battle_statistic.nil?
    @battle_statistic[user_id] = [0,0,0,0,0,0,0,0,0,0] if @battle_statistic[user_id].nil?
    @battle_statistic[user_id] = [0,0,0,0,0,0,0,0,0,0] if @battle_statistic[user_id].size != 10
    unless suffer
      @battle_statistic[user_id][0] += 1 if damage.to_i > 0 and damage != "Miss" #次数
      if target.is_a?(Game_Enemy) #damage.to_i >= 0
        @battle_statistic[user_id][1] += damage.to_i #伤害
      else
        @battle_statistic[user_id][2] += damage.to_i #回复
      end
      if target.is_a?(Game_Enemy) #damage.to_i >= 0
        @battle_statistic[user_id][3] += damage_sp.to_i #伤害sp
      else
        @battle_statistic[user_id][4] += damage_sp.to_i #回复sp
      end 
    else
      @battle_statistic[user_id][5] += 1 if damage.to_i > 0 and damage != "Miss" #次数
      if target.is_a?(Game_Enemy) #damage.to_i >= 0
        @battle_statistic[user_id][6] += damage.to_i #受到伤害
      else
        @battle_statistic[user_id][7] += damage.to_i #受到回复
      end
      if target.is_a?(Game_Enemy) #damage.to_i >= 0
        @battle_statistic[user_id][8] += damage_sp.to_i #受到伤害sp
      else
        @battle_statistic[user_id][9] += damage_sp.to_i #受到回复sp
      end  
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 取得战斗伤害
  #--------------------------------------------------------------------------
  def get_stats_damage(user_id)
    begin
      damage = @battle_statistic[user_id]
    rescue
      damage = nil
    end
    if damage.nil?
      return [0,0,0,0,0]
    else
      return damage
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 清除战斗伤害
  #--------------------------------------------------------------------------
  def clear_stats_damage(clear_all = false)
    unless clear_all
      #只清除当前队伍战斗记录
      @battle_statistic = {} if @battle_statistic.nil?
      for actor in $game_party.actors+$game_party.followers
        @battle_statistic[actor.id] = [0,0,0,0,0]
      end
    else
      @battle_archive = {} if @battle_archive.nil?
      @battle_archive[self.team_id]=[] if @battle_archive[self.team_id].nil?
      @battle_archive[self.team_id].push(@battle_statistic)
      @battle_statistic = {}
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 记录一次行动
  #--------------------------------------------------------------------------
  def add_stats_action(type,id,user_id)
    @actions_statistic = {} if @actions_statistic.nil?
    @actions_statistic[type] = {} if @actions_statistic[type].nil?
    @actions_statistic[type][user_id] = {} if @actions_statistic[type][user_id].nil?
    @actions_statistic[type][user_id][id] = [0,0,0,0,0,[]] if @actions_statistic[type][user_id][id].nil?
    @actions_statistic[type][user_id][id][0] += 1 #使用次数
    
    ###记录最近的伤害详情
    while @actions_statistic[type][user_id][id][5].size >= DETAIL_STATS_COUNT
      @actions_statistic[type][user_id][id][5].pop
    end    
    if @actions_statistic[type][user_id][id][5].size < DETAIL_STATS_COUNT
      @actions_statistic[type][user_id][id][5].unshift([0,0,0,0])
    end
  end

  #--------------------------------------------------------------------------
  # ● 取消一次行动
  #--------------------------------------------------------------------------
  def cancel_stats_action(type,id,user_id)
    @actions_statistic = {} if @actions_statistic.nil?
    @actions_statistic[type] = {} if @actions_statistic[type].nil?
    @actions_statistic[type][user_id] = {} if @actions_statistic[type][user_id].nil?
    @actions_statistic[type][user_id][id] = [0,0,0,0,0,[]] if @actions_statistic[type][user_id][id].nil?
    @actions_statistic[type][user_id][id][0] -= 1 #使用次数
    @actions_statistic[type][user_id][id][0] =0 if @actions_statistic[type][user_id][id][0] < 0
    
    ###记录最近的伤害详情
    @actions_statistic[type][user_id][id][5].shift
  end
  
  #--------------------------------------------------------------------------
  # ● 记录行动结果
  #--------------------------------------------------------------------------
  def add_stats_action_result(type,id,user_id,damage,damage_sp,target)
    @actions_statistic = {} if @actions_statistic.nil?
    @actions_statistic[type] = {} if @actions_statistic[type].nil?
    @actions_statistic[type][user_id] = {} if @actions_statistic[type][user_id].nil?
    @actions_statistic[type][user_id][id] = [0,0,0,0,0,[]] if @actions_statistic[type][user_id][id].nil?
    if target.is_a?(Game_Enemy) #damage.to_i >= 0
      @actions_statistic[type][user_id][id][1] += damage.to_i #伤害
    else
      @actions_statistic[type][user_id][id][2] += damage.to_i #回复
    end
    if target.is_a?(Game_Enemy) #damage_sp.to_i >= 0
      @actions_statistic[type][user_id][id][3] += damage_sp.to_i #伤害sp
    else
      @actions_statistic[type][user_id][id][4] += damage_sp.to_i #回复sp
    end    
    
    ###记录最近的伤害详情
    unless @actions_statistic[type][user_id][id][5][0].nil?
      if target.is_a?(Game_Enemy) #damage.to_i >= 0
        @actions_statistic[type][user_id][id][5][0][0] += damage.to_i #伤害
      else
        @actions_statistic[type][user_id][id][5][0][1] += damage.to_i #回复
      end
      if target.is_a?(Game_Enemy) #damage.to_i >= 0
        @actions_statistic[type][user_id][id][5][0][2] += damage_sp.to_i #伤害sp
      else
        @actions_statistic[type][user_id][id][5][0][3] += damage_sp.to_i #回复sp
      end    
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 取得一次行动
  #--------------------------------------------------------------------------
  def get_stats_action(type,id,user_id)
    available_flag = true
    begin
      available_flag = false if @actions_statistic.nil?
      available_flag = false if @actions_statistic[type].nil?
      available_flag = false if @actions_statistic[type][user_id].nil?
      available_flag = false if @actions_statistic[type][user_id][id].nil?
    rescue
      available_flag = false
    end
    if available_flag
      return @actions_statistic[type][user_id][id]
    else
      return [0,0,0,0,0,[]]
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 记录一次敌人遭遇
  #--------------------------------------------------------------------------
  def add_stats_enemy(enemy_id)
    @enemies_statistic = {} if @enemies_statistic.nil?
    @enemies_statistic[enemy_id] = 0 if @enemies_statistic[enemy_id].nil?
    @enemies_statistic[enemy_id] += 1    
  end
  #--------------------------------------------------------------------------
  # ● 取得敌人遭遇次数
  #--------------------------------------------------------------------------
  def get_stats_enemy(enemy_id)
    @enemies_statistic = {} if @enemies_statistic.nil?
    @enemies_statistic[enemy_id] = 0 if @enemies_statistic[enemy_id].nil?
    return @enemies_statistic[enemy_id]    
  end
end