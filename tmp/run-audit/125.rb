# 处理战斗系效果的函数库

module Talent #战斗系
module_function

  #--------------------------------------------------------------------------
  # ● 侵掠如火效果
  #     actor : 技能使用角色
  #--------------------------------------------------------------------------
  def 魔理沙的侵掠如火(actor)
    for state_id in TALENTS_INT_TO_DEX.keys
      if actor.state?(state_id)
        value = TALENTS_INT_TO_DEX[state_id]
        return (actor.inherent_int*(value)) 
      end
    end
    return 0
  end

  #--------------------------------------------------------------------------
  # ● 炽热御制效果,返回物理防御力的修正率
  #     actor : 技能使用角色
  #--------------------------------------------------------------------------
  def 魔理沙炽热御制物理防御力修正(actor)
    #魔理沙EX
    if actor.weapon_id==154
      return (-0.5)# 每次发动攻击时无视目标的10% 20% 30%的物理防御力
    end
    return 0
  end  
  
  #--------------------------------------------------------------------------
  # ● 侵掠如火效果
  #     actor : 技能使用角色
  #--------------------------------------------------------------------------
  def 蕾蒂希亚的侵掠如火STR(actor)
    for state_id in TALENTS_DEX_TO_STR.keys
      if actor.state?(state_id)
        value = TALENTS_DEX_TO_STR[state_id]
        return (actor.inherent_dex*(value)) 
      end
    end
    return 0
  end
  
  #--------------------------------------------------------------------------
  # ● 侵掠如火效果
  #     actor : 技能使用角色
  #--------------------------------------------------------------------------
  def 蕾蒂希亚的侵掠如火AGI(actor)
    for state_id in TALENTS_DEX_TO_AGI.keys
      if actor.state?(state_id)
        value = TALENTS_DEX_TO_AGI[state_id]
        return (actor.inherent_dex*(value)) 
      end
    end
    return 0
  end
  
  #--------------------------------------------------------------------------
  # ● 侵掠如火效果
  #     actor : 技能使用角色
  #--------------------------------------------------------------------------
  def 村纱水蜜的侵掠如火AGI(actor)
    for state_id in TALENTS_DEX_TO_AGI.keys
      if actor.state?(state_id)
        value = TALENTS_DEX_TO_AGI[state_id]
        return (actor.inherent_dex*(value)) 
      end
    end
    return 0
  end
  
  #--------------------------------------------------------------------------
  # ● 侵掠如火效果
  #     actor : 技能使用角色
  #--------------------------------------------------------------------------
  def 村纱水蜜的侵掠如火STR(actor)
    for state_id in TALENTS_DEX_TO_AGI.keys
      if actor.state?(state_id)
        value = TALENTS_DEX_TO_AGI[state_id]
        return (actor.inherent_dex*(value)) 
      end
    end
    return 0
  end  
  
  #--------------------------------------------------------------------------
  # ● 脉冲之星暴击率修正，返回暴击率修正率
  #     actor : 技能使用角色
  #--------------------------------------------------------------------------
  def 梅莉脉冲之星暴击率修正(actor)
    plus = 0
    if actor.state?(173) #境界力173
      plus = actor.states_turn[173]
    end
    return plus
  end
  
  #--------------------------------------------------------------------------
  # ● 衣玖不动如山伤害修正，返回伤害修正率
  #     actor : 敌方角色
  #     battler: 被攻击角色
  #     skill : 使用的技能
  #--------------------------------------------------------------------------
  def 衣玖不动如山伤害修正(actor,battler,skill)
    if battler.weapon_id == 75 #衣玖EX
      rate = 50
      if rand(100) < rate
        battler.at += (100) * battler.maxat / 100 
        # 受到攻击时有50%的几率增加100AT。
        battler.atp = 100 * battler.at / battler.maxat
        battler.animation.push([121,true]) # 集中动画
      end
    end
  end   
  #--------------------------------------------------------------------------
  # ● 脉冲之星行动效果
  #     actor : 技能使用角色
  #     battler : 目标角色
  #--------------------------------------------------------------------------
  def 美铃脉冲之星行动效果(actor)
    #美铃EX
