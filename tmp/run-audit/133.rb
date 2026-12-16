# 技能持续伤害（末日效果）
# 请放在RTAB伤害美化脚本以及灵魂链接脚本之后
# 2010 03 16 Zunk


# 科学少女道具设定
# 相关脚本：|-战斗基本公式及定义（魔法盾、链接等）
# 格式：
# 20111202
$道具专精状态ID=[]

# 死人无效
# 对本来对死人有效的状态效果，带有这个属性后就会对死人无效
# 当前可以针对的状态： 蓝红转换，冥想回蓝，再生回血
# 2011 10 12
IGNORE_CORPSE = 184000

# 状态持续回蓝 (冥想效果)
# 2010 03 21

# 增加了行动前动画的处理，在行动前动画播放完之前才会继续行动

# 增加了红蓝转换 2010 10 01

# 增加了圣白莲的F 2011 05 23
# 相关脚本：-RTAB战斗特效 Ver 1.03;|-技能附加选项

#####################################################

SPEND_ALL_SP_SKILL = {}
# 技能使用时会消耗剩余SP的技能列表，消耗SP不能小于初始值
#例：SP_DAMAGE_RELATED_SKILL[245] = 0.25
# 245技能使用时会消耗25%的剩余SP，除非25%SP小于基础消耗SP
SPEND_ALL_SP_SKILL[14] = 1.0
SPEND_ALL_SP_SKILL[153] = 1.0
#SPEND_ALL_SP_SKILL[278] = 1.0
SP_DAMAGE_RELATED_SKILL = {}
# 以技能的SP消耗计算攻击的技能列表
# 例：SP_DAMAGE_RELATED_SKILL[245] = [1.0,50]
# 每点SP带来1%的伤害加成，同时造成50点固定伤害
# 会先计算加成再加上固定伤害
# 例：SP_DAMAGE_RELATED_SKILL[245] = [nil,50]
# 每点SP造成50点固定伤害,同时覆盖掉原本的伤害数值（依然受天赋加成）
# update: add new item
# 例：SP_DAMAGE_RELATED_SKILL[278] = [0.02,2,[27]]
# 278号技能对应使用人物27
SP_DAMAGE_RELATED_SKILL[14] = [0.1,1,[1]] #marisa
SP_DAMAGE_RELATED_SKILL[153] = [10,1000,[11]]
#SP_DAMAGE_RELATED_SKILL[67] = [0.02,2,[27,32]] #marisa, alice

ALTERNATIVE_SKILL_STATES = {}
# 状态下替换技能 相关脚本：|-RTAB-技能详细
# 例 ALTERNATIVE_SKILL_STATES[20] = {25=>51,54=>21} #持有20号状态的人使用25号和54号技能时会分别被替换成51和21号

#ALTERNATIVE_SKILL_STATES[136] = {245=>246,247=>248,249=>250,251=>252,
#                                 253=>254,255=>256,257=>258}
#ALTERNATIVE_SKILL_STATES[4] = {42=>43}
#ALTERNATIVE_SKILL_STATES[481] = {4=>1439}
ALTERNATIVE_SKILL_STATES[217] = {1034=>1035}
ALTERNATIVE_SKILL_STATES[218] = {1034=>1036}
ALTERNATIVE_SKILL_STATES[216] = {1034=>1037}
                                 
TIME_STOP_STATES = [82] #时停
# 时停状态效果 相关脚本：★RTAB战斗系统; 战斗背景暗化 Ver.1.11
# 例 TIME_STOP_STATES = [25,51] #持有25号和51号状态的人会使别人时停


BLUE_RED_TRANS_STATE = {} # 蓝红转换状态编号
  # 格式：BLUE_RED_TRANS_STATE[状态编号] = [每回合消耗的SP比例，这部分SP转化为HP的转化率]
  # 例: BLUE_RED_TRANS_STATE[74] = [0.5,-2] #每回合消耗50%的SP，消耗的这部分SP的两倍转变为对HP的伤害

BLUE_RED_TRANS_STATE[86] = [0.5,-1]#燃烧
BLUE_RED_TRANS_STATE[101] = [0.2,0]#苏生
BLUE_RED_TRANS_STATE[111] = [0.05,1]#超人
#  BLUE_RED_TRANS_STATE[334] = [0.5,-1]

#CURSE_DAMAGE_STATE = 65 # 有末日效果的状态的编号#诅咒
CURSE_DAMAGE_STATE = 186

#MEDITATION_STATE = 37
#MEDITATION_STATE2 = 42# 冥想回蓝效果状态的编号
#REGAN_STATE = 39
#REGAN_STATE2 = 41# 再生回血效果状态的编号

