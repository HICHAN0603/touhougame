# 友军AI作战 Zunk 20110223
# 请放在|-RTAB连击+连击数-计算部分脚本之后其它脚本之前
# 相关脚本：|-RTAB连击+连击数-计算部分,战斗界面

#基本战斗AI状态
BASE_AI_STATE = 501
#持有本状态时角色的状态不会在底部显示

#持有基本战斗AI状态时角色使用的AI，
BASE_AI_SETTINGS = {}

#设置方式：
# BASE_AI_SETTINGS[角色ID]=数据库敌人文件ID
# 角色会按指定敌人的AI战斗

# 例：BASE_AI_SETTINGS[10] = 180

BASE_AI_SETTINGS[15]= 301
$可由玩家操控武器ID= 111111
#########################################################
# 以下内容为备忘录性质使用者可忽略
#########################################################

# 基本AI行动定义方式（与敌人AI定义方式一致）
# AI行为由多个行动组成的数组决定

#kind 
#种类（0：基本，1：特技）。

#basic 
#种类为「基本」时，其内容（0：攻击，1：防御，2：逃跑，3：什么也不做）。

#skill_id 
#种类为「特技」时，其 ID。

#condition_turn_a 
#condition_turn_b 
#条件「回合」指定的 a、b 的值。输入为 a + bx 的形式。
#以回合为条件但未指定值时默认为 a = 0、b = 1。

#condition_hp 
#条件「HP」指定的比率（%）。
#以 HP 为条件但未指定值时默认为 100。

#condition_level 
#条件「等级」指定的标准值。
#以等级为条件但未指定值时默认为 1。

#condition_switch_id 
#条件「开关」指定的开关 ID。
#以开关为条件但未指定值时默认为 0（所以需要检查是否为 0）。

#rating 
#额定值（1..10）。

module RPG
  class Enemy
    class Action
      def initialize
        @kind = 0
        @basic = 0
        @skill_id = 1
        @condition_turn_a = 0
        @condition_turn_b = 1
        @condition_hp = 100
        @condition_level = 1
        @condition_switch_id = 0
        @rating = 5
      end
      attr_accessor :kind
      attr_accessor :basic
      attr_accessor :skill_id
      attr_accessor :condition_turn_a
      attr_accessor :condition_turn_b
      attr_accessor :condition_hp
      attr_accessor :condition_level
      attr_accessor :condition_switch_id
      attr_accessor :rating
    end
  end
end


#####################################################################

#由于AI相关设置较为复杂，特殊的AI战斗状态需要分别设定


#==============================================================================
# ■ Game_Battler (分割定义 1)
#------------------------------------------------------------------------------
# 　处理战斗者的类。这个类作为 Game_Actor 类与 Game_Enemy 类的
# 超级类来使用。
#==============================================================================