#    if battler.weapon_id==134
      #battler.add_state(408)
    #end
  end 
  #--------------------------------------------------------------------------
  # ● 脉冲之星暴击率修正，返回暴击率修正率
  #     actor : 技能使用角色
  #--------------------------------------------------------------------------
  def 美铃脉冲之星暴击率修正(actor)
    plus = 0
    if actor.state?(230) 
      plus = actor.states_turn[230]*5
    end
    return plus
  end   
  
  #--------------------------------------------------------------------------
  # ● 椛椛防御强化
  #     actor : 角色
  #--------------------------------------------------------------------------
  def 椛椛防御强化(actor)
    if actor.state?(412) ##椛椛buff
      momiji = 0
      momiji_maxhp = actor.maxhp
      i = 100
      loop do
        if momiji_maxhp >= i
          momiji_maxhp -= i
          momiji += 1
          i += 1
        else
          break
        end
      end
      return momiji
    else
      return 0
    end
  end   
  
  #--------------------------------------------------------------------------
  # ● 枫之守护，恢复SP
  #     actor : 攻击方
  #--------------------------------------------------------------------------
  def 枫之守护SP吸收效果(actor,battler,damage)
    if battler.state?(414)
      sp_delta = (1 * damage).round
      battler.damage_sp[actor] = 0 if  battler.damage_sp[actor].nil?
      battler.damage_sp[actor] -= sp_delta
      battler.sp += sp_delta
      # 当受到敌人攻击后，将恢复相当于本次伤害100%的灵力
    end
  end
  #--------------------------------------------------------------------------
  # ● 大魔炮宣言修正
  #--------------------------------------------------------------------------
  
#==============================================================================
# ★ 霍青娥伤害转移效果
#     当青娥受到伤害时，50%概率转移给宫古芳香
#==============================================================================

def 青娥伤害转移效果(actor, battler, skill)
  # 只在战斗中生效
  return unless $scene.is_a?(Scene_Battle)
  
  # ★ 配置区 ★
  青娥_ID = 103
  芳香_ID = 104
  转移概率 = 50
  转移动画ID = 1782
  # ★ 配置区结束 ★
  
  # 判断：被攻击者是否是青娥
  return unless battler.is_a?(Game_Enemy)
  return unless battler.id == 青娥_ID
  
  # 判断：芳香是否还活着
  芳香 = nil
  for enemy in $game_troop.enemies
    if enemy.id == 芳香_ID && enemy.exist? && !enemy.dead?
      芳香 = enemy
      break
    end
  end
  return if 芳香.nil?
  
  # 50% 概率转移
  if rand(100) < 转移概率
    # ★ 参照紫妈荆棘效果的写法：battler.damage[actor].to_i ★
    转移伤害 = battler.damage[actor].to_i
    
    # 伤害为0则不转移
    return if 转移伤害 == 0
    
    # 芳香扣血（和荆棘效果完全相同的写法）
    芳香.hp -= 转移伤害
    
    # 显示芳香受到的伤害数字（参照花妈寄生效果）
    芳香精灵 = $scene.get_battler_sprite(芳香)
    芳香精灵.damage(转移伤害, false, 0) if 芳香精灵
    
    # 播放转移动画
    if 转移动画ID > 0
      芳香.animation.push([转移动画ID, true])
    end
    
    # 刷新状态窗口
    $scene.status_refresh(芳香) if $scene.respond_to?(:status_refresh)
    
    # 青娥不受伤害（将青娥的伤害设为0）
    battler.damage[actor] = 0
  end
