# RATB反击脚本 Zunk 2010 07 12
# 请放在RATB统一CP的脚本后面

# 修改了Game_Party脚本来适应本脚本 2010 09 10

# 配合天赋中的force_action更新了反击逻辑 2010 09 30

#2011 09 13
#反击穿透属性
CONTER_PENETRATIVE_ELEMENT = 75

#反击穿透状态
#攻击者持有这些状态时不会被反击
CONTER_PENETRATIVE_STATES = []


#========================================================================
# ■ Game_Battler (分割定義 1)
#========================================================================
class Game_Battler
  attr_accessor :current_action
  
  attr_accessor :counter_flag #反击中标记
  attr_accessor :counter_target #反击目标信息
  attr_accessor :counter_damage #反击前收到的总攻击
  attr_accessor :counter_animation_id #反击时动画
  attr_accessor :counter_performed #反击实施中标记
  attr_accessor :counter_times #反击倍数

  ########################################################
  #反击状态设置
  #已弃用COUNTER_ANIMATION_ID = nil # 　反击发动时的动画ID
  #反击状态不可叠加，ID大的状态会覆盖ID小的状态
  
  COUNTER_STATES = {}
  #COUNTER_STATES[反击状态编号] = 
  # [反击率,我方使用时的反击倍数，敌方使用时的反击倍数,
  # 反击发动前的动画ID,反击发动时的动画ID,
  # 反击使用的技能ID(不设定则为普攻),
  # 是否允许咏唱中反击(默认为允许，设置为false表示不容许)]
  
  COUNTER_STATES[10] = [50,0.01,2,nil,nil,69] # 妖梦的反击
  COUNTER_STATES[153] = [100,0.1,2,nil,nil,69] # 妖梦的反击2
  COUNTER_STATES[19] = [100,1,0.01,nil,nil,520,false] # 莲子的反击
  #COUNTER_STATES[146] = [20,1,0.01,nil,nil,222,false]
  COUNTER_STATES[152] = [75,1,0.02,nil,nil,679,false]# 帕秋莉反击
  COUNTER_STATES[174] = [50,1,0.02,nil,nil,556,false]#永琳反击
  #COUNTER_STATES[190] = [100,1,0.001,nil,nil,794,true]#撒旦反击
  COUNTER_STATES[190] = [25,1,0.02,nil,nil,791,true]#撒旦反击
  #COUNTER_STATES[210] = [100,0.01,0.01,nil,nil,881,true]#紫苑诅咒反击回血
  COUNTER_STATES[403] = [50,0.1,0.1,nil,nil,nil,false]#幽香反击
  COUNTER_STATES[225] = [100,0.1,0.1,329,nil,894,false]#神奈子反击
  COUNTER_STATES[235] = [100,0.5,0.1,10,nil,nil,false]#稗田结界反击
  #################################
  
  COUNTER_STATES[1099999] = [50,1,0.01,nil,nil] # 藤原之仇Lv1
  COUNTER_STATES[11099999] = [100,1,0.01,nil,nil] # 藤原之仇Lv2
  
  ########################################################
  #格挡状态设置
  #已弃用PARRY_ANIMATION_ID = 218  # 　格挡发动时的动画ID
  #格挡状态可以叠加
  
  PARRY_STATES = {}
  #PARRY_STATES[格挡状态编号] = [格挡触发几率,格挡后受到伤害百分比,格挡发动时的动画ID,格挡类型(0或nil为格挡伤害，1为格挡治疗，2为全部格挡),格挡特殊效果,格挡类型2(0或nil为全格挡,1为格挡魔法,2为格挡物理)]
  #PARRY_STATES = {格挡状态ID}=[1,2,3,4,5]
  #1 =>格挡触发几率
  #2 =>格挡后受到伤害百分比
  #3 =>格挡发动时的动画ID
  #4 =>格挡类型(0或nil为格挡伤害，1为格挡治疗，2为全部格挡)
  #5 =>格挡特殊效果,
  #6格挡类型2(0或nil为全格挡,1为格挡魔法,2为格挡物理)
  PARRY_STATES[11] = [100,50,nil,0,0]
  PARRY_STATES[13] = [40,0,707,0,0]
  PARRY_STATES[16] = [25,0,759,0,0]
  PARRY_STATES[17] = [20,0,759,0,0]
  PARRY_STATES[18] = [50,0,nil,1,0]
  # 第五项为特殊效果，第六项才是物魔限制：2物理、1魔法。
  PARRY_STATES[27] = [100,88,nil,0,nil,2]
  PARRY_STATES[28] = [100,88,nil,0,nil,1]
  PARRY_STATES[257] = [10,10,nil,0,0] #天赋:歌利亚人偶
  PARRY_STATES[29] = [100,50,nil,0,0]
  PARRY_STATES[71] = [100,30,nil,1,0]
  #PARRY_STATES[90] = [25,50,954,0,0]
  PARRY_STATES[54] = [100,0,nil,1,0]#八幡恍惚
  PARRY_STATES[158] = [50,25,954,0,0]
  PARRY_STATES[105] = [25,25,891,0,0]
  PARRY_STATES[109] = [50,0,707,0,0]
  PARRY_STATES[146] = [80,80,891,0,nil,2]#贤者之石
  PARRY_STATES[146] = [20,20,891,0,nil,1]#贤者之石
  PARRY_STATES[95] = [20,10,1050,0,0]#小町格挡
  PARRY_STATES[157] = [100,80,nil,0,0]#恋恋超我
  PARRY_STATES[178] = [100,75,nil,0,nil,1]#天子减伤
  PARRY_STATES[178] = [100,50,nil,0,nil,2]#天子减伤
  PARRY_STATES[190] = [100,50,nil,0,0]#撒旦减伤
  PARRY_STATES[219] = [100,1,1406,0,0]#19羽衣
  PARRY_STATES[222] = [100,50,1525,0,0]#博丽格挡
  PARRY_STATES[20] = [100,75,1526,0,0]#博丽格挡·己方
  PARRY_STATES[223] = [100,0,0,0,0]#无敌
  PARRY_STATES[130] = [100,50,1076,0,0]#八云紫格挡
  PARRY_STATES[229] = [100,0,nil,0,nil,2]#稗田白虎
  PARRY_STATES[230] = [100,50,nil,0,nil,0]#稗田玄武
  PARRY_STATES[231] = [100,0,nil,0,nil,1]#稗田青龙
  PARRY_STATES[15] = [100,80.0,880,nil,"GOLD_TO_DAMAGE"]#金钱抵消伤害
  PARRY_STATES[14] = [100,100.0,2,nil,"DAMAGE_TO_GOLD"]#伤害转金钱
  ########################################################
  $反擊加成角色=5
  alias counter_attack_effect_zunk20100813 attack_effect
  def attack_effect(attacker)
    if attacker.counter_flag and attacker.counter_damage > 0
      attacker.animation.push([attacker.counter_animation_id,true]) unless attacker.counter_animation_id == nil
    end
    counter_attack_effect_zunk20100813(attacker)
  end
  #--------------------------------------------------------------------------
  # ● スキルの効果適用
  #     user  : スキルの使用者 (バトラー)
  #     skill : スキル
  #--------------------------------------------------------------------------
  alias counter_damage_effect_20100712 damage_effect
  def damage_effect(battler, item, skill)
    unless item == 2 or self.damage[battler].class == String
      if battler.counter_flag and battler.counter_damage > 0
        counter_bonus = battler.counter_times
        unless counter_bonus == 0
          #if self.critical[battler] and battler.is_a?(Game_Actor)
            #counter_bonus += self.critical_bonus[battler]
          #end
        end
        counter_hurt = battler.counter_damage * counter_bonus
        ####妖梦EX白楼观翼斩
        if battler.weapon_id == 45
          counter_hurt *= 1.5
        end
        self.damage[battler] += counter_hurt.round
        battler.counter_damage = 0
      end
    end
    counter_damage_effect_20100712(battler, item, skill)
    return if @london_guarded_hit # 庇护代伤时原目标未受伤，格挡反击也不触发
    unless item == 2 or self.damage[battler].class == String
    #避免向自己人反击
    return if battler.is_a?(Game_Actor) and self.is_a?(Game_Actor)
    return if battler.is_a?(Game_Enemy) and self.is_a?(Game_Enemy)
    #判断反击
    if self.damage[battler] > 0 or (self.damage[battler] >= 0 and @parry_flag) and !is_counter_penetrative(battler, skill)
        for key in COUNTER_STATES.keys.reverse
          if self.state?(key)
           if counter_flag
             @counter_damage += (self.damage[battler]) 
             if battler.is_a?(Game_Actor)
                @counter_times = COUNTER_STATES[key][2]
             else
                #@counter_times = (COUNTER_STATES[key][1]+self.level/2)
                @counter_times = [COUNTER_STATES[key][1] + self.level / 10.0, 2.0].min
             end
           end
           if counter_flag != true and battler.counter_flag != true
            unless self.rtp > 0 and COUNTER_STATES[key][6] == false
              @counter_flag = true
              @counter_target = [battler,skill]
              @counter_rate = COUNTER_STATES[key][0]
              @counter_pre_animation_id = COUNTER_STATES[key][3]
              self.animation.push([@counter_pre_animation_id,true]) unless @counter_pre_animation_id == nil
              @counter_animation_id = COUNTER_STATES[key][4]
              @counter_skill = COUNTER_STATES[key][5]
              #@old_atp = [self.atp,self.at,self.rtp,self.rt]     
              @counter_old_action = self.current_action.clone if @counter_old_action.nil?
              @counter_rt = [self.rt,self.rtp] if @counter_rt.nil?
              @counter_damage = self.damage[battler]
              if battler.is_a?(Game_Actor)
                 @counter_times = COUNTER_STATES[key][2]
              else
                 #@counter_times = (COUNTER_STATES[key][1]+self.level/2)
                 @counter_times = [COUNTER_STATES[key][1] + self.level / 10.0, 2.0].min
              end
              #@old_action = self.current_action.dup
            end
          end
          break
        end
      end
    end
  end
  # p battler.counter_damage
 #  p self.damage[battler]
  end
  
  def counter_attack
  #  p "counter_flag"
    #p @counter_flag

    counter_rate = @counter_rate
    # p counter_rate
    ####魂魄妖梦灵巧反击加成
    if self.is_a?(Game_Actor)
      if self.id == $反擊加成角色
        counter_rate += self.dex/50
      end
    end
    if @counter_flag == true and rand(100) < counter_rate and self.exist?
      @counter_performed = true
      make_counter_attack(@counter_target[0],@counter_target[1]) 
    #  p "clear_counter"
    else
    #  p "clear_counter"
      clear_counter(false)
    end
  end
  
  def is_counter_penetrative(battler, skill)
    for state_id in CONTER_PENETRATIVE_STATES
      if battler.state?(state_id)
        return true
      end
    end
    if skill.nil?
      set = battler.element_set  
    else
      set = skill.element_set
    end
    if set.include?(CONTER_PENETRATIVE_ELEMENT)
      return true
    else
      return false
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 强制反击行动
  #--------------------------------------------------------------------------
  def make_counter_attack(target,counter_skill)
    index = -2
    kind = 0
    basic = 0
    skill_id = 0
    if target.is_a?(Game_Actor)
      index = $game_party.ordinal(target)
    else
      index = $game_troop.ordinal(target)
    end
    return if index.nil?
    index -= 1
    if @counter_skill.nil? or @counter_skill == 0
      kind = 0
      basic = 0
    else
      kind = 1
      skill_id = @counter_skill
    end
   # p "#{kind},#{basic},#{skill_id},#{index}" 1 0 2 0
   # p $触发公共事件的角色.name
  # p $触发公共事件的角色ID站位排序
  
   trigger_common_event("$触发公共事件的角色.force_action(#{kind},#{basic},#{skill_id},#{index},1)")
    
   # force_action(kind,basic,skill_id,index,1)
