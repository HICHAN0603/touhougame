#作了配合RATB公共事件的更新 2010 09 07

# 新增了攻击跳转
# 使用方式：在设定连击的闪光帧上，蓝色的值要是大于0就跳转
# 同时蓝色的值为跳转后动画在原对象上继续播放的时间帧数


# 详细讲解
# 闪光帧的定义：
# 当Alpha为0时表示一次攻击
# R为攻击伤害放大倍率
# G为伤害计算技能偏移，100表示用当前技能计算这一次伤害，101表示用当前技能编号+1的技能，99表示用当前技能编号-1的技能
# B为伤害跳转，要是大于0就跳转, 值为跳转后动画在原对象上继续播放的时间帧数

# 动画附加选项 2011 05 22

#\s[动画编号] #该动画作为技能收招动画播放时同时在技能发动者身上播放指定编号动画
#\n           #对于带\s的动画，取消为该动画添加自动补帧，这样会没播放完就行动

#==============================================================================
#RTAB观光游第六站，连击效果+连击数显示 （计算部分） 
#==============================================================================
# 連撃 Ver 1.02
# 配布元?サポートURL
# http://members.jcom.home.ne.jp/cogwheel/

#==============================================================================
# ■ Scene_Battle (分割定義 4)
#------------------------------------------------------------------------------
# 　バトル画面の処理を行うクラスです。
#==============================================================================
# アニメに強さ０のフラッシュが存在した場合、
# 赤：倍率 緑：＋スキル?アイテムID でダメージ計算を行う。


