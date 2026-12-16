$平滑飞行组=[87,181,126,127,128,129,130,335,252,346,359,362,364,422,423,424,426,391]
$灵敏跳跃组=[238000]
$BOSS组 = []
$死亡会爆炸的人物 = [13,23,34,36,37,46,47,67,87,102,105,124,125,131,140,181]
$BOSS_死亡列表= [97]
$不会被暴击状态ID=9000 #直感
$状态提升暴击={} 
# 2011 11 21
# 状态提升暴击率
$状态提升暴击[127]=[100,1]
$状态提升暴击[179]=[20,0.5]
$状态提升暴击[317]=[10,0.2]
$状态提升暴击[228]=[15,0.2]
$状态提升暴击[620]=[5,0]
$状态提升暴击[681]=[20,0]
$状态提升暴击[671]=[0,0.3]
$状态提升暴击[686]=[0,0.5]
$绝对回避状态列表 = [189]
#$状态提升暴击[196]=[5,0] #持有34状态时提高30%暴击率，2倍暴击倍率


  ##############################  
MAX_EVA_LEVEL = 93 #回避等级最大值
EVA_DECREASE_TIMES = 1.677 # 回避递增次方
EVA_DECREASE_DIVISOR = 570.118 #回避递增除数
EVA_DECREASE_AGI = 400 #回避等级最大递增时的速度值
  
ABSOLUTE_HIT_STATE = 12  # 绝对命中状态
ABSOLUTE_CRITICAL_STATE = 127 # 绝对暴击状态
SOUL_LINK_STATE = 200        # 灵魂链接状态
  
  PSEUDO_SOUL_LINK_STATES = [2000] #类似灵魂链接状态
                               #可以分享伤害但无复活和天赋效果
                               
  REVERSE_SOUL_LINK_STATES = [212] #反灵魂链接状态
                               #敌我都可以加上，加上后对敌人伤害会伤害到己方，对己方回复会伤害到敌人
                               
class Game_Battler
  MIN_PENETRATION_POWER = 10 # 最低穿透威力，伤害技能至少有这么多威力能穿透防御
  CRITICAL_PIECEWISE_LEVEL = 10 # 暴击率分段等级
  CRITICAL_PIECEWISE_RATE = 0.3 # 暴击率每级衰减百分比
  ENEMY_CRITICAL_RATE_DIVISOR = 2.0 # 敌人的暴击率成长的弱化因子，决定敌人的暴击率成长是角色的几分之一
  ATTACK_CRITICAL_RATE = 20 #普攻暴击率
  ATTACK_HIT_RATE = 93 #普攻第一命中百分比
  BASE_CRITICAL_RATE = 5 # 基础暴击率
  MIN_CRITICAL_BONUS = 1.5 #最低暴击倍率
  MAX_CRITICAL_BONUS = 15.0 #最大暴击倍率
  PLAYER_SET = [999]    #主角角色，得不到暴击加成
  FRIEND_CRITICAL_BONUS = 2 #除了主角角色得到的暴击加成
  ###############################################
  ##################################################

  $特殊状态增加收到暴击率列表 = {}
  # 格式：$特殊状态增加收到暴击率列表[状态编号] = 增加受到暴击率1
  # 例如：$特殊状态增加收到暴击率列表[50] = 15 ####被攻击者持有50号状态时，被暴击的可能增加15%

  $特殊状态增加收到暴击率列表[54] = 20
  $特殊状态增加收到暴击率列表[150] = 10
  $特殊状态增加收到暴击率列表[118] = 15
  $特殊状态增加收到暴击率列表[183] = 25
  $特殊状态增加收到暴击率列表[148] = 100
  $特殊状态加成列表 = {}
  # 格式：$加成列表[状态编号] = { 加成属性1=>攻击力倍率1, 加成属性2=>攻击力倍率2, .... }
  # 例如：$加成列表[50] = {1=>1.5} ####攻击者持有50号状态时，带有属性1的技能攻击力乘于1.5

  $特殊状态加成列表[120] = {9=>1.5}
  $特殊状态加成列表[121] = {10=>1.5}
  $特殊状态加成列表[122] = {11=>1.5}
  $特殊状态加成列表[123] = {12=>1.5}
  $特殊状态加成列表[124] = {13=>1.5}
  $特殊状态加成列表[125] = {14=>1.5}
  $特殊状态加成列表[126] = {15=>1.5}
  $特殊状态加成列表[111] = {9=>1.2,10=>1.2,11=>1.2,12=>1.2,13=>1.2,14=>1.2,15=>1.2}#超人

  ##################################################
   $特殊状态加成列表2 = {} 
  # 格式：$加成列表[状态编号] = { 加成属性1=>攻击力倍率1, 加成属性2=>攻击力倍率2, .... }
  # 例如：$加成列表[50] = {1=>1.5} ####攻击者持有50号状态时，对带有属性1的敌人攻击力乘于1.5
  
  $特殊状态加成列表2[3070000] = {11=>1.15, 12=>1.15}

    ##################################################