#    actor.force_action(kind,basic,skill_id,index,1)
  end
#  def make_counter_attack(target,counter_skill)
#    # 戦闘中でなければ無視
#    unless $game_temp.in_battle
#      return true
#    end
#    # ターン数が 0 なら無視
#    if $game_temp.battle_turn == 0
#      return true
#    end
#    #self.animation.push([COUNTER_ANIMATION_ID,true]) unless COUNTER_ANIMATION_ID == nil
#    # イテレータで処理 (便宜的なもので、複数になることはない)
#    #iterate_battler(@parameters[0], @parameters[1]) do |battler|
#      # バトラーが存在する場合
#      if self.exist?
#        # アクションを設定
#        self.current_action.force_kind = 0
#        self.current_action.force_basic = 0
#        #battler.current_action.force_kind = @parameters[2]
#        #if battler.current_action.force_kind == 0
#        #  battler.current_action.force_basic = @parameters[3]
#        #else
#        #  battler.current_action.force_skill_id = @parameters[3]
#        #end
#        # 行動対象を設定
#        #if @parameters[4] == -2
#        #  if battler.is_a?(Game_Enemy)
#        #    battler.current_action.decide_last_target_for_enemy
#        #  else
#        #    battler.current_action.decide_last_target_for_actor
#        #  end
#        #elsif @parameters[4] == -1
#        #  if battler.is_a?(Game_Enemy)
#        #    battler.current_action.decide_random_target_for_enemy
#        #  else
#        #    battler.current_action.decide_random_target_for_actor
#        #  end
#        #elsif @parameters[4] >= 0
#        #  battler.current_action.target_index = @parameters[4]
#        index = 0
#        if target.is_a?(Game_Actor)
#          index = $game_party.ordinal(target)
#        else
#          index = $game_troop.ordinal(target)
#        end
#        self.current_action.target_index = index - 1
#        #end
#        # アクションが有効かつ [すぐに実行] の場合
#        #if battler.current_action.valid? and @parameters[5] == 1
#          # 強制対象のバトラーを設定
#          $game_temp.forcing_battler = self
#          # インデックスを進める
#          #@index += 1
#          # 終了
#          $scene.cp_meters.refresh(nil,false)
#          return false
#        #elsif battler.current_action.valid? and @parameters[5] == 0
#        #  battler.current_action.forcing = true
#        #end
#      #end
#    end
#    # 継続
#    #return true
#  end
  
  def make_parry
    @parry_hit_flag = true
    @parry_rate = []
    @parry_ani = []
    @parry_type = []
    @parry_effect = []
    for key in PARRY_STATES.keys.reverse
      if self.state?(key)
        parry_rate = PARRY_STATES[key][0]
        ####蕾蒂EX
        if self.weapon_id == 75000000
          parry_rate += 15
        end
        ####白狼天狗灵巧格挡加成
        if self.is_a?(Game_Actor)
          if self.id == 14000
            parry_rate += [self.dex/150,50].min
          end
        end
        if rand(100) < parry_rate
          @parry_flag = true
          #self.animation.push([PARRY_ANIMATION_ID,true]) unless PARRY_ANIMATION_ID == nil
          #self.animation.push([PARRY_STATES[key][2],true]) unless PARRY_STATES[key][2] == nil
          @parry_rate.push(PARRY_STATES[key][1])
          @parry_ani.push(PARRY_STATES[key][2])
          @parry_type.push([PARRY_STATES[key][3],PARRY_STATES[key][5]]) #格挡类型
          @parry_effect.push(PARRY_STATES[key][4]) #格挡特殊效果
        end
        #break
      end
    end
  end
  
  def clear_counter(restore_flag)
    return if @counter_flag == false
    if @counter_rt != nil and @counter_old_action != nil and restore_flag == true
      self.current_action = @counter_old_action.clone
      self.rt = @counter_rt[0]
      self.rtp = @counter_rt[1]
    end
    #if @old_atp != nil and restore_flag == true #and @old_action != nil
    #  self.atp = @old_atp[0]
    #  self.at = @old_atp[1]
    #  self.rtp = @old_atp[2]
    #  self.rt = @old_atp[3]
      #self.current_action = @old_action
      #@old_atp = nil
      #@old_action = nil
    #end
    #@old_atp = nil   
    @counter_old_action = nil
    @counter_rt = nil
    @counter_damage = 0
    @counter_flag = false
    @counter_performed = false
    @conter_skill = nil
    @conter_times = nil
  end
  
  def clear_parry
   @parry_hit_flag = false
   @parry_flag = false
  end