end
  #--------------------------------------------------------------------------
  # ● CE紫妈荆棘效果
  #     actor : 攻击方,battler : 敌方,skill : 技能
  #--------------------------------------------------------------------------
  def 紫妈荆棘效果(actor,battler,skill)
    if battler.state?(220000) # 如果目标有荆棘状态
      return unless $scene.is_a?(Scene_Battle)
      #return if battler.is_a?(Game_Actor) #打自己人无效

      drain_point = battler.damage[actor].to_i * 0.02
      recover_point = battler.damage[actor].to_i * 0.125 * (-1)
      link_mates = []
      link_mates.push(actor)

      for link_actor in $game_party.actors
        if link_actor.exist? and !link_actor.dead? and link_actor != actor
          link_mates.push(link_actor) unless link_mates.include?(link_actor)
        end
        if link_actor.hidden and !link_actor.dead? and link_actor != actor
          link_mates.push(link_actor) unless link_mates.include?(link_actor)
          recover_point *= 2
        end
      end

      damage_avg = (drain_point/link_mates.size).round
      for link_actor in link_mates
        link_actor.damage[actor] = 0 if link_actor.damage[actor] == nil

        link_actor.hp -= damage_avg 
        battler_sprite = $scene.get_battler_sprite(link_actor)
        battler_sprite.damage(damage_avg,false,0)
        if link_actor.hidden
          battler.damage[actor] = 0 if battler.damage[actor] == nil
          battler.hp -= recover_point.round
          battler_sprite = $scene.get_battler_sprite(battler)
          battler_sprite.damage(recover_point.round,false,0)
        end
        link_actor.animation.push([1380,true])
        $scene.status_refresh(link_actor)

        
        #if link_actor.damage[actor] == 0
        #  link_actor.damage[actor] = nil
        #end
      end

    end
    
    if battler.state?(7600000) # 如果目标有荆棘状态
      return unless $scene.is_a?(Scene_Battle)
      #return if battler.is_a?(Game_Actor) #打自己人无效

      drain_point = battler.damage[actor].to_i * 0.002
      recover_point = battler.damage[actor].to_i * 0.0125 * (-1)
      link_mates = []
      link_mates.push(actor)

      for link_actor in $game_party.actors
        if link_actor.exist? and !link_actor.dead? and link_actor != actor
          link_mates.push(link_actor) unless link_mates.include?(link_actor)
        end
        if link_actor.hidden and !link_actor.dead? and link_actor != actor
          link_mates.push(link_actor) unless link_mates.include?(link_actor)
          recover_point *= 2
        end
      end

      damage_avg = (drain_point/link_mates.size).round
      for link_actor in link_mates
        link_actor.damage[actor] = 0 if link_actor.damage[actor] == nil

        link_actor.hp -= damage_avg 
        battler_sprite = $scene.get_battler_sprite(link_actor)
        battler_sprite.damage(damage_avg,false,0)
        if link_actor.hidden
          battler.damage[actor] = 0 if battler.damage[actor] == nil
          battler.hp -= recover_point.round
          battler_sprite = $scene.get_battler_sprite(battler)
          battler_sprite.damage(recover_point.round,false,0)
        end
        link_actor.animation.push([1489,true])
        $scene.status_refresh(link_actor)

        
        #if link_actor.damage[actor] == 0
        #  link_actor.damage[actor] = nil
        #end
      end

    end
  end
   #--------------------------------------------------------------------------
  # ● 花妈寄生效果
  #--------------------------------------------------------------------------
  def 花妈寄生效果(actor,battler,skill)
    if actor.state?(210) # 如果目标有荆棘状态
      return unless $scene.is_a?(Scene_Battle)

      drain_point = battler.damage[actor].to_i * 0.01
      drain_point_sp = battler.damage[actor].to_i * 0.005
      recover_point = battler.damage[actor].to_i * 0.2 * (-1)
      recover_point_sp = battler.damage[actor].to_i * 0.02 * (-1)
      link_mates = []
      link_mates.push(actor)

      for link_actor in link_mates
        link_actor.damage[actor] = 0 if link_actor.damage[actor] == nil

        link_actor.hp -= drain_point 
        battler_sprite = $scene.get_battler_sprite(link_actor)
        battler_sprite.damage(drain_point,false,0)
        link_actor.sp -= drain_point_sp
        battler_sprite = $scene.get_battler_sprite(link_actor)
        battler_sprite.damage(drain_point_sp,false,1)
        
          battler.damage[actor] = 0 if battler.damage[actor] == nil
          battler.hp -= recover_point.round
          battler_sprite = $scene.get_battler_sprite(battler)
          battler_sprite.damage(recover_point.round,false,0)
          battler.sp -= recover_point_sp.round
          battler_sprite = $scene.get_battler_sprite(battler)
          battler_sprite.damage(recover_point_sp.round,false,1)

        link_actor.animation.push([414,true])
        $scene.status_refresh(link_actor)
      end
    end
  end
end
#--------------------------------------------------------------------------