attr_accessor :critical_bonus #暴击率
 
  def is_soul_link_state?
    for state_id in PSEUDO_SOUL_LINK_STATES
      if self.state?(state_id)
        return true
      end
    end
    return self.state?(SOUL_LINK_STATE)
  end
  
  def is_reverse_soul_link_state?
    for state_id in REVERSE_SOUL_LINK_STATES
      if self.state?(state_id)
        return true
      end
    end
    return self.state?(SOUL_LINK_STATE)
  end
  # 靈魂鏈接
  # 实现整体移动到战斗特效
   def soul_link_effect(attacker,item = nil,skill = nil)
    $soul_link_mates = []
    $soul_link_skill = skill
    $soul_link_item = item
    for actor in $game_party.actors
      if actor.exist? and actor.is_soul_link_state? and actor != self #### 在有灵魂链接状态的角色间分担
        $soul_link_mates.push(actor) unless $soul_link_mates.include?(actor)
      end
    end
  end
  
  def reverse_soul_link_effect(attacker,item = nil,skill = nil)
    $soul_link_mates = [] #if $soul_link_mates.nil?
    
    $soul_link_skill = skill
    $soul_link_item = item
    if self.is_reverse_soul_link_state?
      $soul_link_mates.push(attacker) unless (attacker.dead? or not attacker.exist? or attacker == self)#unless $soul_link_mates.include?(attacker)
      else
      $soul_link_mates = nil unless self.is_soul_link_state?
  
    end
   end
  
  def soul_link_damage_effect(attacker)
    return if $soul_link_mates.nil?
    return if $soul_link_mates.empty?
    return if $soul_link_mates.include?(self)
    return unless self.exist?
    total_hp = 0
    # 計算隊員需要分擔的總傷害
    damage = self.damage[attacker]
    return if damage == 0 or not damage.is_a?(Numeric)
    return if self.dead?
    if damage >= 0
      recover_flag = false
    else
      recover_flag = true
    end
    # 獲取可分擔傷害的隊員
    actors = []
    for actor in $soul_link_mates+[self]
      if actor.exist? and actor.is_soul_link_state? #&& actor != self #### 在有灵魂链接状态的角色间分担
        actors.push(actor)
        if recover_flag == false
          total_hp += (actor.hp) ####
        else
          total_hp += (actor.maxhp-actor.hp) ####
        end
      end
    end
    return if total_hp == 0
    len = actors.length
    # 如果沒有其他隊員則返回
    return if len <= 1
    #按HP比例分担伤害
    distrib_damage = []
    remain_damage = damage
    for i in 0...len
      actor = actors[i]
      if recover_flag == false # 分担伤害
        distrib_damage[i] = (damage*actor.hp/total_hp).floor
      else  # 分担补血
        distrib_damage[i] = (damage*(actor.maxhp-actor.hp)/total_hp).floor
      end
      remain_damage -= distrib_damage[i]
    end
    #######################################
    # 小數點舍棄后被舍棄的總傷害
    for i in 0...len
      actors[i].damage[attacker] = distrib_damage[i]
    end
    self.damage[attacker] += remain_damage
    if recover_flag == false # 分担伤害
      if self.damage[attacker] >= self.hp #致命一击
        for i in 0...len
          next if actors[i] == self
          if rand(100) > 50 #50%的机会
            self.damage[attacker] += actors[i].damage[attacker]
            actors[i].damage[attacker] = 0
          end
        end
      end
    end
  end  
  
  def reverse_soul_link_damage_effect(attacker)
    return if $soul_link_mates.nil?
    return if $soul_link_mates.empty?
    return if $soul_link_mates.include?(self)
    return unless self.exist?
    #total_hp = 0
    # 計算隊員需要分擔的總傷害
    #damage = 0
    damage = self.damage[attacker]
    return if damage == 0 or not damage.is_a?(Numeric)
    return if self.dead?
    
    # 小數點舍棄后被舍棄的總傷害
    for actor in $soul_link_mates#+[self]
      if actor == self
      actor.damage[attacker] = damage
      else
      actor.damage[attacker] = damage/5
      end
    end
  end
  # 魔法盾
  def mana_shield_effect(attacker)
    damage = Integer(self.damage[attacker])
    sp_minus = [damage, self.sp].min    
    self.damage[attacker] += sp_minus
    self.sp += sp_minus
    $scene.get_battler_sprite(self).damage(-sp_minus.to_i,false,1)
  end
  # 魔法盾2
  def mana_shield_effect2(attacker)
    damage = Integer(self.damage[attacker])
    sp_minus = [damage, self.sp].min  
    self.damage[attacker] -= sp_minus
    self.sp -= sp_minus
    $scene.get_battler_sprite(self).damage(sp_minus.to_i,false,1) if $scene.is_a?(Scene_Battle)
  end

  #--------------------------------------------------------------------------
  # ● 取得暴击率
  #--------------------------------------------------------------------------  
  def get_critical_rate(user = self)
      ####新公式
      critical_rate = (20*((user.dex/4000.0)**0.8)) # 来自于灵巧的暴击率
      if user.is_a?(Game_Actor)
         critical_rate -= (CRITICAL_PIECEWISE_RATE*0.1*(user.level-CRITICAL_PIECEWISE_LEVEL)) if user.level > CRITICAL_PIECEWISE_LEVEL # 高等级暴击率惩罚
      else
         critical_rate /= ENEMY_CRITICAL_RATE_DIVISOR
      end
      critical_rate *= 0.1
      critical_rate = 0 if critical_rate < 0 # 防止0暴击
      critical_rate *= 100 # 百分比化
      critical_rate += BASE_CRITICAL_RATE # 基础暴击率  
      for key in $特殊状态增加收到暴击率列表.keys
        if self.state?(key)
            critical_rate += $特殊状态增加收到暴击率列表[key] # 增加受到暴击机率状态
         end
      end
      critical_rate = base_critical_rate(user)
      #######################################
    #  critical_rate = Talent.天赋基础能力修正(user,"critical_rate",critical_rate)
      for state_id in $状态提升暴击.keys
        if user.state?(state_id)
          critical_rate += $状态提升暴击[state_id][0].to_i
        end
      end
      #######################################
      critical_rate = 100 if user.state?(ABSOLUTE_CRITICAL_STATE)
      critical_rate = 0 if critical_rate < 0
      return critical_rate
      ################################
  end
    
  #--------------------------------------------------------------------------
  # ● 取得基础暴击率
  #--------------------------------------------------------------------------  
  def base_critical_rate(user = self)
      ####新公式
      #critical_rate = (20*((user.dex/4000.0)**0.6)) # 来自于灵巧的暴击率
      critical_rate = 2.0 * ((user.dex / 200.0) ** 0.9247)
      
      if user.is_a?(Game_Actor)
         critical_rate -= (CRITICAL_PIECEWISE_RATE*0.1*(user.level-CRITICAL_PIECEWISE_LEVEL)) if user.level > CRITICAL_PIECEWISE_LEVEL # 高等级暴击率惩罚
      else
         critical_rate /= ENEMY_CRITICAL_RATE_DIVISOR
       end
      critical_rate *= 0.1
      
  if user.is_a?(Game_Actor)
    #===== 等级惩罚 =====
    # 20级起，每级削减0.2%（乘法削减，不扣固定值）
    # 70级时削减10%
    #if user.level > CRITICAL_PIECEWISE_LEVEL
    #  penalty_ratio = 0.002 * (user.level - CRITICAL_PIECEWISE_LEVEL)
    #  critical_rate *= (1 - penalty_ratio)
    #end
    
    #===== 属性惩罚 =====
    # 力量：每100点扣1%
    critical_rate -= (user.str / 100.0) * 0.01
    
    # 魔力：每100点扣1%
    critical_rate -= (user.int / 100.0) * 0.01
    
    # 速度：每100点扣0.5%
    critical_rate -= (user.agi / 100.0) * 0.005
  end
      ###佛御石天赋设定

      ####
      critical_rate = 0 if critical_rate < 0 # 防止0暴击
      critical_rate *= 100 # 百分比化
      critical_rate += BASE_CRITICAL_RATE # 基础暴击率  
      if user.is_a?(Game_Actor)
        if !PLAYER_SET.include?(user.id)
          critical_rate += FRIEND_CRITICAL_BONUS # 附加基础暴击率  
        end
      end
      return critical_rate
  end
    
  #--------------------------------------------------------------------------
  # ● 取得暴击倍数
  #--------------------------------------------------------------------------  
  def get_power_bonus(user = self)
    #power_bonus = 1.5 + (user.dex**1)*0.002 #暴击倍率  
    power_bonus = base_power_bonus(user)
    #######################################
   # power_bonus = Talent.天赋基础能力修正(user,"power_bonus",power_bonus)
    for state_id in $状态提升暴击.keys
      if user.state?(state_id)
        power_bonus += $状态提升暴击[state_id][1]
      end
    end
    ###佛御石天赋设定

    ####
    power_bonus = MIN_CRITICAL_BONUS if power_bonus < MIN_CRITICAL_BONUS
    #######################################
    return power_bonus
  end
  
  #--------------------------------------------------------------------------
  # ● 取得基础暴击倍数
  #--------------------------------------------------------------------------  
  def base_power_bonus(user = self)
      ####新公式
      power_bonus = 1.25 + 2.5 * ((user.dex / 1000.0) ** 0.5) #暴击倍率  
      power_bonus = MIN_CRITICAL_BONUS if power_bonus < MIN_CRITICAL_BONUS
      power_bonus = MAX_CRITICAL_BONUS if power_bonus > MAX_CRITICAL_BONUS
      return power_bonus
    end

    
    