end


#==============================================================================
# ■ Scene_Battle (分割定義 4)
#------------------------------------------------------------------------------
# 　バトル画面の処理を行うクラスです。
#==============================================================================
# アニメに強さ０のフラッシュが存在した場合、
# 赤：倍率 緑：＋スキル?アイテムID でダメージ計算を行う。

class Scene_Battle  
  attr_accessor :counter_list # 反击角色列表

  alias counter_update_phase4_zunk20100712 update_phase4
  def update_phase4
    @counter_list = [] if @counter_list.nil?
    unless @counter_list.empty? or $game_temp.forcing_battler != nil
      actor = @counter_list.shift
        if synthe?(actor).nil?
          unless actor.counter_performed
          actor.counter_attack
        else
          @counter_list.push(actor)
        end
        else
          actor.clear_counter(false)
        end
  end
    counter_update_phase4_zunk20100712
  end
  
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 6 : リフレッシュ)
  #--------------------------------------------------------------------------
  alias counter_update_phase4_step6_zunk20100712 update_phase4_step6
  def update_phase4_step6(battler)
    @counter_list = [] if @counter_list.nil?
    for each in $game_party.actors + $game_troop.enemies
      next if each.nil?
      @counter_list.push(each) if each.counter_flag
    end
    for each in $game_party.actors + $game_troop.enemies#battler.target# 更新格挡标记
      next if each.nil?
      each.clear_parry
      ###清除不死标记
      each.force_alive = -1
    end
    #if battler.counter_flag == true
      #p battler.name
    #  battler.clear_counter(true) # 清除反击标记
    #end
    counter_update_phase4_step6_zunk20100712(battler)
    #if battler.counter_flag
    #  counter_attack(battler.counter_target[0],battler.counter_target[1]) 
    #  battler.clear_counter # 清除反击标记
    #end
  end
  
  #--------------------------------------------------------------------------
  # ● リフレッシュ
  #--------------------------------------------------------------------------
  alias counter_refresh_phase_zunk20101001 refresh_phase
  def refresh_phase(battler)
    counter_refresh_phase_zunk20101001(battler)
    ##########################################
    # 强制行动后恢复
    if battler.action_recorded
      battler.resume_action
    end
    ##########################################
    if battler.counter_flag == true
      #p battler.name
      battler.clear_counter(true) # 清除反击标记
    end  
  end
  
  #--------------------------------------------------------------------------
  # ● フレーム更新 (アクターコマンドフェーズ : 基本コマンド)
  #--------------------------------------------------------------------------
  alias counter_start_phase3_zunk20100712 start_phase3
  def start_phase3
    counter_start_phase3_zunk20100712
    @active_actor.clear_counter(false)
  end