class Scene_Battle
  attr_accessor :active_battler
  attr_reader :skill  
  attr_reader :combohit_window
  #--------------------------------------------------------------------------
  # ● ATB基礎セットアップ
  #--------------------------------------------------------------------------
  alias :atb_setup_straight :atb_setup
  def atb_setup
    atb_setup_straight
    for battler in $game_party.actors  + $game_troop.enemies
      battler.total_damage = {}
    end
  end
  #--------------------------------------------------------------------------
  # ● アクション更新 (メインフェーズ)
  #--------------------------------------------------------------------------
  def action_phase(battler)
    while true
      # action が 1 の場合、バトラーが行動中かどうか確認
      #@skill_name_window.update if @skill_name_window
      if @action == 1 and battler.phase < 3
        for target in battler.target
          speller = synthe?(target)
          if speller == nil
            # ターゲットが通常行動中の場合
            if @action_battlers.include?(target)
              if target.phase > 2
                return
              end
            end
          else
            # ターゲットが連携スキル発動中の場合
            for spell in speller
              if @action_battlers.include?(spell)
                if spell.phase > 2
                  return
                end
              end
            end
          end
        end
      end
      case battler.phase
      when 1
        update_phase4_step1(battler)
      when 2
        update_phase4_step2(battler)
      when 3
        update_phase4_step3(battler)
      when 4
        update_phase4_step4(battler)
      when 5
        update_phase4_step5(battler)
      when 6
        update_phase4_step6(battler)
      end
      # ウェイトが入った場合
      if battler.wait > 0
        # ウェイトカウントを減らして終了
        battler.wait -= 1
        break
      end
      # 行動終了した場合ループを抜ける
      unless @action_battlers.include?(battler)
        break
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 1 : アクション準備)
  #--------------------------------------------------------------------------
  def update_phase4_step1(battler)
    # すでに戦闘から外されている場合
    if battler.index == nil
      @action_battlers.delete(battler)
      anime_wait_return
      battler.wait = 1
      return
    end
    speller = synthe?(battler)
    if speller == nil
      # ダメージ食らい中の場合
      unless battler.damage.empty? or @action > 2
        battler.wait = 1
        return
      end
      # 行動可能かどうか判定
      unless battler.movable?
        battler.phase = 6
        return
      end
    else
      # ダメージ食らい中の場合
      for spell in speller
        unless spell.damage.empty? or @action > 2
          battler.wait = 1
          return
        end
        # 行動可能かどうか判定
        unless spell.movable?
          battler.phase = 6
          return
        end
      end
    end
    # スキル使用時、詠唱時間設定
    # 強制アクションかつ @force が 2 の時はスキルを即時発動
    if battler.current_action.kind == 1 and
      (not battler.current_action.forcing or @force != 2)
      if battler.rtp == 0
        # スキル詠唱中ならば、解除
        skill_reset(battler)
        # スキル詠唱時間設定
        recite_time(battler)
        # 連携技設定
        synthe_spell(battler)
        # スキルを詠唱する場合
        if battler.rtp > 0
          # 強制アクションかつ @force が 1 の時は連携スキルのみ即時発動
          speller = synthe?(battler)
          if battler.current_action.forcing and @force > 0 and speller != nil
            for spell in speller
              spell.rt = spell.rtp
            end
          else
            battler.blink = true
            if battler.current_action.forcing
              $game_temp.forcing_battler = nil
              battler.current_action.forcing = false
            end
            @action_battlers.delete(battler)
            return
          end
        end
      end
    end
    # アクターの明滅エフェクト OFF
    if battler != nil
      battler.blink = false
    end
    speller = synthe?(battler)
    if speller == nil
      @spell_p.delete(battler)
      @spell_e.delete(battler)
    else
      for spell in speller
        spell.blink = false
        @spell_p.delete(spell)
        @spell_e.delete(spell)
      end
    end
    # ステップ 2 に移行
    battler.phase = 2
  end
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 2 : アクション開始)
  #--------------------------------------------------------------------------
  # 移动到|-RTAB 友军AI系统
  #--------------------------------------------------------------------------
  # ● 基本アクション 準備#到此一游(武器范围定义必须)
  #--------------------------------------------------------------------------
  # -RTAB战斗特效 Ver 1.03
  #--------------------------------------------------------------------------
  # ● スキルアクション 準備
  #--------------------------------------------------------------------------
  def make_skill_action_preparation(battler)
    # スキルを取得
    @skill = $data_skills[battler.current_action.skill_id]
    # 連携スキルであるかどうか確認
    speller = synthe?(battler)
    # 強制アクションでなければ
    unless battler.current_action.forcing
      # SP 切れなどで使用できなくなった場合
      if speller == nil
        unless battler.skill_can_use?(@skill.id)
          # ステップ 6 に移行
          battler.phase = 6
         return false
        end
      end
    end
    # SP 消費
    temp = false
    if speller != nil
      for spell in speller
        if spell.current_action.spell_id == 0
          #################################
          #spell.sp -= @skill.sp_cost(spell)
      #    new_sp_cost = Talent.天赋技能消耗修正(battler,@skill)
          spell.sp -= @skill.sp_cost
          #################################
        else
          #################################
          #spell.sp -= $data_skills[spell.current_action.spell_id].sp_cost(spell)
       #   new_sp_cost = Talent.天赋技能消耗修正(battler,$data_skills[spell.current_action.spell_id])
          spell.sp -= $data_skills[spell.current_action.spell_id].sp_cost(spell)
          #################################
        end
        # ステータスウィンドウをリフレッシュ
        status_refresh(spell)
      end
    else
      
      #################################
#      new_sp_cost = Talent.天赋技能消耗修正(battler,@skill)
      ################################# 
      #所谓HP消费看这里
      if((@skill.element_set).include?(($data_system.elements).index("HP消费")))
        #battler.hp -= @skill.sp_cost(battler)
        battler.hp -= @skill.sp_cost(battler) ##########
      else
        #battler.sp -= @skill.sp_cost(battler)
        battler.sp -= @skill.sp_cost(battler) ##########
      end
      # ステータスウィンドウをリフレッシュ
      status_refresh(battler)
    end

    # アニメーション ID を設定
    battler.anime1 = @skill.animation1_id
    battler.anime2 = @skill.animation2_id
    # コモンイベント ID を設定
    battler.event = @skill.common_event_id
    # 対象側バトラーを設定
    set_target_battlers(@skill.scope, battler)
    
    #statistic
   # if battler.is_a?(Game_Actor)
      #p 111