#☆
  #--------------------------------------------------------------------------
  # ● 取得回避率
  #--------------------------------------------------------------------------  
  def get_evade(eva_f = 100)
    return eva(eva_f)
  end
  
  #--------------------------------------------------------------------------
  # ● 获取回避修正
  #--------------------------------------------------------------------------
  alias inherent_eva eva
  def eva(eva_f = 100)
    agi_punish = 1
    if self.is_a?(Game_Enemy)
      agi_punish = 2
    end
    e = (inherent_eva * (eva_f / 100.0) / 2)
    de = self.agi / 25.0 / agi_punish
    if self.is_a?(Game_Actor) #回避递减
      remain_e = MAX_EVA_LEVEL - e
      if remain_e > 0
        de = remain_e*((Math.atan((self.agi-EVA_DECREASE_AGI)/EVA_DECREASE_DIVISOR)/3.14159+0.5)**EVA_DECREASE_TIMES)
        #de = de.round
        de = (de * 100).round / 100.0   # 23.456 → 23.46（浮点数，两位小数）
        de = 0 if de < 0
      else
        de = 0
      end
    end
    e += de
    if e > MAX_EVA_LEVEL
      e = MAX_EVA_LEVEL
    end
    return e
  end
  
#☆
  #--------------------------------------------------------------------------
  # ● 获取命中率
  #--------------------------------------------------------------------------
  def hit
    #n = 100
    n = ATTACK_HIT_RATE
    for i in @states
      hit_rate = $data_states[i].hit_rate
      if $data_states[i].options.include?("b")
        multiplier=(@states_turn[i].to_i+1)
        if multiplier>0
         hit_rate = (hit_rate-100)*multiplier+100
        end
      end
      n *= hit_rate / 100.0
    end
    ############################################
    #n = Talent.天赋基础能力修正(self,"hit",n)
    ############################################
    return Integer(n)
  end
  
  
  #--------------------------------------------------------------------------
  # ● 获取命中率加成率
  #--------------------------------------------------------------------------
  def hit_bonus
    return (hit.to_f/ATTACK_HIT_RATE.to_f)
  end
  
