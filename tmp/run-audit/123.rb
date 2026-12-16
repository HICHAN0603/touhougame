# ▼▲▼ XRXS27. 特殊効果 SuperEX「魔法反射」 ver.1.03 ▼▲▼
# by 桜雅 在土, clum-sea

#==============================================================================
# □ カスタマイズポイント
#==============================================================================
class Scene_Battle
  MAGIC_REFREX_STATE_NAME         = "境界"   # 「魔法反射」状态名
  NONMAGIC_REFREX_STATE_ID        =  56  # 「物理反射」状态ID
  MAGIC_REFREX_ANIMATION_ID       =  27          # 　魔法反射的动画ID
  NONMAGIC_REFREX_ANIMATION_ID     =  27         # 　物理反射的动画ID
  REFREX_PENETRATION_ELEMENT_NAME = "贯通"   # 「反射貫通」属性名
end
class Scene_Battle
  #--------------------------------------------------------------------------
  # ○ スキルが魔法であるかどうか
  #--------------------------------------------------------------------------
  def skill_is_a_magic?(skill)
    return false unless skill.is_a?(RPG::Skill)
    return (skill.int_f > skill.str_f)
  end
end

#=============================================================================
# ◇ 「魔法反射」ステート by 桜雅 在土
#=============================================================================
class Scene_Battle
  #--------------------------------------------------------------------------
  # ● スキルまたはアイテムの対象側バトラー設定
  #--------------------------------------------------------------------------
  alias xrxs_magic_refrex_set_target_battlers set_target_battlers
  def set_target_battlers(scope,battler)
    xrxs_magic_refrex_set_target_battlers(scope,battler)
    # スキル使用時
    if battler.current_action.kind == 1
      # 魔法である場合
      if skill_is_a_magic?(@skill)
        element_id = get_refrex_penetration_id
        # スキルに反射貫通が付加されているか。
        skill_state_penetration(@skill, element_id, battler)
        if battler.penetration != true
          # 検索
          for target in battler.target.dup
            # 魔法反射ステートにかかっているか？
            state_id = get_magical_refrex_id
            is_magic = skill_is_a_magic?(@skill)
            if target.is_a?(Game_Actor) or target.is_a?(Game_Enemy)
            if (is_magic and state_id != nil and target.state?(state_id))
              # 反射---
              target.refrexed = true
              battler.target.delete(target)
              unless battler.target.include?(battler)
                battler.target.push(battler)
              end
              # ---反射の設定完了
            end
            end #if target
          end
        end
      end
    end
    
    # スキル使用時
    if battler.current_action.kind == 1 or (battler.current_action.kind == 0 and battler.current_action.basic == 0)
      # 魔法である場合
      if battler.current_action.kind == 1 
        nonmagic = !skill_is_a_magic?(@skill)
      else
        nonmagic = true
      end
      if nonmagic
          # 検索
          for target in battler.target.dup
            # 魔法反射ステートにかかっているか？
            state_id = get_magical_refrex_id
            unless target == nil or($game_troop.enemies.size == 0)
            if target.is_a?(Game_Actor) or target.is_a?(Game_Enemy)
            if target.state?(NONMAGIC_REFREX_STATE_ID)
              # 反射---
              target.refrexed = 1
              battler.target.delete(target)
              unless battler.target.include?(battler)
                battler.target.push(battler)
              end
              # ---反射の設定完了
            end
            end
            end #nil
          end
      end
    end
    
  end
  #--------------------------------------------------------------------------
  # ● スキルに反射貫通属性が付加されているか
  #--------------------------------------------------------------------------
  def skill_state_penetration(skill, element_id, user)
    if skill.element_set.include?(element_id)
      # 反射フラグリセット
      user.refrexed = false
      # 貫通フラグをセット
      user.penetration = true
    end
  end
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 4 : 対象側アニメーション)
  #--------------------------------------------------------------------------
  alias xrxs_magic_refrex_update_phase4_step4 update_phase4_step4
  def update_phase4_step4(battler)
    # 対象側アニメーション
    xrxs_magic_refrex_update_phase4_step4(battler)
    # 魔法反射(貫通しない場合)
    for target in $game_party.actors + $game_troop.enemies - battler.target
      next if target.refrexed == nil or target.refrexed == false
    #  target.animation_id = MAGIC_REFREX_ANIMATION_ID
    #  target.animation_hit = (target.damage != "Miss")
    if target.refrexed == true
      target.animation.push([MAGIC_REFREX_ANIMATION_ID,
                                          (target.damage[battler] != "Miss")])
    else
      target.animation.push([NONMAGIC_REFREX_ANIMATION_ID,
                                          (target.damage[battler] != "Miss")])                
      end
      # 反射フラグリセット
      target.refrexed = false
    end
    for target in battler.target
      # 反射フラグリセット
      target.refrexed = false
    end
    # 貫通フラグリセット
    battler.penetration = false
  end
  #--------------------------------------------------------------------------
  # ○ 魔法反射ステートのID取得
  #--------------------------------------------------------------------------
  def get_magical_refrex_id
    if @xrxs27_magic_refrex_state_id == nil
      result = nil
      for i in 1 ... $data_states.size
        if $data_states[i].name[/\A#{MAGIC_REFREX_STATE_NAME}\Z/]
          result = $data_states[i].id
          break
        end
      end
      @xrxs27_magic_refrex_state_id = result
    end
    return @xrxs27_magic_refrex_state_id
  end
  #--------------------------------------------------------------------------
  # ○ 反射貫通属性のID取得
  #--------------------------------------------------------------------------
  def get_refrex_penetration_id
    if @xrxs27_refrex_penetration_element_id == nil
      result = nil
      for i in 1 ... $data_system.elements.size
        if $data_system.elements[i] == REFREX_PENETRATION_ELEMENT_NAME
          result = i
          break
        end
      end
      @xrxs27_refrex_penetration_element_id = result
    end
    return @xrxs27_refrex_penetration_element_id
  end
end
#==============================================================================
# ■ Game_Battler
#==============================================================================
class Game_Battler
  attr_accessor :refrexed
  attr_accessor :penetration
end