#      $game_party.add_stats_action("skill",@skill.id,battler.id) 
      #p $game_party.get_stats_action("skill",@skill.id,battler.id)
   # end    
    
    return true
  end
  #--------------------------------------------------------------------------
  # ● アイテムアクション 準備
  #--------------------------------------------------------------------------
  def make_item_action_preparation(battler)
    # アイテムを取得
    @item = $data_items[battler.current_action.item_id]
    # アイテム切れなどで使用できなくなった場合
    unless $game_party.item_can_use?(@item.id)
      # ステップ 6 に移行
      battler.phase = 6
      return false
    end
    # 消耗品の場合
    if @item.consumable
      # 使用したアイテムを 1 減らす
      #持有状态不消耗道具
      unless battler.state?($持有状态不消耗道具)
        $game_party.lose_item(@item.id, 1)
      end
    end
    # アニメーション ID を設定
    battler.anime1 = @item.animation1_id
    battler.anime2 = @item.animation2_id
    # コモンイベント ID を設定
    battler.event = @item.common_event_id
    # 対象を決定
    index = battler.current_action.target_index
    target = $game_party.smooth_target_actor(index)
    # 対象側バトラーを設定
    set_target_battlers(@item.scope, battler)
    
    #statistic
   # if battler.is_a?(Game_Actor)
      #p 111
    #  $game_party.add_stats_action("item",@item.id,0) 
      #p $game_party.get_stats_action("item",@item.id,0)
   # end    
    
    return true
  end
  #--------------------------------------------------------------------------
  # ● 基本アクション 結果作成
  #--------------------------------------------------------------------------
  def make_basic_action_result(battler)
    # 通常攻撃の効果を適用
    for target in battler.target
      target.attack_effect(battler)
    end
  end
  #--------------------------------------------------------------------------
  # ● スキルアクション 結果作成
  #--------------------------------------------------------------------------
  def make_skill_action_result(battler, plus_id)
  # ★★★ 创建并显示 ★★★
  if @skill_name_window.nil?
    @skill_name_window = Window_SkillName.new
    
  end
  
  @skill = $data_skills[battler.current_action.skill_id]
  if @skill
    @skill_name_window.set_skill_name(@skill)
    #@skill_name_window.slide_in
  end
  
  
  
    # スキルを取得
    @skill = $data_skills[battler.current_action.skill_id]# + plus_id]
    # 連携スキルであるかどうか確認
    speller = synthe?(battler)
    # スキルの効果を適用
    for target in battler.target
      if speller != nil
        damage = 0
        effective = false
        state_p = []
        state_m = []
        d_result = false
        for spell in speller
          if spell.current_action.spell_id != 0
            @skill = $data_skills[spell.current_action.spell_id + plus_id]
          end
          effective |= target.skill_effect(spell, @skill)
          if target.damage[spell].class != String
            d_result = true
            damage += target.damage[spell]
          elsif effective
            effect = target.damage[spell]
          end
          state_p += target.state_p[spell]
          state_m += target.state_m[spell]
          target.damage.delete(spell)
          target.state_p.delete(spell)
          target.state_m.delete(spell)
        end
        if d_result
          target.damage[battler] = damage
        elsif effective
          target.damage[battler] = effect
        end
        target.state_p[battler] = state_p
        target.state_m[battler] = state_m
      else        
        target.skill_effect(battler, @skill) if target.is_a?(Game_Battler)
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● アイテムアクション 結果作成
  #--------------------------------------------------------------------------
  def make_item_action_result(battler)
    # アイテムを取得
    @item = $data_items[battler.current_action.item_id]
    # アイテムの効果を適用
    for target in battler.target
      target.item_effect(@item, battler)
    end
  end
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 4 : 対象側アニメーション)
  #--------------------------------------------------------------------------
  def update_phase4_step4(battler)
    # カメラ設定
    #if battler.target[0].is_a?(Game_Enemy) and battler.anime1 != 0
    if battler.anime1 != 0
      camera_set(battler)
    end
    # 対象側アニメーション
    played_list = {}
    for target in battler.target
      ani_id = battler.anime2
      unless $data_animations[ani_id].nil?
        if $data_animations[ani_id].position == 3
          ani_id = 0 if played_list[ani_id] == true #全屏动画只播放一重
        end
      end
      target.animation.push([ani_id,(target.damage[battler] != "Miss")])
      unless battler.anime2 == 0
        played_list[battler.anime2] = true
        battler.wait = 2 * target.total_damage[battler][0][6] - 1 + Graphics.frame_count % 2
      end
    end
    unless $data_animations[battler.anime2].nil?
      anime_2_s = $data_animations[battler.anime2].options["s"]
      unless anime_2_s.nil?
        battler.animation.push([anime_2_s[0],true])
      end
    end
    # ステップ 5 に移行
    @battler_jumped_targets = nil
    battler.phase = 5
  end
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 5 : ダメージ表示)
  #--------------------------------------------------------------------------
  def update_phase4_step5(battler)
    next_step = true
    # ダメージ表示
    battler.target.delete(nil)
    for target in battler.target
      if target.total_damage[battler].nil?
        battler.target.delete(target)
      end
    end
    ##########
    for target in battler.target
      # total_damage より全ダメージを算出
      next if target.total_damage[battler].nil?
      total_damage = target.total_damage[battler].shift
      target.damage[battler] = total_damage[0]
      target.critical[battler] = total_damage[1]
      target.recover_hp[battler] = total_damage[2]
      target.recover_sp[battler] = total_damage[3]
      target.state_p[battler] = total_damage[4]
      target.state_m[battler] = total_damage[5]
      damage_jump_value = total_damage[7]
      # 每hit单独恢复标记，爱丽丝中途死亡后，后续物理hit按实际受伤解除状态。
      target.london_shock_pending = total_damage[8]
      # ダメージ表示フラグをON
      target.damage_pop[battler] = true #if !target.damage[battler].nil?
      target.combohit_count if target.damage[battler].to_i > 0 and target.damage[battler] != "Miss"
      # 実際にダメージを与える
      
      # ★★★ 插入位置：在 target.damage_effect 之前 ★★★