#REGAN_RATE = 0.2
#REGAN_RATE2 = 0.1#每回合再生回血的回血率占总HP的比率
#MEDITAION_RATE = 0.2 #每回合冥想回蓝的回蓝率占总SP的比率
#MEDITAION_RATE2 = -0.05

  MEDITATION_STATES = {} #冥想回蓝效果状态的编号  
  #MEDITATION_STATES[233] = 0.0514 #恋之瞳
  MEDITATION_STATES[88] = 0.1 #
  MEDITATION_STATES[221] =0.1#神绮回蓝
  MEDITATION_STATES[227] = 0.2 #稗田结界
  MEDITATION_STATES[649] =0.05#冥想回蓝
  # 格式：MEDITATION_STATES[状态编号] = 每回合冥想回蓝的回蓝率占总SP的比率
  
 # MEDITATION_STATES[37] = 0.2

 # MEDITATION_STATES[341] = -0.05 #人形战阵特殊处理
  
  REGAN_STATES = {} #再生回血效果状态的编号
  # 格式：REGAN_STATES[状态编号] = 每回合再生回血占总HP的比率 
  REGAN_STATES[91] = 0.1 
  REGAN_STATES[92] = 0.5
  REGAN_STATES[93] = 0.05
  REGAN_STATES[101] = -0.2
  REGAN_STATES[162] =0.5#自机幽香
  REGAN_STATES[166] =0.01#敌人幽香
  REGAN_STATES[178] =0.01#敌人天子
  REGAN_STATES[207] =0.1#面具-惊
  REGAN_STATES[198] =0.1#妹红回血
  REGAN_STATES[221] =0.01#神绮回血
  REGAN_STATES[252] =0.1#芳香回血
  REGAN_STATES[226] =0.15#稗田结界
  REGAN_STATES[603] =0.03#活力回血
  REGAN_STATES[648] =0.05#再生回血
  REGAN_STATES[687] =0.1#永生回血

  ###############################
  # 燕子安贝天赋
 # REGAN_STATES[96] = 0.5 # 燕子安贝lv1
 # REGAN_STATES[97] = 0.5 # 燕子安贝lv2
  ###############################
#==============================================================================
# ■ Scene_Battle (分割定義 4)
#------------------------------------------------------------------------------
# 　バトル画面の処理を行うクラスです。
#==============================================================================

class Scene_Battle
  
  attr_accessor :curse_damage_victims
  attr_accessor :time_stop_battler
  
  def get_battler_sprite(battler) #取得战斗者的战斗图
    if battler.is_a?(Game_Actor)
      sprites = @spriteset.actor_sprites
    else
      sprites = @spriteset.enemy_sprites
    end
    for sprite in sprites ####查找当前角色
      if sprite.battler == battler 
        return sprite
        break
      end
    end
    return sprites[0]
  end
  
#  alias curse_initialize_zunk20100316 initialize
  def initialize