#--------------------------------------------------------------------------
  # ● 通常攻撃の効果適用
  #     attacker : 攻撃者 (バトラー)
  #--------------------------------------------------------------------------
  #--------------------------------------------------------------------------
  # ● 咏唱绝对回避接口：42号敌人渡里贝子；必中、忽视回避也不能穿透。
  #   仅拦截普攻及敌对范围技能，治疗与友方增益照常生效。
  #--------------------------------------------------------------------------
  def chant_absolute_evade?(user, skill = nil)
    return false unless self.is_a?(Game_Enemy) && self.id == 42 && self.rtp.to_f > 0
    return true if skill.nil?
    return false if skill.power(user) < 0
    return [1, 2, 8, 9, 11].include?(skill.scope)
  end

  def attack_effect(attacker)
    @london_shock_pending = false
    # クリティカルフラグをクリア
    self.critical[attacker] = false
    state_p[attacker] = []
    state_m[attacker] = []
    # 在伤害、打断咏唱及异常状态计算前返回，避免Miss仍触发附带效果。
    if chant_absolute_evade?(attacker, nil)
      self.damage[attacker] = "Miss"
      self.damage_sp[attacker] = nil
      self.recover_hp[attacker] = 0
      self.recover_sp[attacker] = 0
      return true
    end
    # 第一命中判定
    hit_result = (rand(100) < attacker.hit) 
    
    # 命中の場合
    if (hit_result == true or attacker.state?(ABSOLUTE_HIT_STATE))
      # 基本ダメージを計算
      atk = [attacker.atk - self.pdef / 2, 0].max
      self.damage[attacker] = atk * (20 + attacker.str) / 20
     
      # 属性修正
      self.damage[attacker] *= elements_correct(attacker.element_set)
      self.damage[attacker] /= 100
      # ダメージの符号が正の場合
      if self.damage[attacker] > 0
       
        
        #更改暴击判定
        if attacker.is_a?(Game_Actor) ^ self.is_a?(Game_Actor)
        
          critical_rate = get_critical_rate(attacker)
          
          if attacker.is_a?(Game_Actor)
            if !PLAYER_SET.include?(attacker.id)
              critical_rate += FRIEND_CRITICAL_BONUS #对野人额外加5%同时1234角色暴击减成
            end
          end
          ###################################################
          for key in $特殊状态增加收到暴击率列表.keys
            if self.state?(key)
              critical_rate += $特殊状态增加收到暴击率列表[key] # 增加受到暴击机率状态
              critical_rate = 0 if critical_rate < 0
            end
          end
          ####原蕾蒂EX
          if self.state?($不会被暴击状态ID)
            critical_rate = 0
          end
        
          # 必杀与普通暴击使用同一计算入口，保留倍率、敌人衰减及转换效果。
          critical_rate=attacker.current_action.critical_hit if attacker.current_action.critical_hit.to_i>0
          if rand(100) < critical_rate
            
            power_bonus = get_power_bonus(attacker)