# 霍青娥伤害转移（利用 total_damage 结构获取伤害值）
if target.is_a?(Game_Enemy) && target.id == 103  # 青娥的ID
  # 从 total_damage 中获取本次伤害值
  if target.total_damage[battler] && !target.total_damage[battler].empty?
    # 获取第一个伤害数据（结构：[伤害值, 暴击, 回HP, 回SP, 加状态, 减状态, 帧数, 跳转]）
    damage_data = target.total_damage[battler][0]
    if damage_data && damage_data[0].is_a?(Numeric) && damage_data[0] > 0
      original_damage = damage_data[0]
      
      # 调用转移效果
      new_damage = Talent.青娥伤害转移效果(battler, target, original_damage)
      
      # 如果伤害被转移（返回0），修改 total_damage 中的值
      if new_damage == 0
        # 把伤害改为0（青娥不受伤害）
        damage_data[0] = 0
        # 可选：添加一个标记，方便后续显示"转移！"文字
      end
    end
  end
end
# ★★★ 插入结束 ★★★

      target.damage_effect(battler, battler.current_action.kind,skill)
      # 余計なハッシュを削除
      target.recover_hp.delete(battler)
      target.recover_sp.delete(battler)
      target.state_p.delete(battler)
      target.state_m.delete(battler)
      # ダメージを全て与えきった場合
      # 全局称号检测 - 记录技能每Hit对相应目标的伤害值