#    curse_initialize_zunk20100316
    @curse_damage_victims = []
  end
  
  alias curse_refresh_phase_zunk20100316 refresh_phase
  def refresh_phase(battler)    
    $game_temp.action_turn += 1
    battler_sprite = get_battler_sprite(battler)
    
     ##### 所有其他的效果都应该放在诅咒下面 #####
     unless @curse_damage_victims.empty? or CURSE_DAMAGE_STATE.nil?
        for victim in @curse_damage_victims
          if victim.curse_damage_flag == true  
            if victim.state?(CURSE_DAMAGE_STATE)
              sprite = get_battler_sprite(victim)
              value = sprite == nil ? nil : sprite._combo_damage
              victim.curse_damage = value.is_a?(Numeric) ? [value.to_i, 0].max : 0
            end
            victim.curse_damage_flag = false
          end  
        end
        @curse_damage_victims = []
    end    
    
    ###特殊情况保持回合数
    unless battler.is_sub_turn?
    
      ##### 所有其他的效果都应该放在诅咒下面 #####    
      
      unless CURSE_DAMAGE_STATE.nil?
        if battler.state?(CURSE_DAMAGE_STATE) and not battler.curse_damage.nil?

          
          
          battler.curse_damage_effect(battler_sprite)
          
          battler.animation.push([1320,true]) # 燃烧动画
          $game_temp.action_turn += 1
         # battler.damage_pop["curse"] = true
        end
      end
      
      ##############蓝红转换#################
      blue_red_sp = 0
      blue_red_hp = 0
      for state_id in BLUE_RED_TRANS_STATE.keys
        if battler.state?(state_id)
          if battler.hp0?
            next if $data_states[state_id].guard_element_set.include?(IGNORE_CORPSE)
          end
          blue_red_sp += battler.sp*(BLUE_RED_TRANS_STATE[state_id][0])
          blue_red_hp += battler.sp*(BLUE_RED_TRANS_STATE[state_id][0]) * BLUE_RED_TRANS_STATE[state_id][1]
        end
      end
      if blue_red_hp != 0
        blue_red_hp = blue_red_hp.round
        battler.hp += blue_red_hp
        battler_sprite.damage(-blue_red_hp,false,0)
        $game_temp.action_turn += 1
      end    
      if blue_red_sp != 0
        blue_red_sp = blue_red_sp.round
        battler.sp -= blue_red_sp
        battler_sprite.damage(blue_red_sp,false,1)
        $game_temp.action_turn += 1
      end
    end
    curse_refresh_phase_zunk20100316(battler)
    #######################################
    #时停判断
    time_stop_flag = false
    for state_id in TIME_STOP_STATES
      if battler.state?(state_id)
        time_stop_flag = true
        break
      end
    end
    unless @escape
      if time_stop_flag
        @time_stop_battler = battler
        $game_temp.freeze_flag = true
      elsif @time_stop_battler == battler
        unless time_stop_flag
          @time_stop_battler = nil
          $game_temp.freeze_flag = false
        end
      end
    end
    #######################################
    
    ###################################################
    # 状态添加触发公共事件
    unless battler.events_to_be_trigger.nil?
      while !battler.events_to_be_trigger.empty?
        t_event_set = battler.events_to_be_trigger.pop
        event_id = t_event_set[0]
        target = t_event_set[1]
        target.trigger_common_event(event_id)
      end
    end
    ###################################################
    
  end
    
  #--------------------------------------------------------------------------
  # ● アクション更新 (メインフェーズ)
  #--------------------------------------------------------------------------
  alias curse_update_phase4_step1_zunk20100316 update_phase4_step1
  def update_phase4_step1(battler)  
    $game_temp.action_turn = 0 if $game_temp.action_turn == nil
    $game_temp.action_turn += 1
     
    battler_sprite = get_battler_sprite(battler)
    
    ###特殊情况保持回合数
    unless battler.is_sub_turn?
      regan_rate = 0
      for state_id in REGAN_STATES.keys

        if battler.state?(state_id)
          if battler.hp0?
            next if $data_states[state_id].guard_element_set.include?(IGNORE_CORPSE)
          end
          if battler.state?(555) and REGAN_STATES[state_id] < 0#BOSS持续扣血折半
            regan_rate += (REGAN_STATES[state_id]/3)
          else
            regan_rate += REGAN_STATES[state_id]   
          end
          #自愈动画
          # if battler.hp > 0
          case state_id
          when 146
          battler.animation.push([38,true]) #再生
          when 61 #烧伤 
          battler.animation.push([1024,true]) 
          when 5 #冻伤 
          battler.animation.push([1025,true])     
          when 145 
          battler.animation.push([37,true]) #自愈
          when 899 
          battler.animation.push([37,true]) #自愈  
          when 210
          battler.animation.push([37,true]) #自愈 
          end
          #end
        end
      end
      if regan_rate != 0
        battler.regan_damage_effect(battler_sprite,regan_rate)
        status_refresh(battler)
        $game_temp.action_turn += 1
      end
    
    end###
    
    ###############定位纵火天赋#################### 
   # Talent.天赋角色行动前处理(battler,battler_sprite)
    ###############################################    

    
    # unless REGAN_STATE2.nil?
    #  if battler.state?(REGAN_STATE2)
    #    battler.regan2_damage_effect(get_battler_sprite(battler))
    #    $game_temp.action_turn += 1
    #  end
    #end
    
    ###特殊情况保持回合数
    unless battler.is_sub_turn?
    
      med_rate = 0
      for state_id in MEDITATION_STATES.keys
        if battler.state?(state_id)
          if battler.hp0?
            next if $data_states[state_id].guard_element_set.include?(IGNORE_CORPSE)
          end
          #爱丽丝防御阵
#          if state_id == 340 or state_id == 341
#            doll_cnt=0
#            for s in $DOLL_STATES
#              if battler.state?(s)
#                doll_cnt+=1
#              end
#            end
#            med_rate += (MEDITATION_STATES[state_id] * doll_cnt)
#          else
            med_rate += MEDITATION_STATES[state_id]
