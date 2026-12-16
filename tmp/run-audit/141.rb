# スキル使用時媒体消費 Ver 1.00
# 配布元?サポートURL
# http://members.jcom.home.ne.jp/cogwheel/

# 增加了状态消费
# 请放在|-RTAB连击+连击数-计算部分脚本后面

# 不消耗胶卷的射影机技能编号
$节能减排 = 12800000

#不消耗菲林的开关编号
$节能减排开关 = 80500000000

#==============================================================================
# ■ Game_Actor
#------------------------------------------------------------------------------
# 　アクターを扱うクラスです。このクラスは Game_Actors クラス ($game_actors)
# の内部で使用され、Game_Party クラス ($game_party) からも参照されます。
#==============================================================================

class Game_Battler
  
    ##消耗状态功能使用格式
    #when "技能名"
    # return [[状态编号,是否消耗状态]]
    
    #例如:
    #
    #when "藤原「灭罪寺院伤」」"
    #  return [[19,true,1]] #第一个选项：true表明会消耗状态,false表示不会,nil表示状态存在时不能使用技能
    #                       #第二个选项：使用技能后减少的状态持续回合数
                            #            上一选项为true时，剩余回合数为0时取消状态
                            #            上一选项为false时，剩余回合数为0时不取消状态
                            #            剩余回合数不足时会无法发动技能
                            #            不设定时，若上一选项为true,直接消除状态
                            #                      若上一选项为false，保持状态不变
   # 例2:
   # when "不灭「不死鸟之尾」"
   #    return [[47,false,1]] #每次使用不灭「不死鸟之尾」的时候都会消耗1回合47号状态，状态不会因此消失
   # 例3:
   # when "爆流破风返"
   #    return [[53,true]] #每次使用爆流破风返都会直接消耗一个53号状态
   
  #--------------------------------------------------------------------------
  # ● 消耗状态設定
  #--------------------------------------------------------------------------
  def prerequisite(skill_id)          
    case $data_skills[skill_id].name
      #  when "投影·魔弹五段击"
      # return [[964,false]] #true表明会消耗状态
       when"魔炮「超究极火花」"
       return [[64,nil]]
       when"恋心「二重火花」"
       return [[62,nil]]
       when"恋符「极限火花」"
       return [[61,nil]]
       when"光符「地球光」"
       return [[61,nil]]
       when"「彗星」"
       return [[60,nil]]
      when"魔操「回归虚无」"
       return [[64,nil]]
       when"灵符「梦想封印　集」"
       return [[60,nil]]
       when"灵符「梦想封印　散」"
       return [[59,nil]]
       when"散灵「梦想封印　寂」"
       return [[62,nil]]
       when"宝具「阴阳鬼神玉」"
       return [[60,nil]]
       when"神技「天霸风神脚」"
       return [[59,nil]]
       when"神技「不可思议的御币」"
       return [[59,nil]]
       when"梦符「封魔阵」"
       return [[61,nil]]
       when"神技「八方鬼缚阵」"
       return [[62,nil]]
       when"梦符「四重结界」"
       return [[63,nil]]
       when"神技「八方龙杀阵」"
       return [[64,nil]]
       when"光灵「神灵宝珠」"
       return [[60,nil]]
       when"梦符「梦想亚空穴」"
       return [[61,nil]]
       when"「梦想天生」"
       return [[64,nil]]

       
       when"蛇符「神代大蛇」"
       return [[253,true,2]]
       when"蛙符「操纵蛤蟆」"
       return [[253,true,2]]
       when"奇迹「客星辉煌之夜」"
       return [[253,true,3]]
       when"大奇迹「八坂之神风」"
       return [[253,true,3]]
       when"秘法「九字切」"
       return [[253,true,2]]
       when"开海「摩西之奇迹」"
       return [[253,true,5]]
       when"秘术「遗忘之祭仪」"
       return [[253,true,6]]
       when"神德「五谷丰穰米之浴」"
       return [[253,true,6]]
       when"奇迹「白昼的客星」"
       return [[253,true,4]]
       when"奇迹「神秘果」"
       return [[253,true,15]]

       when"「星之剑护法」"
       return [[64,nil]]
       when"超人「圣白莲」"
       return [[64,nil]]
       when"习合「垂迹大日如来」"
       return [[111,false,1]]
       when"狂符「幻视调律」"
       return [[61,nil]]
       
       when"生药「国士无双之药」"
       return [[61,nil]]
       when"惑视「离圆花冠」"
       return [[61,nil]]
       when"月眼「月兔远隔催眠术」"
       return [[62,nil]]
       when"懒惰「生神停止」"
       return [[62,nil]]
       when"赤眼「望见圆月」"
       return [[63,nil]]
       when"幻爆「近眼花火」"
       return [[63,nil]]
       when"「幻胧月睨」"
       return [[64,nil]]
       when"「猛虎内劲破」"
       return [[64,nil]]
       when"「崩山彩极炮」"
       return [[59,nil]]
       when"「三才落樱脚」"
       return [[61,nil]]
       when"「五螺旋风掌」"
       return [[60,nil]]
       when"「落英神剑掌」"
       return [[61,nil]]
       when"「方波星脉弹」"
       return [[59,nil]]
       when"「全人类的绯想天」"
       return [[184,false]]
       when"「全妖怪的绯想天」"
       return [[184,false]]
       when"雾雨「绯想天火之雾雨」"
       return [[179,false]]
       when"冰雹「冬日无尽之冰雪」"
       return [[180,false]]
       when"极光「非非想天之威光」"
       return [[181,false]]
       when"快晴「极乐天人之飞翔」"
       return [[182,false]]
       when"天气雨「粗暴而又像母亲般的大地啊」"
       return [[183,false]]
       when"光学「光学迷彩」"
       return [[61,nil]]
       when"河童科技「延展手臂」"
       return [[60,nil]]
       when"河童科技「河童大钻头」"
       return [[59,nil]]
       when"河童科技「空中冲击球」"
       return [[63,nil]]
       when"河童科技「黄瓜音响系统」"
       return [[62,nil]]
       when"河童科技「高精度修理技术」"
       return [[61,nil]]
       when"「SuperScope3D」"
       return [[64,nil]]
       when"迎轩辕"
       return [[53,true]]
       when"稗田「愈伤结界」"
       return [[62,nil]]
       when"稗田「回灵结界」"
       return [[62,nil]]
       when"稗田「二重朱雀结界」"
       return [[63,nil]]
       when"稗田「四象白虎结界」"
       return [[63,nil]]
       when"稗田「六方玄武结界」"
       return [[63,nil]]
       when"稗田「八卦青龙结界」"
       return [[63,nil]]
       when"稗田「幻象结界」"
       return [[64,nil]]
       when"稗田「侘寂结界」"
       return [[64,nil]]
       when"稗田「星曜结界」"
       return [[64,nil]]
       when"稗田「神灵结界」"
       return [[64,nil]]
       #true表明会消耗状态 
     end
    ###人偶相关技能状态
    for msname in MARIONETTE_SKILLS.keys
      set = MARIONETTE_SKILLS[msname]
      for id in set
        if skill_id == id
          for state in $data_states.reverse
            if state.name == msname
              return [[state.id,false]]
            end
          end
        end
      end
    end
    ###
    return false
  end
