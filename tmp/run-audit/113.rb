# 本脚本请紧接在 |-RTAB 公共事件 脚本后面

# 和|-RTAB 公共事件的行动反馈部分类似，不过这里会返回任意行动的信息

#==============================================================================
# ■ Scene_Battle (分割定義 4)
#------------------------------------------------------------------------------
# 　バトル画面の処理を行うクラスです。
#==============================================================================
# アニメに強さ０のフラッシュが存在した場合、
# 赤：倍率 緑：＋スキル?アイテムID でダメージ計算を行う。


class Scene_Battle  
  
  
  $最近行动的角色ID = nil #### 最近一个行动的角色id。
                              #### 为了表示区别，敌人角色的ID是负数。比如原来id为13的敌人在此记为-13
  
  $最近行动的角色站位排序 = nil 
                              #### 最近一个行动的角色的站位排序
                              #### 为了表示区别，敌人角色的站位是负数

  $最近行动的角色行动 = nil                            
                              #### 最近一个行动的角色所发动的行动
                              #### 这是一个Game_BattleAction对象
                              
  $最近行动的行动属性 = [] 
                              #### 这是一个数组
                              
                          
 #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 6 : リフレッシュ)
  #--------------------------------------------------------------------------
  alias property_update_phase4_step6_zunk2010912 update_phase4_step6
  def update_phase4_step6(battler)
    property_update_phase4_step6_zunk2010912(battler)
      if battler.is_a?(Game_Enemy) #### 敌人的id做成负数
        $最近行动的角色ID = -battler.id 
        $最近行动的角色站位排序 = -$game_troop.ordinal(battler)
      else
        $最近行动的角色ID = battler.id
        $最近行动的角色站位排序 = $game_party.ordinal(battler)
      end
      $最近行动的角色行动 = battler.current_action.clone #记录角色行动
      $最近行动的行动属性 = []
      case battler.current_action.kind
        when 0 #普攻
          $最近行动的行动属性 = battler.element_set
        when 1 #技能
          $最近行动的行动属性 = $data_skills[battler.current_action.skill_id].element_set
        when 2 #物品
          $最近行动的行动属性 = $data_items[battler.current_action.item_id].element_set
      end
    end
    
  end