###這部分是看你要不要設計敵人等級降低暴擊倍率，如果不用直接刪除begin到end這段就好
            #按敌人等级衰减暴击倍数
            if self.is_a?(Game_Enemy)
              bonus_decay = self.level*0.01
              power_bonus-=bonus_decay
              power_bonus=MIN_CRITICAL_BONUS if power_bonus<MIN_CRITICAL_BONUS
            end

            ###
            ####蕾蒂EX
=begin 轉化暴擊傷害為回復量 一樣 不用則刪
            if self.weapon_id == 157
              power_bonus = -2
            end
=end
            if self.state?(90)
              power_bonus = -2
            end
             
             if self.state?(158)
              power_bonus = -1
            end
                          
            self.damage[attacker] *= power_bonus
            self.critical[attacker] = true
           # self.critical_bonus[attacker] = power_bonus
          end        
        end        
        ################################
        ################################
        # 防御修正
        if self.guarding?
          self.damage[attacker] /= 2
        end
      end
   
      # 分散
      if self.damage[attacker].abs > 0
        amp = [self.damage[attacker].abs * 15 / 100, 1].max
        self.damage[attacker] += rand(amp+1) + rand(amp+1) - amp
      end
      ##################################

      if attacker.element_set.include?(63) #如果是非致命技能
      @force_alive = $game_temp.action_turn #本回合强制生存
      end
    ####################################
      #技能打断
      if attacker.element_set.include?(64) and $scene.is_a?(Scene_Battle)
        $scene.skill_reset(self)
      end
    #####################################

      # 第二命中判定
      eva = 8 * self.agi / attacker.dex + self.eva
      hit = self.damage[attacker] < 0 ? 100 : 100 - eva
      hit = self.cant_evade? ? 100 : hit
      hit_result = (rand(100) < hit)
    end
    # 命中の場合
    if (hit_result == true or attacker.state?(ABSOLUTE_HIT_STATE))
      # 若在“魔法盾”狀態則應用“魔法盾”效果
      # 若傷害為正數
      if self.damage[attacker] > 0 and not atk == 0
        mana_shield_effect(attacker) if self.state?(2000000000)
        mana_shield_effect2(attacker) if self.state?(20)
        mana_shield_effect2(attacker) if self.state?(43000000)
      end
      # 若在“生命链接”狀態則應用“靈魂鏈接”效果
      soul_link_effect(attacker) if self.state?(SOUL_LINK_STATE)
      
      if self.is_soul_link_state?
        scope = attacker.current_action.scope_force
        if scope == 0 or scope == 1 or scope == 3 or scope == 7 or scope == 5 or scope == 9 or scope == 10 or scope == 11 #### 只对单体技能
          if attacker.jumps == 0 #对跳转攻击无效
            if self.is_a?(Game_Actor) #只对己方有效
              soul_link_effect(attacker)
            else
              self.damage[attacker] -= (self.damage[attacker].abs/2)
            end
          end
        end
      end
      #=============================================================#
      if self.state?(90) and self.damage[attacker] >= 50
        self.damage[attacker] = 50
      end
       if self.state?(402) and self.damage[attacker]>=1#限制伤害油库里
        self.damage[attacker] = 1
      end  

      # ステート衝撃解除
      london_damage_shock(attacker) # 庇护时延迟受伤解除判定
      # HP からダメージを減算
      # ステート変化
      @state_changed = false
      states_plus(attacker, attacker.plus_state_set)
      states_minus(attacker, attacker.minus_state_set)
    # ミスの場合
    else
      # ダメージに "Miss" を設定
      self.damage[attacker] = "Miss"
      # クリティカルフラグをクリア
      self.critical[attacker] = false
    end
    # メソッド終了
    return true
  end
  #--------------------------------------------------------------------------
  # ● スキルの効果適用
  #     user  : スキルの使用者 (バトラー)
  #     skill : スキル
  #--------------------------------------------------------------------------