end

class Game_Actor < Game_Battler
    
  #--------------------------------------------------------------------------
  # ● 媒体の設定
  #--------------------------------------------------------------------------
  
  # 这里设置的物品消耗不会提示给玩家
   def medium(skill_id)
    case $data_skills[skill_id].name
     when "魔炮111「超究极火花」"
      return [ ["浦岛糖果", 9]]
     when "科学急救改良"
      return [ ["秘制红药水", 4]]
     when "写真·幻想风靡"
      return [ ["零式菲林", 1]]
    end
    
    ###数码射影机相关###
    unless self.weapon_id == $节能减排 or $game_switches[$节能减排开关] == true
      case $data_skills[skill_id].name
        when "退魔弹α型"
          return [ ["退魔弹α型", 1]]
        when "退魔弹β型"
        return [ ["退魔弹β型", 1]]
          when "退魔弹γ型"
        return [ ["退魔弹γ型", 1]]
      end
    end
    return false
  end
  #--------------------------------------------------------------------------
  # ● アイテム名からアイテムIDへの変換
  #--------------------------------------------------------------------------
  def item_name(name)
    for item in $data_items
      if item != nil and name == item.name
        return item.id
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● スキルの使用可能判定
  #     skill_id : スキル ID
  #--------------------------------------------------------------------------
  def skill_can_use?(skill_id)
    items = medium(skill_id)
    if items
      for item in items
        id = item_name(item[0])
        if $game_party.item_number(id) < (item[1] == nil ? 1 : item[1])
          return false
        end
      end
    end
    consumed_states = prerequisite(skill_id)  
    if consumed_states != false
      for consumed_state in consumed_states
        id = consumed_state[0]
        if self.state?(id) == false and consumed_state[1] != nil
          return false
        elsif self.state?(id) == true and consumed_state[1] == nil
          return false
        end
        # 消耗回合数的情况
        if self.state?(id) == true and consumed_state[2] != nil
          if states_turn[id] < consumed_state[2] and states_turn[id] >= 0
            unless consumed_state[1] == true
              return false
            end
          end
        end
      end
    end
    ###### 不死鸟真态天赋相关判断 #############
    if self.state?($不死鸟真态状态编号)
      unless $data_skills[skill_id].element_set.include?(1) or skill_id==724 or skill_id==725
        #在此状态下，妹红无法使用火焰系以外的技能。
        return false
      end
    end
    ###########################################
    if $data_skills[skill_id].atk_f > 0 and (self.state?(70) && skill_id !=724000 && skill_id !=7250000) and self.id!=10000 #封技
      return false
    end
    if $data_skills[skill_id].atk_f > 0 and (self.state?(7180000) && skill_id !=724000 && skill_id !=725000) and self.id!=100000000 #封技
      return false
    end
    
    return super
  end