###      TitleRewardUtils.save_damage(target, target.damage[battler])
      if target.total_damage[battler].empty?
        # ターゲットへの全ダメージを削除
        target.total_damage.delete(battler)
        # 指定時間ウェイトする
        battler.wait = @damage_wait
      else
        # 指定時間ウェイトする
        next_step = false
        battler.wait = 2 * target.total_damage[battler][0][6]
      end
      # ステータスウィンドウをリフレッシュ
      status_refresh(target)
    end
    # 全局称号检测 - 一次攻击结束，排序，并检测最高输出
  ###  if next_step
  ###    TitleRewardUtils.checkDamageInBattle(target)
  ###  end
    ################技能释放中更改技能目标
    #攻击偏移
    if battler.target.size == 1 and target.damage[battler].to_i > 0 and (damage_jump_value.nil? or damage_jump_value == 0)
      for state_id in DEFLECTION_STATES.keys
        if battler.target[0].state?(state_id)
          set = DEFLECTION_STATES[state_id]
          if rand(100) < set[0]
            battler.target[0].animation.push([set[1],true]) unless set[1].nil?
            damage_jump_value = 1
          end
        end
      end
    end
    #######
    if battler.target.size == 1 and not next_step and not (damage_jump_value.nil? or damage_jump_value == 0)
      damage_jump_flag = true
      @battler_jumped_targets = [] if @battler_jumped_targets.nil?
      roulette = []
      if battler.target[0].is_a?(Game_Actor)
        if $game_party.actors.size == 1
          damage_jump_flag = false 
        else
          actors = $game_party.actors
        end
      else
        if $game_troop.enemies.size == 1
          damage_jump_flag = false
        else
          actors = $game_troop.enemies
        end
      end
      if damage_jump_flag
        for actor in actors
          unless (actor == target or actor.hidden) or (battler.current_action.self_exclusion and actor == battler)
            if (not actor.dead?) or battler.current_action.scope_force == 5 or battler.current_action.scope_force == 6 #目标可以是hp0
              roulette.push(actor) 
            end
          end
        end
        unless roulette.empty?
          new_battler = roulette[rand(roulette.size)]
          new_battler.total_damage[battler] = battler.target[0].total_damage[battler].dup
          battler.target[0].total_damage.delete(battler)
          
          old_target_sprite = get_battler_sprite(battler.target[0])
          new_battler_sprite = get_battler_sprite(new_battler)       
          new_battler_sprite.animation($data_animations[battler.anime2],(battler.target[0].damage[battler] != "Miss"))
          new_num = new_battler_sprite._animation.size-1
          old_num = old_target_sprite._animation.size-1
          begin
          new_battler_sprite._animation[new_num][2] = old_target_sprite._animation[old_num][2]
          old_target_sprite._animation[old_num][2] = [damage_jump_value,old_target_sprite._animation[old_num][2]].min
          rescue
          end
          @battler_jumped_targets.push(battler.target[0]) unless @battler_jumped_targets.include?(battler.target[0])
          battler.target[0] = new_battler
          #p new_battler_sprite._animation[new_num][2]
        end
      end
    end
    ################
    if next_step
      unless @battler_jumped_targets.nil? ##记录所有被攻击跳转过的敌人
        if battler.target.size == 1
          @battler_jumped_targets.push(battler.target[0]) unless @battler_jumped_targets.include?(battler.target[0])
          battler.target = @battler_jumped_targets
          @battler_jumped_targets = nil
        end
      end
      # ステップ 6 に移行
      battler.phase = 6
    end
  end
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 6 : リフレッシュ)
  #--------------------------------------------------------------------------
  def update_phase4_step6(battler)
      # ★★★ 技能释放完毕，触发消失 ★★★
  if @skill_name_window
    @skill_name_window.hide
  end
    # カメラを戻す
    
     if @camera == battler
       @spriteset.screen_target(0, 0, 1.0)
       @camera = nil
     end
    # SkillLearning
   if battler.target[0].is_a?(Game_Actor) and battler.current_action.kind == 1
      for target in battler.target
        if target.is_a?(Game_Actor)
          skill_learning(target, target.class_id,
                          battler.current_action.skill_id)
        end
      end
    end
    # アクション強制対象のバトラーをクリア
    if battler.current_action.forcing == true and
        battler.current_action.force_kind == 0 and
        battler.current_action.force_basic == 0 and
        battler.current_action.force_skill_id == 0
      $game_temp.forcing_battler = nil
      battler.current_action.forcing = false
    end
    refresh_phase(battler)
    speller = synthe?(battler)
    if speller != nil
      for spell in speller
        if spell != battler
          refresh_phase(spell)
        end
      end
      synthe_delete(speller)
    end
    # コモンイベント ID が有効の場合
    if battler.event > 0
      # イベントをセットアップ
      common_event = $data_common_events[battler.event]
      #$game_system.battle_interpreter.setup(common_event.list, 0)
      ##########################################
      ##### 配合RATB公共事件脚本 #####
      #battler.trigger_common_event(battler.event,false) #触发事件
      battler.trigger_common_event(battler.event,true)
      #if battler.is_a?(Game_Enemy) #### 敌人的id做成负数
      #  $触发公共事件的角色ID = -battler.id 
      #  $触发公共事件的角色站位排序 = -$game_troop.ordinal(battler)
      #else
      #  $触发公共事件的角色ID = battler.id
      #  $触发公共事件的角色站位排序 = $game_party.ordinal(battler)
      #end
      #$触发公共事件的角色行动 = battler.current_action.clone #记录角色行动
      #$触发公共事件的角色行动属性 = []
      #case battler.current_action.kind
      #  when 0 #普攻
      #    $触发公共事件的角色行动属性 = battler.element_set
      #  when 1 #技能
      #    $触发公共事件的角色行动属性 = $data_skills[battler.current_action.skill_id].element_set
      #  when 2 #物品
      #    $触发公共事件的角色行动属性 = $data_items[battler.current_action.item_id].element_set
      #end      
      ##########################################
    end
    act = 0
    for actor in $game_party.actors + $game_troop.enemies
      if actor.movable?
        act += 1
      end
    end
    if @turn_cnt >= act and act > 0
      @turn_cnt %= act
      $game_temp.battle_turn += 1
      # バトルイベントの全ページを検索
      for index in 0...$data_troops[@troop_id].pages.size
        # イベントページを取得
        page = $data_troops[@troop_id].pages[index]
        # このページのスパンが [ターン] の場合
        if page.span == 1
          # 実行済みフラグをクリア
          $game_temp.battle_event_flags[index] = false
        end
      end
    end
    battler.phase = 1
    @action_battlers.delete(battler)
     #@skill_name_window.update if @skill_name_window
  end
  #--------------------------------------------------------------------------
  # ● メイン処理
  #--------------------------------------------------------------------------
  alias xrxs_bp19_main main
  def main
    # コンボヒットウィンドウを作成
    @combohit_window = Window_ComboHit.new
    # 呼び戻す
    xrxs_bp19_main
    # ウィンドウを解放
    @combohit_window.dispose
    # コンボクリア
   # $game_party.actors.each {|actor| actor.combohit_clear}
   ($game_party.actors+$game_party.followers).each {|actor| actor.combohit_clear}
  end
  #--------------------------------------------------------------------------
  # ● フレーム更新
  #--------------------------------------------------------------------------
  # 移动到RATB统一CP中
  #alias xrxs_bp19_update update
  #def update
  #  # フレーム更新
  #  @combohit_window.update
  #  $game_party.actors.each {|actor| actor.combohit_update}
  #  $game_troop.enemies.each{|enemy| enemy.combohit_update}
    # 呼び戻す
  #  xrxs_bp19_update
  #end
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 5 : ダメージ表示)
  #--------------------------------------------------------------------------
  alias xrxs_bp19_update_phase4_step5 update_phase4_step5
  def update_phase4_step5(battler)
    # 呼び戻す
    xrxs_bp19_update_phase4_step5(battler)
    # コンボ数の最も高いターゲットを探す
    max = 0
    hit_target = nil
    for target in battler.target
      if target.combohit > max
        max = target.combohit
        hit_target = target
      end
    end
    if max >= 2 and !hit_target.nil?
      #@combohit_window.x = hit_target.is_a?(Game_Enemy) ? 512 : 80
      @combohit_window.refresh(hit_target, hit_target.combohit_duration)
      #检测连击数称号
