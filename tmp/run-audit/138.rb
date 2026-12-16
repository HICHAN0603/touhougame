# 嘲讽效果 Zunk 2010 08 10

TAUNT_STATE_ID = [51,29,148]
# 有嘲讽效果的状态id列表，所有随机选择都会落到有嘲讽效果的敌人/队员身上 


#==============================================================================
# ■ Game_BattleAction
#------------------------------------------------------------------------------
# 　处理行动 (战斗中的行动) 的类。这个类在 Game_Battler 类
# 的内部使用。
#==============================================================================

class Game_BattleAction
  #--------------------------------------------------------------------------
  # ● 随机目标 (角色用)
  #--------------------------------------------------------------------------
  def decide_random_target_for_actor
    # 效果范围的分支
    if for_one_friend_hp0?
      battler = $game_party.random_target_actor_hp0
    elsif for_one_friend?
      battler = $game_party.random_target_actor
    else
      battler = $game_troop.random_target_enemy(false,true)
    end
    # 对像存在的话取得索引、
    # 对像不存在的场合下清除行动
    if battler != nil
      @target_index = battler.index
    else
      clear
    end
  end
  #--------------------------------------------------------------------------
  # ● 随机目标 (敌人用)
  #--------------------------------------------------------------------------
  def decide_random_target_for_enemy
    # 效果范围的分支
    if for_one_friend_hp0?
      battler = $game_troop.random_target_enemy_hp0
    elsif for_one_friend?
      battler = $game_troop.random_target_enemy
    else
      battler = $game_party.random_target_actor(false,true)
    end
    # 对像存在的话取得索引、
    # 对像不存在的场合下清除行动
    if battler != nil
      @target_index = battler.index
    else
      clear
    end
  end
end


#==============================================================================
# ■ Game_Party
#------------------------------------------------------------------------------
# 　处理同伴的类。包含金钱以及物品的信息。本类的实例
# 请参考 $game_party。
#==============================================================================

class Game_Party
  
  #--------------------------------------------------------------------------
  # ● 对像角色的随机确定
  #     hp0 : 限制为 HP 0 的角色
  #--------------------------------------------------------------------------
  def random_target_actor(hp0 = false, taunt_valid = false)
    # 初始化轮流
    roulette = []
    random_battlers = []
    
    if taunt_valid
      @taunt_battlers = []
      for battler in self.actors
        if (not hp0 and battler.exist?) or (hp0 and battler.hp0?)
          for state_id in TAUNT_STATE_ID
            if battler.state?(state_id)
              @taunt_battlers.push(battler)
              break
            end
          end
        end
      end
      if @taunt_battlers.empty?
        random_battlers = self.actors
      else
        random_battlers = @taunt_battlers
      end
    else
      random_battlers = self.actors
    end
    # 循环
    for actor in random_battlers
      # 符合条件的场合
      if (not hp0 and actor.exist?) or (hp0 and actor.hp0?)
        # 获取角色职业的位置 [位置]
        
        position = $data_classes[actor.class_id].position
        # 前卫的话 n = 4、中卫的话 n = 3、后卫的话 n = 2
        n = 4 - position
        
          if actor.state?(905)#燕行阵
          n = 8
          elsif actor.state?(906)#进矢阵
          n = 10
          elsif actor.state?(907)#逆矢阵
          n = 1
          elsif actor.state?(910)#哨兵
          n = 20
          elsif actor.state?(913)#守护
          n = 0
          end
        
        # 添加角色的轮流 n 回
        n.times do
          roulette.push(actor)
        end
      end
    end
    # 轮流大小为 0 的情况
    if roulette.size == 0
      return nil
    end
    # 转轮盘赌，决定角色
    return roulette[rand(roulette.size)]
  end

end



#==============================================================================
# ■ Game_Troop
#------------------------------------------------------------------------------
# 　处理队伍的类。本类的实例请参考 $game_troop で参照さ
# $game_troop。
#==============================================================================

class Game_Troop
  #--------------------------------------------------------------------------
  # ● 对像敌人的随机确定
  #     hp0 : 限制 HP 0 的敌人
  #--------------------------------------------------------------------------
  def random_target_enemy(hp0 = false, taunt_valid = false)
    # 初始化轮流
    roulette = []
    random_battlers = []
    #p "随机目标"
    if taunt_valid
      @taunt_battlers = []
      for battler in @enemies
        
        if (not hp0 and battler.exist?) or (hp0 and battler.hp0?)
          for state_id in TAUNT_STATE_ID
            if battler.state?(state_id)
              @taunt_battlers.push(battler)
              break
            end
          end
        end
      end
      if @taunt_battlers.empty?
        random_battlers = @enemies
      else
        
        random_battlers = @taunt_battlers
      end
    else
      random_battlers = @enemies
    end
    # 循环
    for enemy in random_battlers
      # 条件符合的情况下
      
      if (not hp0 and enemy.exist?) or (hp0 and enemy.hp0?)
        # 添加敌人到轮流
        roulette.push(enemy)
      end
    end
    # 轮流尺寸为 0 的情况下
    if roulette.size == 0
      return nil
    end
    # 转轮盘赌，决定敌人
    return roulette[rand(roulette.size)]
  end

end