end

class Game_Enemy < Game_Battler
#--------------------------------------------------------------------------
  # ● スキルの使用可能判定
  #     skill_id : スキル ID
  #--------------------------------------------------------------------------
  def skill_can_use?(skill_id)
    consumed_states = prerequisite(skill_id)  
    if consumed_states != false
      for consumed_state in consumed_states
        id = consumed_state[0]
        if self.state?(id) == false and consumed_state[1] != nil
          return false
        elsif self.state?(id) == true and consumed_state[1] == nil
          return false
        end
        # 消耗回合数的情况
        if self.state?(id) == true and consumed_state[2] != nil
          if states_turn[id] < consumed_state[2] and states_turn[id] >= 0
            unless consumed_state[1] == true
              return false
            end
          end
        end
      end
    end
    ###########################################
    
    
    return super
  end
end
#==============================================================================
# ■ Scene_Battle (分割定義 4)
#------------------------------------------------------------------------------
# 　バトル画面の処理を行うクラスです。
#==============================================================================

class Scene_Battle
  
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 6 : リフレッシュ)
  #--------------------------------------------------------------------------
  alias state_update_phase4_step6_zunk20100712 update_phase4_step6
  def update_phase4_step6(battler)
    # 媒体使用
    if battler.is_a?(Game_Actor) and battler.current_action.kind == 1 ###必须是在使用技能
      items = battler.medium(@skill.id)
      if items
        for item in items
          id = battler.item_name(item[0])
          num = item[1] == nil ? 1 : item[1]
          $game_party.gain_item(id, -num)
        end
      end
    end
    # 状态使用
    consumed_states = battler.prerequisite(@skill.id)  
    if consumed_states != false
      for consumed_state in consumed_states 
        id = consumed_state[0]
        if consumed_state[2].nil?
          if consumed_state[1] == true      
            battler.remove_state(id)
          end
        else # 消耗回合数的情况
          if battler.state?(id)
            if battler.states_turn[id] >= 0
              if battler.states_turn[id] >= consumed_state[2]
                battler.states_turn[id] -= consumed_state[2]
              else
                battler.remove_state(id) if consumed_state[1] == true 
              end   
            end
          end
        end
      end
    end
    
    state_update_phase4_step6_zunk20100712(battler)
    @skill = nil ##########
  end