#      check_combohit(max,hit_target)
    end
  end  
end

#==============================================================================
# ■ Game_Battler (分割定義 1)
#------------------------------------------------------------------------------
# 　バトラーを扱うクラスです。このクラスは Game_Actor クラスと Game_Enemy クラ
# スのスーパークラスとして使用されます。
#==============================================================================

class Game_Battler
  #--------------------------------------------------------------------------
  # ● 公開インスタンス変数追加
  #--------------------------------------------------------------------------
  attr_accessor :total_damage              # 総ダメージ
  #--------------------------------------------------------------------------
  # ● オブジェクト初期化
  #--------------------------------------------------------------------------
  alias :initialize_straight :initialize
  def initialize
    initialize_straight
    @total_damage = {}
  end
  #--------------------------------------------------------------------------
  # ● 存在判定
  #--------------------------------------------------------------------------
  def exist?
    return (not @hidden and (@hp > 0 or @immortal or not @total_damage.empty?))
  end
  #--------------------------------------------------------------------------
  # ● 残HP予測
  #--------------------------------------------------------------------------
  def rest_hp
    # rest_hp に現HPを代入
    rest_hp = @hp
    # バトラーが受ける全ダメージをrest_hpに反映させる
    for total in @total_damage
      for pre_damage in total[1]
        if pre_damage[0].is_a?(Numeric)
          rest_hp -= pre_damage[0]
        end
        if pre_damage[2].is_a?(Numeric)
          rest_hp += pre_damage[2]
        end
      end
    end
    return rest_hp
  end
