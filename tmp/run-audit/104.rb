class Game_Battler
  ########################################################
  attr_accessor :parry_flag #格挡中标记
  attr_accessor :parry_hit_flag #击中标记
  attr_accessor :parry_rate #格挡伤害百分比
  
  #--------------------------------------------------------------------------
  # ● ダメージ演算
  #--------------------------------------------------------------------------
  alias parry_damage_effect_zunk20100808 damage_effect
  def damage_effect(battler, item)
    @london_guarded_hit = false
    unless self.damage[battler].class == String
      is_physics=true
      if battler.current_action.kind == 1
        skill = $data_skills[battler.current_action.skill_id]
        if skill.atk_f == 0
          is_physics=false
        end
      end
      if @parry_hit_flag != true
        make_parry 
      end
      if item != 2      
        self.damage[battler] = 0 if self.damage[battler].nil?
        if @parry_flag
          for key in 0...@parry_type.size
            can_parry = false 
            if @parry_type[key][0] == 1 and self.damage[battler] < 0 #格挡补血
              can_parry = true
            elsif @parry_type[key][0] == 2 and self.damage[battler] != 0 #全部格挡
              can_parry = true
            elsif @parry_type[key][0].nil? or @parry_type[key][0] == 0
              if self.damage[battler] > 0 #默认只格挡伤害
                can_parry = true
              end
            end
            if can_parry
              unless @parry_type[key][1].to_i == 0
                if is_physics and @parry_type[key][1]==1
                  can_parry = false
                end
                if !is_physics and @parry_type[key][1]==2
                  can_parry = false
                end
              end
            end
            if can_parry
              origin_damage = self.damage[battler]
              self.animation.push([@parry_ani[key],true]) unless @parry_ani[key] == nil
              self.damage[battler] = (self.damage[battler]*@parry_rate[key]/100).round
              #格挡特殊效果
              unless @parry_effect[key].nil?
                case @parry_effect[key]
                when "GOLD_TO_DAMAGE"
                  #剩余的伤害转换成金钱抵消
                  lose_money = (origin_damage*(1-@parry_rate[key]/100)).round
                  if $game_party.gold >= lose_money
                    $game_party.lose_gold(lose_money)
                    #print"log: #{battler.name} SM #{self.name}\ngold lost: #{lose_money}\nall gold is: #{$game_party.gold}"
                  end
                when "DAMAGE_TO_GOLD"
                  #伤害的5%转化为金钱
                  actual_gain = (origin_damage*0.25).round
                  $game_party.gain_gold(actual_gain)
                  #print"log: #{battler.name} SM #{self.name}\ngold gain: #{origin_damage}\nall gold is: #{$game_party.gold}"
                end
              end
            end
          end
        end
      else
        if @parry_flag
          for key in 0...@parry_type.size
            can_parry = false      
            if @parry_type[key][0] == 1 and self.recover_hp[battler] > 0 #格挡补血
              can_parry = true
            elsif @parry_type[key][0] == 2 and self.recover_hp[battler] != 0 #全部格挡
              can_parry = true
            elsif @parry_type[key][0].nil? or @parry_type[key][0] == 0
              if self.recover_hp[battler] < 0 #默认只格挡伤害
                can_parry = true
              end
            end
            if can_parry
              self.animation.push([@parry_ani[key],true]) unless @parry_ani[key] == nil
              self.recover_hp[battler] = (self.recover_hp[battler]*@parry_rate[key]/100).round
              self.damage[battler] = - self.recover_hp[battler]
            end
          end
        end
      end
    end
    # 格挡结算完毕后才转移最终伤害；治疗、道具和持续伤害不进入庇护。
    london_transfer_damage(battler, item)
    if @london_shock_pending && !@london_guarded_hit &&
       (item == 0 || item == 1) && self.damage[battler].is_a?(Numeric) && self.damage[battler] > 0
      remove_states_shock
    end
    @london_shock_pending = false
    parry_damage_effect_zunk20100808(battler, item)
    # 本hit附带状态仍交给原目标；爱丽丝若已死亡，避免刚附加的伦敦残留。
    LondonShelter.release_if_dead(LondonShelter.alice)
    
  end
  
end