class Game_Battler
  #--------------------------------------------------------------------------
  # ● 定义实例变量
  #--------------------------------------------------------------------------
  
  #--------------------------------------------------------------------------
  # ● 是否AI控制判定
  #--------------------------------------------------------------------------
  def is_AI?
    return false if self.weapon_id == $可由玩家操控武器ID ###幽香EX
    return true if state?(BASE_AI_STATE)
    
    return false
    
  end

  #--------------------------------------------------------------------------
  # ● 下达AI命令
  #--------------------------------------------------------------------------
  def make_AI_action
    if self.is_a?(Game_Actor)
      self_id = self.id
    else
      self_id = -self.id
    end
    if BASE_AI_SETTINGS.keys.include?(self_id)
      make_AI_action_result(BASE_AI_SETTINGS[self_id])
    else
      self.current_action.kind = 0
      self.current_action.basic = 0
      if self.is_a?(Game_Actor)
        self.current_action.decide_random_target_for_actor
      else
        self.current_action.decide_random_target_for_enemy
      end
    end
  end
   #--------------------------------------------------------------------------
  # ● アクション作成
  #--------------------------------------------------------------------------
  def make_AI_action_result(source_enemy_id)
    # カレントアクションをクリア
    self.current_action.clear
    # 動けない場合
    unless self.inputable?
      # メソッド終了
      return
    end
    # 現在有効なアクションを抽出
    available_actions = []
    rating_max = 0
    performed_count = {}
    rating_list = {}
    @actions_performed={} if @actions_performed.nil?
    for action in $data_enemies[source_enemy_id].actions
      
      # ターン 条件確認
      n = $game_temp.battle_turn
      a = action.condition_turn_a
      b = action.condition_turn_b      
      #if (b == 0 and n != a) or
      #   (b > 0 and (n < 1 or n < a or n % b != a % b))
      #  next
      #end
      ###############################按回合释放的技能会尽量释放足够的量   
      unless (a == 0 and b == 1) # 除非不以回合为条件
        @actions_performed[action] = 0 if @actions_performed[action].nil?
        performed_count[action] = 0 #应当释放的技能次数
        for i in 0..n
          if (b == 0 and i != a) or
             (b > 0 and (i < 1 or i < a or i % b != a % b))
          else
            performed_count[action] += 1
          end
        end
        if @actions_performed[action] < performed_count[action] #如果少于实际释放的技能次数
        else
          next
        end
      end
      ###############################
      # HP 条件確認
      if self.hp * 100.0 / self.maxhp > action.condition_hp
        next
      end
      # レベル 条件確認
      if self.level < action.condition_level
        next
      end
      # スイッチ 条件確認
      switch_id = action.condition_switch_id
      if switch_id > 0 and $game_switches[switch_id] == false
        next
      end
      # スキル使用可能 条件確認
      if action.kind == 1
        unless self.skill_can_use?(action.skill_id)
          next
        end
      end
      # 条件に該当 : このアクションを追加
      available_actions.push(action)
      rating_list[action] = action.rating
      unless action.skill_id==0
        aist = XRXS.element_check2($data_skills[action.skill_id].element_set,"AIST","P")
        unless aist.empty?
          st = aist.pop
          if self.state?(st[0].to_i)
            rating_list[action]=st[1].to_i
          end
        end
      end
      if rating_list[action] > rating_max
        rating_max = rating_list[action]
      end
    end
    # 最大のレーティング値を 3 として合計を計算 (0 以下は除外)
    ratings_total = 0
    for action in available_actions
      if rating_list[action] > rating_max - 3
        ratings_total += rating_list[action] - (rating_max - 3)
      end
    end
    # レーティングの合計が 0 ではない場合
    if ratings_total > 0
      # 乱数を作成
      value = rand(ratings_total)
      # 作成した乱数に対応するものをカレントアクションに設定
      for action in available_actions
        if rating_list[action] > rating_max - 3
          if value < rating_list[action] - (rating_max - 3)
            self.current_action.kind = action.kind
            self.current_action.basic = action.basic
            self.current_action.skill_id = action.skill_id
            self.current_action.decide_random_target_for_actor
            # 记录按回合技能的使用情况
            unless performed_count[action].nil?
              @actions_performed[action] = performed_count[action]
            end
            ###
            return
          else
            value -= rating_list[action] - (rating_max - 3)
          end
        end
      end
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 可以输入命令判定
  #--------------------------------------------------------------------------
  #def inputable?(considering_ai = true)
  #  return (not @hidden and restriction <= 1)
  #  if considering_ai
  #   return (not @hidden and restriction <= 1 and not is_AI?)
  #  else
  #   return (not @hidden and restriction <= 1)
  #  end
  #end
end

#==============================================================================
# ■ Scene_Battle (分割定義 4)
#------------------------------------------------------------------------------
# 　バトル画面の処理を行うクラスです。
#==============================================================================