end
# 将原生RGSS的全局公开连击方法收拢到战斗角色类，公式保持不变。
class Game_Battler
  #--------------------------------------------------------------------------
  # ● 公開インスタンス変数
  #--------------------------------------------------------------------------
  def combohit
    @combohit = 0 if @combohit.nil?
    return @combohit
  end
  def combohit=(value)
    @combohit=value
    @combohit=0 if @combohit<0
  end
  def combohit_duration
    @combohit_duration = 0 if @combohit_duration.nil?
    return @combohit_duration
  end
  #--------------------------------------------------------------------------
  # ○ コンボヒットを更新
  #--------------------------------------------------------------------------  
  def combohit_update
    # 例外補正
    @combohit_duration = 0 if @combohit_duration.nil?
    # カウント
    if @combohit_duration > 0 and $game_temp.battle_main_phase and $scene.action_battlers.empty?
      @combohit_duration -= 1
      # のけぞり時間終了時、コンボ数をリセット
      if @combohit_duration == 0
        @combohit = 0 
      end
    end
  end
  #--------------------------------------------------------------------------
  # ○ コンボヒットをカウント
  #--------------------------------------------------------------------------  
  def combohit_count
    # 例外補正
    @combohit = 0 if @combohit.nil?  
    # カウント
    @combohit += 1
    @combohit_duration = XRXS_BP19::COMBOHIT_DURATION
  end
  #--------------------------------------------------------------------------
  # ○ コンボヒットをクリア
  #--------------------------------------------------------------------------  
  def combohit_clear
    @combohit = nil
    @combohit_duration = nil
  end
#==============================================================================
# ■ Game_Actor
#------------------------------------------------------------------------------
# 　アクターを扱うクラスです。このクラスは Game_Actors クラス ($game_actors)
# の内部で使用され、Game_Party クラス ($game_party) からも参照されます。
#==============================================================================

end # Game_Battler：连击读取、计数、持续时间与清理

class Game_Actor < Game_Battler
  #--------------------------------------------------------------------------
  # ● 公開インスタンス変数
  #--------------------------------------------------------------------------
  def change_weapon(id)
    @weapon_id = id
  end
end

class Sprite_Battler < RPG::Sprite
  attr_accessor :_animation
end



module RPG
  class Animation
    def name
      if @new_name.nil?
        name_setting()
      end
      return @new_name
    end
    
    def id
      if @new_name.nil?
        name_setting()
      end
      return @id
    end 
    
    def options
      if @options.nil?
        name_setting()
      end
      return @options
    end
    
    def name_setting
      names = @name.split(/ +\\/)
      @new_name = names.shift
      if @new_name.nil?
        @new_name = ''
      end
      @options = {}
      while not names.empty?
        str = names.shift
        option = str.split(/[,\[\]]/)
        key = option.shift
        for i in 0...option.size
          option[i] = option[i].to_i
        end
        @options[key] = option
      end
    end
    
  end
end