def skill_effect(user, skill)
    @london_shock_pending = false
    # クリティカルフラグをクリア
    self.critical[user] = false
    state_p[user] = []
    state_m[user] = []
    # 在伤害、打断咏唱及异常状态计算前返回，避免Miss仍触发附带效果。
    if chant_absolute_evade?(user, skill)
      self.damage[user] = "Miss"
      self.damage_sp[user] = nil
      self.recover_hp[user] = 0
      self.recover_sp[user] = 0
      return false
    end
    # スキルの効果範囲が HP 1 以上の味方で、自分の HP が 0、
    # またはスキルの効果範囲が HP 0 の味方で、自分の HP が 1 以上の場合
    if ((skill.scope == 3 or skill.scope == 4) and self.hp == 0)
      return false
    end
    # 有効フラグをクリア
    effective = false
    # コモンイベント ID が有効の場合は有効フラグをセット
    effective |= skill.common_event_id > 0
    
    # ============================================================
    # 第一命中判定（灵巧修正 + 状态修正）
    # ============================================================
    hit = skill.hit
    id = skill.id
    # 灵巧修正：每10点灵巧 +1%命中
    hit += user.dex / 10.0
    # 状态修正
    hit *= user.hit_bonus
    # ============================================================
    
    # ============================================================
    # 伤害计算
    # ============================================================
    # 威力を計算
    power = skill.power(user) + user.atk * skill.atk_f / 100
    if power > 0
      power -= self.pdef * skill.pdef_f / 200
      power -= self.mdef * skill.mdef_f / 200
      power = [power, MIN_PENETRATION_POWER].max
    end
    # 倍率を計算
    rate = 20
    rate += (user.str * skill.str_f / 100)
    rate += (user.dex * skill.dex_f / 100)
    rate += (user.agi * skill.agi_f / 100)
    rate += (user.int * skill.int_f / 100)
    # 基本ダメージを計算
    self.damage[user] = power * rate / 20
    # 属性修正
    self.damage[user] *= elements_correct(skill.element_set)
    
    #### 取得特殊状态加成
    element_bouns_flag = false
    elements = skill.element_set
    for each in $特殊状态加成列表.keys 
        if user.state?(each.to_i)
          for i in elements
            unless $特殊状态加成列表[each][i.to_i] == nil
              if element_bouns_flag == false
                element_bouns = self.damage[user] * $特殊状态加成列表[each][i.to_i]
                element_bouns_flag = true
              else              
                if element_bouns.abs < (self.damage[user] * $特殊状态加成列表[each][i.to_i]).abs
                  element_bouns = self.damage[user] * $特殊状态加成列表[each][i.to_i]
                end
              end
            end
          end
          if elements.empty?
            unless $特殊状态加成列表[each][0] == nil
              i = 0
             if element_bouns_flag == false
                element_bouns = self.damage[user] * $特殊状态加成列表[each][i.to_i]
                element_bouns_flag = true
              else              
                if element_bouns.abs < (self.damage[user] * $特殊状态加成列表[each][i.to_i]).abs
                  element_bouns = self.damage[user] * $特殊状态加成列表[each][i.to_i]
                end
              end
            end
          end
        end
      end
    if element_bouns_flag == true
      self.damage[user] = element_bouns
    end
    
    ##### 特殊属性受到伤害加成
    element_bonus = 0
    $特殊状态加成列表2.each {|state_id,elements|
      if user.state?(state_id)
        elements.each {|element_id,bonus|
          if self.element_rate(element_id) > 100
            element_bonus+=(bonus-1)
          end
        }
      end
    }
    self.damage[user] *= (1+element_bonus)
    self.damage[user] /= 100
    
    # 绝对回避状态检查
    for each in $绝对回避状态列表
      if self.state?(each) && self.damage[user] > 0
        special_hit = false
      end
    end
    
    # ダメージの符号が正の場合（暴击判定）
    if self.damage[user] > 0
      if user.is_a?(Game_Actor) ^ self.is_a?(Game_Actor)
        critical_rate = get_critical_rate(user)
        
        for key in $特殊状态增加收到暴击率列表.keys
          if self.state?(key)
            critical_rate += $特殊状态增加收到暴击率列表[key]
            critical_rate = 0 if critical_rate < 0
          end
        end
        
        if self.state?($不会被暴击状态ID)
          critical_rate = 0
        end
        
        critical_rate=user.current_action.critical_hit if user.current_action.critical_hit.to_i>0
        if rand(100) < critical_rate
          power_bonus = get_power_bonus(user)
          
          if self.state?(900000000000)
            power_bonus = -2
          end
          if self.state?(158)
            power_bonus = -1
          end
          
          self.damage[user] *= power_bonus
          self.critical[user] = true
        end        
      end
      
      # 防御修正
      if self.guarding?
        self.damage[user] /= 2
      end
    end
    
    # 分散
    if skill.variance > 0 and self.damage[user].abs > 0
      amp = [self.damage[user].abs * skill.variance / 100, 1].max
      self.damage[user] += rand(amp+1) + rand(amp+1) - amp
    end
    
    # 非致命技能
    if skill.element_set.include?(63)
      @force_alive = $game_temp.action_turn
    end
    
    # 技能打断
    if skill.element_set.include?(64) and $scene.is_a?(Scene_Battle)
      $scene.skill_reset(self)
    end
    