class Scene_Battle
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 2 : アクション開始)
  #--------------------------------------------------------------------------
  def update_phase4_step2(battler)
    # Reraise wrappers run first; block a still-dead actor before preparation.
    if battler.is_a?(Game_Actor) && battler.hp <= 0
      battler.current_action.clear
      battler.phase = 6
      return
    end
    # 強制アクションでなければ
    unless battler.current_action.forcing
      # 制約が [敵を通常攻撃する] か [味方を通常攻撃する] の場合
      if battler.restriction == 2 or battler.restriction == 3
        # アクションに攻撃を設定
        battler.current_action.kind = 0
        battler.current_action.basic = 0
      end
    end
    # アクションの種別より攻撃アニメーションを取得する
    case battler.current_action.kind
    when 0 # 基本
      if battler.is_a?(Game_Actor)
        base_id = battler.weapon_id
      end
      anime_id = battler.animation2_id
      # 防御など特殊行動の場合は次のステップへ
      unless make_basic_action_preparation(battler)
        return
      end
      # 戦闘が終了した場合は行動をキャンセル
      if fin?
        battler.phase = 6
        return
      end
    when 1 # スキル
      base_id = battler.current_action.skill_id
      anime_id = $data_skills[battler.current_action.skill_id].animation2_id
      # スキルが使用できない場合は行動をキャンセル
      unless make_skill_action_preparation(battler)
        return
      end
      # 戦闘が終了した場合は行動をキャンセル
      if fin? and $data_skills[anime_id].scope == 1..2
        battler.phase = 6
        return
      end
    when 2 # アイテム
      base_id = battler.current_action.item_id
      anime_id = $data_items[battler.current_action.item_id].animation2_id
      # アイテムが使用できない場合は行動をキャンセル
      unless make_item_action_preparation(battler)
        return
      end
      # 戦闘が終了した場合は行動をキャンセル
      if fin? and $data_items[anime_id].scope == 1..2
        battler.phase = 6
        return
      end
    end
    # アニメーションを検索し、連撃性を変数serialに代入する
    serial = []
    frame = 0
    if $data_animations[anime_id] != nil
      last_frame_count = 0
      for animation in $data_animations[anime_id].timings
        color = animation.flash_color
        # アニメーション?フラッシュの強さが0の場合
        if color.alpha == 0
          serial.push([color.red.to_i, color.green, animation.frame - frame, color.blue])
          last_frame_count += (animation.frame - frame)
          frame = animation.frame          
        end
      end
      
      # 連撃性がない場合単発攻撃
      if serial.empty?
        serial = [[20, 100, $data_animations[anime_id].frame_max - 5]]
        last_frame_count = $data_animations[anime_id].frame_max - 5
      end
      if $data_animations[anime_id].options.include?("s") and !$data_animations[anime_id].options.include?("n")
        frame_max = $data_animations[anime_id].frame_max
        anime_2_s = $data_animations[anime_id].options["s"]
        unless anime_2_s.nil?
          frame_max = [frame_max,$data_animations[anime_2_s[0]].frame_max].max
        end
        extend_frame = frame_max - last_frame_count
        unless extend_frame == 0 
          serial.push([nil,0,extend_frame])
        end
      end
    else
      # アニメーションが存在しない場合
      serial = [[20, 100, 0]]
    end
    # ハッシュ total_damage の作成
    total_damage = {}
    for target in battler.target
      total_damage[target] = []
    end
    # 連撃回数分ダメージ計算を行う
    for attack in serial
      # アクションの種別で分岐
      unless attack[0].nil?
        case battler.current_action.kind
        when 0  # 基本
          #if battler.is_a?(Game_Actor)
          #  # バトラーがアクターの場合、攻撃時に武器を変更する
          #  battler.change_weapon(base_id + attack[1] - 100)
          #end
          make_basic_action_result(battler)
        when 1  # スキル
          # 連携スキルのことを考え、スキルIDの変更は内部処理で行う
          make_skill_action_result(battler,0)# attack[1] - 100)
        when 2  # アイテム
          # アイテムIDを設定分変化させる
          #battler.current_action.item_id = base_id + attack[1] - 100
          make_item_action_result(battler)
        end
      end
      # total_damage へダメージを代入
      for target in battler.target
        next unless target.is_a?(Game_Battler)
        # ダメージがある場合、ダメージをX/20倍する。
        unless attack[0].nil?
          if target.damage[battler].is_a?(Numeric)
            damage = target.damage[battler] * attack[0] / 20
          else
            damage = target.damage[battler]
          end
          # 回復HP量がある場合、回復HP量をX/20倍する。
          if target.recover_hp[battler].is_a?(Numeric)
            recover_hp = target.recover_hp[battler] * attack[0] / 20
          end
          # 回復SP量がある場合、回復SP量をX/20倍する。
          if target.recover_sp[battler].is_a?(Numeric)
            recover_sp = target.recover_sp[battler] * attack[0] / 20
          end
          critical = target.critical[battler]
        else
          damage = ""
          recover_hp = 0
          recover_sp = 0
          critical = false
        end
        # total_damage = [ダメージ, クリティカルフラグ, 回復HP量, 回復SP量,
        #                 ステート変化, ステート回復, 待ちフレーム時間]
        total_damage[target].push([damage, critical, recover_hp, recover_sp,
          target.state_p[battler], target.state_m[battler], attack[2], attack[3],
          !attack[0].nil? && target.london_shock_pending]) # 第9项只记录本hit的受伤解除延迟标记
      end
    end
    # トータルダメージを、バトラーのインスタンスに代入
    for target in battler.target
      next unless target.is_a?(Game_Battler)
      target.total_damage[battler] = total_damage[target]
    end
    # 武器?スキル?アイテムIDを通常に戻す
    #case battler.current_action.kind
    #when 0  # 基本
    #  if battler.is_a?(Game_Actor)
    #    battler.change_weapon(base_id)
    #  end
    #when 1  # スキル
    #  battler.current_action.skill_id = base_id
    #when 2  # アイテム
    #  battler.current_action.item_id = base_id
    #end
    if battler.phase == 2
      # ステップ 3 に移行
      battler.phase = 3
    end
  end
  
end
