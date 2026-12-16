# ▼▲▼ XRXS27. 特殊効果 SuperEX「リレイズ」 ▼▲▼
# by シムナフ

#==============================================================================
# □ カスタマイズポイント
#==============================================================================
class Game_Battler
  RERAISE_STATE_NAME            = "重生"  # 「自动复活」状态名
end
class Scene_Battle
  RERAISE_STATE_NAME            = "重生"   # 「自动复活」状态名
  RERAISE_HP                    =  1          # 「自动复活」复活时的HP 
  RERAISE_HP_PERCENT            =  50          # 「自动复活」复活时的HP%
  RERAISE_ANIMATION_ID          =  35          # 「自动复活」复活时的动画ID
end

#=============================================================================
# ◇ リレイズステート by シムナフ
#=============================================================================
class Game_Battler
  
  attr_accessor :force_alive
  #--------------------------------------------------------------------------
  # ● HP の変更
  #--------------------------------------------------------------------------
  def hp=(hp)
    
        ####回合强制生存
    if $game_temp.in_battle
      if @force_alive == $game_temp.action_turn and hp <= 0 and @hp > 0 ####
        hp = 1      
      end ####
    end 
    @combohit = 0 if @hp > 0 and hp <= 0 ##清除连击点
    already_dead = self.dead?
    @hp = [[hp, maxhp].min, 0].max
    @hp = @hp.round        
    
    
    
    #@hp = [[hp, maxhp].min, 0].max
    # 戦闘不能を付加または解除
    for i in 1...$data_states.size
      if $data_states[i].zero_hp
        if self.dead?
          # 追加
          for x in 1...$data_states.size
            # ステート名は変更可。
            if $data_states[x].name[RERAISE_STATE_NAME] != nil
              reraise_id = $data_states[x].id
              break
            end
          end
          # リレイズ復活
          if reraise_id != nil && self.state?(reraise_id)
            self.remove_state(reraise_id)
            @reraised = true
            @reraise_state = 0
            # 戦闘不能マイナスステートに設定されているものを解除
            if $data_states[i].minus_state_set != []
              for j in $data_states[i].minus_state_set
                remove_state(j)
              end
            end
          elsif
            # ここまで
            add_state(i)
            #战斗统计
            if self.is_a?(Game_Actor)
              $game_party.add_stats_action("misc","ko",self.id) unless already_dead
            end
            ####
            #HaorenZ自爆援护
            if $game_temp.in_battle # 戦闘中なら
              if self.is_a?(Game_Actor) and not already_dead
                if self.state?(30900000)
                  dmg=self.maxhp*(self.int+self.str)/self.level
                  for enemy in $game_troop.enemies
                    next if enemy.nil?
                    next unless enemy.exist?
                    enemy.hp-=dmg                            
                    # ダメージを設定
                    enemy.damage["haoren"] = dmg
                    enemy.damage_pop["haoren"] = true
                  end
                end
              end
            end
            ####
            break
          end
        else
          remove_state(i)
        end
      end
    end
    # 爱丽丝无论因代伤、毒伤还是即死而死亡，都立即解除全队伦敦。
    LondonShelter.release_if_dead(self) if defined?(LondonShelter)
  end
end

class Game_Enemy < Game_Battler
  #--------------------------------------------------------------------------
  # ● オブジェクト初期化
  #--------------------------------------------------------------------------
  alias reraise_initialize initialize
  def initialize(troop_id, member_index)
    reraise_initialize(troop_id, member_index)
    @reraised = false
    @reraise_state = 0
  end
end
class Scene_Battle
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 2 : アクション開始)
  #--------------------------------------------------------------------------
  alias reraise_update_phase4_step2 update_phase4_step2
  def update_phase4_step2(battler)
    #リレイズ判定
    next_phase_ok = true
    next_phase_ok = update_reraise_effect(battler)#@active_battler
    if next_phase_ok
      # ステップ 2 へ
      reraise_update_phase4_step2(battler)
    end
  end
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 6 : リレイズ表示→リフレッシュ)
  #--------------------------------------------------------------------------
  alias reraise_update_phase4_step6 update_phase4_step6
  def update_phase4_step6(battler)
    next_phase_ok = true
    #リレイズ判定
    for enemy in $game_troop.enemies 
      next_phase_ok = update_reraise_effect(enemy)
      if !next_phase_ok
        return
      end
    end
    for actor in $game_party.actors
      next_phase_ok = update_reraise_effect(actor)
      if !next_phase_ok
        return
      end
    end
    reraise_update_phase4_step6(battler)
  end
  #===================================================
  #リレイズエフェクト
  #===================================================
  def update_reraise_effect(battler)
      if battler.reraised  == true
        case battler.reraise_state
        when 0
          battler.reraise_state = 1 # コラプス待ち
          @wait_count = 16
          return false
        when 1
          battler.reraise_state = 2 # 復活アニメーション
          ##IDは好きなアニメーションIDを指定
          battler.animation.push([RERAISE_ANIMATION_ID])
          @wait_count = 8
          return false#
        when 2
          #復活処理
          battler.hp = battler.maxhp * RERAISE_HP_PERCENT / 100 + RERAISE_HP
          battler.reraise_state = 3 #アピアーアニメーション
          @wait_count = 8
          return false#
        when 3
          battler.reraise_state = 0 #終了・通常処理に戻る
          battler.reraised = false  #フラグを初期値へ
          @status_window.refresh
          return true
        end
      else
        return true
      end
  end
end
class Game_Battler
  #--------------------------------------------------------------------------
  # ● 追加公開インスタンス変数
  #--------------------------------------------------------------------------
  attr_accessor :reraise_state
  attr_accessor :reraised                 # リレイズしたかどうか
end
