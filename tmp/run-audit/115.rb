
class Scene_Battle
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 5 : ダメージ表示)
  #--------------------------------------------------------------------------
  alias :update_phase4_step5_old :update_phase4_step5 unless
    method_defined? :update_phase4_step5_old
  def update_phase4_step5(battler)
    update_phase4_step5_old(battler)
      if $soul_link_mates != nil
        for i in $soul_link_mates
          unless i.damage[battler].nil?
            i.state_p[battler] = []
            i.state_m[battler] = []
            i.damage_pop[battler] = true
            i.damage_effect(battler, $soul_link_item, $soul_link_skill)
            status_refresh(i)
          end
        end
      end
  end
end