# ============================================================
# 第二命中判定（新的回避修正系统）
# ============================================================

# 如果伤害为负数（治疗），必中
hit = self.damage[user] < 0 ? 100 : hit

# 检查是否无法回避（忽视躲闪 / 绝对命中状态）
if self.cant_evade? or user.state?(ABSOLUTE_HIT_STATE)
  hit = 100
  hit_result = true
else
  # 获取回避等级
  eva_level = get_evade(skill.eva_f)
  
  # 命中率减去回避等级
  hit -= eva_level
  hit = 0 if hit < 0
  
  hit_result = (rand(100) < hit)
end
# ============================================================

    # ============================================================
    # 命中判定后的处理
    # ============================================================
    if (hit_result == true or user.state?(ABSOLUTE_HIT_STATE))
      # 若傷害為正數，魔法盾处理
      if self.damage[user] > 0
        if self.state?(200000000000)
          mana_shield_effect(user)
        end
        if self.state?(20)
          mana_shield_effect2(user)
        end
        if self.state?(4300000000)
          mana_shield_effect2(user)
        end
      end
      
      # 灵魂链接
      if self.is_soul_link_state?
        if skill.scope == 1 or skill.scope == 3 or skill.scope == 7 or skill.scope == 5 or skill.scope == 9 or skill.scope == 10 or skill.scope == 11
          if skill.jumps == 0
            if self.is_a?(Game_Actor)
              soul_link_effect(user,1,skill)
            else
              self.damage[user] -= (self.damage[user].abs/2)
            end
          end
        end
      end
      
      # 物理攻击冲击解除
      if skill.power(user) != 0 and skill.atk_f > 0
        london_damage_shock(user) # 只在实际受到本hit伤害时解除
        effective = true
      end
      
      # HP 変動判定
      last_hp = [[self.hp - self.damage[user], self.maxhp].min, 0].max
      
      # 伤害限制
      if self.state?(90) and self.damage[user] >= 50
        self.damage[user] = 50
      end
      if self.state?(111) and self.damage[user] >= 100
        self.damage[user] = 100
      end
      if self.state?(402) and self.damage[user] >= 4
        self.damage[user] = 4
      end
      
      effective |= self.hp != last_hp
      
      # ステート変化
      @state_changed = false
      effective |= states_plus(user, skill.plus_state_set)
      effective |= states_minus(user, skill.minus_state_set)
      
      unless $game_temp.in_battle
        self.damage_effect(user, 1, skill)
      end
      
      # 威力が 0 の場合
      if skill.power(user) == 0
        self.damage[user] = ""
        unless @state_changed
          self.damage[user] = "Miss"
        end
      end
      
    else
      # ミスの場合
      self.damage[user] = "Miss"
    end
    
    # 戦闘中でない場合
    unless $game_temp.in_battle
      self.damage[user] = nil
    end
    
    return effective
  end