#          end     
          case state_id
          when 141
            battler.animation.push([755,true]) #魔女
          end
          
        end
      end
      if med_rate != 0
        battler.meditation_damage_effect(battler_sprite,med_rate)  
        status_refresh(battler)
        $game_temp.action_turn += 1
      end
      
    end ###
    
    # unless MEDITATION_STATE2.nil?
    #  if battler.state?(MEDITATION_STATE2)
    #    battler.meditation2_damage_effect(get_battler_sprite(battler))        
    #  end
    #end
    
    curse_update_phase4_step1_zunk20100316(battler)
  end
  
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 2 : アクション開始)
  #--------------------------------------------------------------------------
  alias curse_update_phase4_step2_zunk20100913 update_phase4_step2
  def update_phase4_step2(battler)
    unless battler.animation.empty?
      for anime in battler.animation
        next if $data_animations[anime[0]].nil?
        frame_count  = 2 * $data_animations[anime[0]].frame_max + 1
        battler.wait = [battler.wait,frame_count].max
      end
      return
    end
    curse_update_phase4_step2_zunk20100913(battler)
  end
  
end


class Game_Battler
  
  #attr_accessor :battler_sprite # 战斗者的图片
  attr_accessor :curse_damage # 诅咒状态下的连续伤害值
  attr_accessor :curse_damage_flag # 诅咒状态标记
  
  
  #--------------------------------------------------------------------------
  # ● 手动添加诅咒状态
  #--------------------------------------------------------------------------
  def add_curse_state(curse_damage,state_turn = nil, maker = self)
      return if CURSE_DAMAGE_STATE.nil?
      self.add_state(CURSE_DAMAGE_STATE,false,0,maker)
      @states_turn[CURSE_DAMAGE_STATE] = state_turn unless state_turn.nil?
      @curse_damage = curse_damage 
      @curse_damage_flag = false
    end
      
  #--------------------------------------------------------------------------
  # ● 重置诅咒状态标记
  #--------------------------------------------------------------------------
  def init_curse_state_flag
      return if CURSE_DAMAGE_STATE.nil?
      return unless self.state?(CURSE_DAMAGE_STATE)
      @curse_damage_flag = true
      if $scene.is_a?(Scene_Battle)
        $scene.curse_damage_victims.push(self) unless $scene.curse_damage_victims.include?(self)
      end
  end
    
  #--------------------------------------------------------------------------
  # ● スリップダメージの効果適用
  #--------------------------------------------------------------------------
  def curse_damage_effect(battler_sprite)
    # Repeat the HP damage recorded when the curse was inflicted.
    # No percentage damage, SP drain, talent effects or random variance.
    return false unless @curse_damage.is_a?(Numeric)
    value = [@curse_damage.to_i, 0].max
    return false if value == 0
    self.hp -= value
    battler_sprite.damage(value, false, 0) unless battler_sprite == nil
    return true
  end
  
  #--------------------------------------------------------------------------
  # ● スリップダメージの効果適用
  #--------------------------------------------------------------------------
  def meditation_damage_effect(battler_sprite, m_rate)
    return if battler_sprite.nil?
    # ダメージを設定
    self.damage_sp["meditation"] = (self.maxsp * m_rate).round
    #分散
    amp = [self.damage_sp["meditation"].abs * 15 / 100, 1].max
    self.damage_sp["meditation"] += rand(amp+1) + rand(amp+1) - amp
    # HP からダメージを減算    
    self.sp += self.damage_sp["meditation"]  ####补魔  
    battler_sprite.damage(-self.damage_sp["meditation"],false,1) ####显示补魔
    
    # メソッド終了
    return true
  end
   
     #--------------------------------------------------------------------------
  # ● スリップダメージの効果適用
  #--------------------------------------------------------------------------
  #def meditation2_damage_effect(battler_sprite)
  #  return if battler_sprite.nil?
  #  # ダメージを設定
  #  self.damage_sp["meditation"] = (self.maxsp * MEDITAION_RATE2).round
  #  #分散
  #  amp = [self.damage_sp["meditation"].abs * 15 / 100, 1].max
  #  self.damage_sp["meditation"] += rand(amp+1) + rand(amp+1) - amp
  #  # HP からダメージを減算    
  #  self.sp += self.damage_sp["meditation"]  ####补魔  
  #  battler_sprite.damage(-self.damage_sp["meditation"],false,1) ####显示补魔
  #  # メソッド終了
  #  return true
  #end
  #--------------------------------------------------------------------------
  # ● スリップダメージの効果適用
  #--------------------------------------------------------------------------
  def regan_damage_effect(battler_sprite, r_rate)
    return if battler_sprite.nil?
    # ダメージを設定
    self.damage["regan"] = (self.maxhp * r_rate).round
    #分散
    amp = [self.damage["regan"].abs * 15 / 100, 1].max
    self.damage["regan"] += rand(amp+1) + rand(amp+1) - amp
    if self.damage["regan"] < 0 and (self.state?(191) or self.state?(250)) #护盾不受持续伤害
    self.damage["regan"] = 0
    end  
    # HP からダメージを減算    
    self.hp += self.damage["regan"]  ####补魔  
    battler_sprite.damage(-self.damage["regan"],false,0) ####显示补血
    
    # メソッド終了
    return true
  end
  #--------------------------------------------------------------------------
  # ● スリップダメージの効果適用2222
  #--------------------------------------------------------------------------
  #def regan2_damage_effect(battler_sprite)
  #  return if battler_sprite.nil?
  #  # ダメージを設定
  #  self.damage["regan"] = (self.maxhp * REGAN_RATE2).round
  #  #分散
  #  amp = [self.damage["regan"].abs * 15 / 100, 1].max
  #  self.damage["regan"] += rand(amp+1) + rand(amp+1) - amp
  #  # HP からダメージを減算    
  #  self.hp += self.damage["regan"]  ####补魔  
  #  battler_sprite.damage(-self.damage["regan"],false,0) ####显示补血
  #  # メソッド終了
  #  return true
  #end
  #--------------------------------------------------------------------------
  # ● 通常攻撃の効果適用
  #     attacker : 攻撃者 (バトラー)
  #--------------------------------------------------------------------------
  alias curse_attack_effect_zunk20100316 attack_effect
  def attack_effect(attacker)
      if $game_temp.in_battle 
        if attacker.plus_state_set.include?(CURSE_DAMAGE_STATE)
            $scene.curse_damage_victims.push(self) unless $scene.curse_damage_victims.include?(self)
            @curse_damage_flag = true        
          end
      end
      curse_attack_effect_zunk20100316(attacker)
  end
  #--------------------------------------------------------------------------
  # ● スキルの効果適用
  #     user  : スキルの使用者 (バトラー)
  #     skill : スキル
  #--------------------------------------------------------------------------
  alias curse_skill_effect_zunk20100316 skill_effect
  def skill_effect(user, skill)
      if $game_temp.in_battle  
        unless skill.nil?
          if skill.plus_state_set.include?(CURSE_DAMAGE_STATE)  
            $scene.curse_damage_victims.push(self) unless $scene.curse_damage_victims.include?(self)
            @curse_damage_flag = true        
          end
        end
      end
    curse_skill_effect_zunk20100316(user, skill)
  end
  #--------------------------------------------------------------------------
  # ● アイテムの効果適用
  #     item : アイテム
  #--------------------------------------------------------------------------
  alias curse_item_effect_zunk20100316 item_effect
  def item_effect(item, user = self)
      if $game_temp.in_battle  
        if item.plus_state_set.include?(CURSE_DAMAGE_STATE)
          $scene.curse_damage_victims.push(self) unless $scene.curse_damage_victims.include?(self)
          @curse_damage_flag = true        
       end
      end
      curse_item_effect_zunk20100316(item, user)

  end
  
  #--------------------------------------------------------------------------
  # ● ステートの解除
  #     state_id : ステート ID
  #     force    : 強制解除フラグ (オートステートの処理で使用)
  #--------------------------------------------------------------------------
  alias curse_remove_state_zunk20100316 remove_state
  def remove_state(state_id, force = false, battle_end = false)
    curse_remove_state_zunk20100316(state_id, force, battle_end)
    if $game_temp.in_battle and state_id == CURSE_DAMAGE_STATE
      $scene.curse_damage_victims.delete(self) if $scene.curse_damage_victims.include?(self)
      @curse_damage = nil 
    end
  end
  
end

module RPG   
  class Sprite < ::Sprite
    attr_reader :_combo_damage
    attr_reader :_combo_sp_damage
    attr_reader :_combo_count
    attr_reader :_combo_sp_count
    attr_reader :_combo_last_turn
  end
end


#==============================================================================
# ■ Spriteset_Battle
#------------------------------------------------------------------------------
# 　バトル画面のスプライトをまとめたクラスです。このクラスは Scene_Battle クラ
# スの内部で使用されます。
#==============================================================================

class Spriteset_Battle
  #--------------------------------------------------------------------------
  # ● 定义实例变量
  #--------------------------------------------------------------------------
  attr_reader   :actor_sprites
  attr_reader   :enemy_sprites

  #--------------------------------------------------------------------------
  # ● フレーム更新
  #--------------------------------------------------------------------------
  alias regan_update_zunk20100321 update
  def update
    regan_update_zunk20100321
  end
end