end
# encoding: UTF-8
#==============================================================================
# ■ 奥尔特云反击扩展
# 本段追加在「|-RTAB 反击、格挡、致伤效果」末尾，使用原有反击队列和行动恢复。
# 16号技能由用户在数据库填写；此处不改技能内容，也不叠加受伤量反弹伤害。
#==============================================================================
module Talent
  module_function
  def 奥尔特云反击记录(target,attacker,item,skill)
    return unless 天赋已学习?(target,5) && target.state?(MARISA_TENGI_STATE)
    return if item == 2 || !attacker.is_a?(Game_Enemy)
    damage = target.damage[attacker]
    return unless damage.is_a?(Numeric) && damage > 0 && target.exist?
    return if target.rtp.to_f > 0 || target.counter_flag || attacker.counter_flag
    return if target.is_counter_penetrative(attacker,skill)
    target.counter_flag = true
    target.counter_target = [attacker,skill]
    target.counter_damage = 0
    target.counter_times = 0
    target.counter_animation_id = nil
    target.instance_variable_set(:@counter_rate,MARISA_COUNTER_RATE)
    target.instance_variable_set(:@counter_skill,MARISA_COUNTER_SKILL)
    target.instance_variable_set(:@counter_old_action,target.current_action.clone)
    target.instance_variable_set(:@counter_rt,[target.rt,target.rtp])
  end
end

class Game_Battler
  alias marisa_tengi_original_damage_effect damage_effect
  def damage_effect(attacker,item,skill)
    result = marisa_tengi_original_damage_effect(attacker,item,skill)
    Talent.奥尔特云反击记录(self,attacker,item,skill)
    return result
  end
end