end
 #--------------------------------------------------------------------------
  # ● Scales of life
  #--------------------------------------------------------------------------
  def scalesoflife_effect(battler,dhp=0,force=false)
        
    ##生命天平
    
    if self.hp > 0 and self.damage[battler].to_i > 0
      damage = self.damage[battler].to_i
      for state_id in SCALES_OF_LIFE_STATES.keys
        if self.state?(state_id)
          orb_each_level = SCALES_OF_LIFE_STATES[state_id][0]
          remain_orb = orb_each_level*@states_turn[state_id]
          heal = [remain_orb,damage].min
          self.hp += heal
          remain_orb -= heal
          damage -= heal
          remain_orb = 0 if remain_orb<0
          battler_sprite = $scene.get_battler_sprite(self)
          battler_sprite.damage(-heal,false,0)
          @states_turn[state_id]=remain_orb.to_f/orb_each_level
          if remain_orb==0
            remove_state(state_id)
          end
        end
      end
    end
    if self.hp >= self.maxhp and self.damage[battler].to_i < 0
      damage = -self.damage[battler].to_i-dhp
      for state_id in SCALES_OF_LIFE_STATES.keys
        if self.state?(state_id)
          if get_state_maker(state_id) == battler or force
            unless SCALES_OF_LIFE_STATES[state_id][3].nil? or force or !battler.is_a?(Game_Battler)
              next if battler.current_action.skill_id != SCALES_OF_LIFE_STATES[state_id][3]
            end
            dlevel = get_state_maker(state_id).level-SCALES_OF_LIFE_STATES[state_id][2]
            max_orb_turn = $data_states[state_id].hold_turn + dlevel*SCALES_OF_LIFE_STATES[state_id][1]
            max_orb_turn = 1 if max_orb_turn < 1
            orb_each_level = SCALES_OF_LIFE_STATES[state_id][0]
            remain_orb = orb_each_level*@states_turn[state_id]
            max_orb = orb_each_level*$data_states[state_id].hold_turn
            heal = damage
            remain_orb += heal
            dorb = remain_orb-max_orb
            damage = [0,dorb].max
            remain_orb = 0 if remain_orb<0
            @states_turn[state_id]=remain_orb.to_f/orb_each_level
            @states_turn[state_id]=max_orb_turn if @states_turn[state_id]>max_orb_turn
          end
        end
      end
    end
  end