end



#==============================================================================
# ■ Scene_Skill
#------------------------------------------------------------------------------
# 　スキル画面の処理を行うクラスです。
#==============================================================================

class Scene_Skill
  
   def update_target
    # 按下 B 键的情况下
    if Input.trigger?(Input::B)
      # 演奏取消 SE
      $game_system.se_play($data_system.cancel_se)
      # 删除目标窗口
      @skill_window.active = true
      @target_window.visible = false
      @target_window.active = false
      return
    end
    # 按下 C 键的情况下
    if Input.trigger?(Input::C)
      # 因为 SP 不足而无法使用的情况下
      unless @actor.skill_can_use?(@skill.id)
        # 演奏冻结 SE
        $game_system.se_play($data_system.buzzer_se)
        return
      end
      
      #statistic
      #p 111
      $game_party.add_stats_action("skill",@skill.id,@actor.id)
      #p $game_party.get_stats_action("skill",@skill.id,@actor.id)
      
      ##清除target
      @actor.target = []
      @actor.damage[@actor]=nil
      @actor.damage_sp[@actor]=nil
      # 目标是全体的情况下
      if @target_window.index == -1
        # 对同伴全体应用特技使用效果
        used = false
        for i in $game_party.actors
          @actor.target.push(i)
        end
        for i in $game_party.actors
          used |= i.skill_effect(@actor, @skill)
        end
      end
      # 目标是使用者的情况下
      if @target_window.index <= -2
        # 对目标角色应用特技的使用效果
        target = $game_party.actors[@target_window.index + 10]
        @actor.target.push(@actor)
        used = target.skill_effect(@actor, @skill)
      end
      # 目标是单体的情况下
      if @target_window.index >= 0
        # 对目标角色应用特技的使用效果
        target = $game_party.actors[@target_window.index]
        @actor.target.push(target)
        used = target.skill_effect(@actor, @skill)
      end
      # 使用特技的情况下
      if used
        if @actor.is_a?(Game_Actor)
          items = @actor.medium(@skill.id)
          if items
            for item in items
              id = @actor.item_name(item[0])
              num = item[1] == nil ? 1 : item[1]
              $game_party.gain_item(id, -num)
            end
          end
        end
        # 状态使用
        consumed_states = @actor.prerequisite(@skill.id)  
        if consumed_states != false
          for consumed_state in consumed_states
            id = consumed_state[0]
            if consumed_state[2].nil?
              if consumed_state[1] == true
                @actor.remove_state(id)
              end
            else # 消耗回合数的情况
              if @actor.state?(id)
                if @actor.states_turn[id] >= 0
                  if @actor.states_turn[id] >= consumed_state[2]
                    @actor.states_turn[id] -= consumed_state[2]
                  else
                    @actor.remove_state(id) if consumed_state[1] == true 
                  end   
                end
              end
            end   
          end
        end

        # 演奏特技使用时的 SE
        $game_system.se_play(@skill.menu_se)
        # 消耗 SP
        @actor.sp -= @skill.sp_cost(@actor)
        # 再生成各窗口内容
        @status_window.refresh
        @skill_window.refresh
        @target_window.refresh
        @skill_window.update_help
        # 全灭的情况下
        if $game_party.all_dead?
          # 切换到游戏结束画面
          $scene = Scene_Gameover.new
          return
        end
        # 公共事件 ID 有效的情况下
        if @skill.common_event_id > 0
          # 预约调用公共事件
          @actor.trigger_common_event(@skill.common_event_id)
          $game_temp.common_event_id = @skill.common_event_id          
          # 关闭菜单
          $menu_exit = true
          # 切换到地图画面
          $scene = Scene_Map.new          
          return
        end
      end
      # 无法使用特技的情况下
      unless used
        # 演奏冻结 SE
        $game_system.se_play($data_system.buzzer_se)
        $game_party.cancel_stats_action("skill",@skill.id,@actor.id)
        @skill_window.update_help
      end
      return
    end
  end
  
end
