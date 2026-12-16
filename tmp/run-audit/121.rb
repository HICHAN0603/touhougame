# 追加对象范围 2011 07 10
# 相关脚本：|-RTAB战斗特效 Ver 1.03

#==============================================================================
# ■ Scene_Battle
#==============================================================================
class Scene_Battle
  #------------------------------------------------------------------------------  
# 追加对象范围判断
# 只对单体技能有效
#------------------------------------------------------------------------------  
  TARGET_MINPDEF = "AI最低物防"
  TARGET_MINMDEF = "AI最低魔防"
  TARGET_MINHP =   "AI最低血量"
  TARGET_MINSP =   "AI最低灵量"
  TARGET_MAXBP =   "AI最高战力"
  MULT_TARGETS =   "多重打击"         # 同时攻击n个目标
  TARGET_MAXMDEF = "AI最高魔防"
  TARGET_MAXPDEF = "AI最高物防" 
  #--------------------------------------------------------------------------
  # ● スキルまたはアイテムの対象側バトラー設定
  #     scope : スキルまたはアイテムの効果範囲
  # (武器范围定义必须)特技/道具的范围定义
  #--------------------------------------------------------------------------
  def set_target_correction_actor(battler,hp0 = false)
    # 追加单体技能范围设置
    corrected = false
    rate = battler.current_action.target_correct[XRXS19::TARGET_MINPDEF]
    unless rate.nil?
      if rand(100) < rate
        actor = $game_party.minpdef_target_actor(hp0)
        if actor != nil
          battler.target.push(actor)
          corrected = true
        end         
      end
    end
    rate = battler.current_action.target_correct[XRXS19::TARGET_MINMDEF]
    unless rate.nil?
      if rand(100) < rate
        actor = $game_party.minmdef_target_actor(hp0)
        if actor != nil
          battler.target.push(actor)
          corrected = true 
        end         
      end
    end
    
    rate = battler.current_action.target_correct[XRXS19::TARGET_MAXPDEF]
    unless rate.nil?
      if rand(100) < rate
        actor = $game_party.maxpdef_target_actor(hp0)
        if actor != nil
          battler.target.push(actor)
          corrected = true
        end         
      end
    end
    rate = battler.current_action.target_correct[XRXS19::TARGET_MAXMDEF]
    unless rate.nil?
      if rand(100) < rate
        actor = $game_party.maxmdef_target_actor(hp0)
        if actor != nil
          battler.target.push(actor)
          corrected = true 
        end         
      end
    end

    rate = battler.current_action.target_correct[XRXS19::TARGET_MINHP]
    unless rate.nil?
      if rand(100) < rate
        actor = $game_party.minhp_target_actor(hp0)
        if actor != nil
          battler.target.push(actor)
          corrected = true
        end         
      end
    end
    
    rate = battler.current_action.target_correct[XRXS19::TARGET_MINSP]
    unless rate.nil?
      if rand(100) < rate
        actor = $game_party.minsp_target_actor(hp0)
        if actor != nil
          battler.target.push(actor)
          corrected = true
        end         
      end
    end
    
    rate = battler.current_action.target_correct[XRXS19::TARGET_MAXBP]
    unless rate.nil?
      if rand(100) < rate
        actor = $game_party.maxbp_target_actor(hp0)
        if actor != nil
          battler.target.push(actor)
          corrected = true
        end         
      end
    end
    rate = battler.current_action.target_correct[XRXS19::MULT_TARGETS]
    unless rate.nil?
      actors = $game_party.random_target_actors(rate,hp0,battler.current_action.target_index)
      for actor in actors
        if actor != nil
          battler.target.push(actor)
          corrected = true
        end 
      end     
    end
    return corrected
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
  # ● 确定物防最低角色
  #     hp0 : 限制为 HP 0 的角色
  #--------------------------------------------------------------------------
  def minpdef_target_actor(hp0 = false)
    # 初始化轮流
    roulette = []
    # 循环
    pdef = nil
    for actor in self.actors
      if (not hp0 and actor.exist?) or (hp0)
        if pdef.nil?
          pdef = actor.pdef
        else
          if pdef > actor.pdef
            pdef = actor.pdef
          end
        end
      end
    end
    for actor in self.actors
      # 符合条件的场合
      if (not hp0 and actor.exist?) or (hp0)
        if actor.pdef <= pdef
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
  
  #--------------------------------------------------------------------------
  # ● 确定魔防最低角色
  #     hp0 : 限制为 HP 0 的角色
  #--------------------------------------------------------------------------
  def minmdef_target_actor(hp0 = false)
    # 初始化轮流
    roulette = []
    # 循环
    mdef = nil
    for actor in self.actors
      if (not hp0 and actor.exist?) or (hp0)
        if mdef.nil?
          mdef = actor.mdef
        else
          if mdef > actor.mdef
            mdef = actor.mdef
          end
        end
      end
    end
    for actor in self.actors
      # 符合条件的场合
      if (not hp0 and actor.exist?) or (hp0)
        if actor.mdef <= mdef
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
  
  #--------------------------------------------------------------------------
  # ● 确定物防最高角色
  #     hp0 : 限制为 HP 0 的角色
  #--------------------------------------------------------------------------
  def maxpdef_target_actor(hp0 = false)
    # 初始化轮流
    roulette = []
    # 循环
    pdef = nil
    for actor in self.actors
      if (not hp0 and actor.exist?) or (hp0)
        if pdef.nil?
          pdef = actor.pdef
        else
          if pdef < actor.pdef
            pdef = actor.pdef
          end
        end
      end
    end
    for actor in self.actors
      # 符合条件的场合
      if (not hp0 and actor.exist?) or (hp0)
        if actor.pdef >= pdef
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
  
  #--------------------------------------------------------------------------
  # ● 确定魔防最高角色
  #     hp0 : 限制为 HP 0 的角色
  #--------------------------------------------------------------------------
  def maxmdef_target_actor(hp0 = false)
    # 初始化轮流
    roulette = []
    # 循环
    mdef = nil
    for actor in self.actors
      if (not hp0 and actor.exist?) or (hp0)
        if mdef.nil?
          mdef = actor.mdef
        else
          if mdef < actor.mdef
            mdef = actor.mdef
          end
        end
      end
    end
    for actor in self.actors
      # 符合条件的场合
      if (not hp0 and actor.exist?) or (hp0)
        if actor.mdef >= mdef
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

  
  #--------------------------------------------------------------------------
  # ● 攻击HP最低角色
  #--------------------------------------------------------------------------
  def minhp_target_actor(hp0 = false)
    # 初始化轮流
    roulette = []
    # 循环
    hp = nil
    for actor in self.actors
      if (not hp0 and actor.exist?) or (hp0)
        if hp.nil?
          hp = actor.hp
        else
          if hp > actor.hp
            hp = actor.hp
          end
        end
      end
    end
    for actor in self.actors
      # 符合条件的场合
      if actor.exist?
        if (not hp0 and actor.exist?) or (hp0)
          roulette.push(actor) if hp >= actor.hp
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
  
  #--------------------------------------------------------------------------
  # ● 攻击SP最低角色
  #--------------------------------------------------------------------------
  def minsp_target_actor(hp0 = false)
    # 初始化轮流
    roulette = []
    # 循环
    sp = nil
    for actor in self.actors
      if (not hp0 and actor.exist?) or (hp0)
        if sp.nil?
          sp = actor.sp
        else
          if sp > actor.sp
            sp = actor.sp
          end
        end
      end
    end
    for actor in self.actors
      # 符合条件的场合
      if actor.exist?
        if (not hp0 and actor.exist?) or (hp0)
          roulette.push(actor) if sp >= actor.sp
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

  
  #--------------------------------------------------------------------------
  # ● 确定战斗力最强角色，通过魔力和力量决定
  #     hp0 : 限制为 HP 0 的角色
  #--------------------------------------------------------------------------
  def maxbp_target_actor(hp0 = false)
    # 初始化轮流
    roulette = []
    # 循环
    bp = nil
    for actor in self.actors
      if (not hp0 and actor.exist?) or (hp0)
        if bp.nil?
          bp = actor.atk+actor.str+actor.int+actor.dex
        else
          ubp = actor.atk+actor.str+actor.int+actor.dex
          if bp < ubp
            bp = ubp
          end
        end
      end
    end
    for actor in self.actors
      # 符合条件的场合
      if (not hp0 and actor.exist?) or (hp0)
        ubp = actor.atk+actor.str+actor.int+actor.dex
        if ubp >= bp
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
  
  #--------------------------------------------------------------------------
  # ● 对像角色的随机确定
  #     hp0 : 限制为 HP 0 的角色
  #--------------------------------------------------------------------------
  def random_target_actors(count, hp0 = false, first_target_index=nil)
    # 初始化轮流
    roulette = []
    # 循环
    return roulette if count <= 0 
    first_target=nil
    if !first_target_index.nil?
      first_target = self.actors[first_target_index]
    end
    for actor in self.actors
      # 符合条件的场合
      if (not hp0 and actor.exist?) or (hp0)
        roulette.push(actor)
      end
    end
    while roulette.size > count
    # 转轮盘赌，决定角色
      roulette.delete_at(rand(roulette.size))
    end
    #保证第一目标被打
    if !first_target.nil? and !roulette.include?(first_target)
      roulette.delete_at(rand(roulette.size))
      roulette.push(first_target)
    end
    return roulette
  end
end