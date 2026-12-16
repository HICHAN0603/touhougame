# 本脚本请紧接在 |-RTAB连击+连击数-计算部分脚本后面

# 更新了-RTAB连击+连击数-计算部分脚本 2010 09 07

# 增加装备触发公共事件 2010 12 08

# 允许在运行事件或者运行外部脚本间选择 2011 08 25
# 当装备触发公共事件/状态触发公共事件中事件编号设定为字符串时
# 将会到Scripts目录中读取对应名字的外部脚本

#==============================================================================
# ■ Scene_Battle (分割定義 4)
#------------------------------------------------------------------------------
# 　バトル画面の処理を行うクラスです。
#===================================================元素盾效果===========================
# アニメに強さ０のフラッシュが存在した場合、
# 赤：倍率 緑：＋スキル?アイテムID でダメージ計算を行う。

class Scene_Battle  
  
  
  $不能连续触发公共事件编号 = [31]
  #指定公共事件不能由同一个人连续多次触发
  
  #########################
  $制作一个物品就提高价格最大体力装备ID = 128999999999999999999999
  
#################################
  # 事件记录
  $装备触发公共事件 = {}
  # 装备指定装备后每指定回合触发公共事件
  # 格式：$装备触发公共事件[[装备类型,装备ID]] = [事件编号,触发间隔,等待回合]
  # 装备类型：true为武器，false为防具, nil为状态
  # 例:$装备触发公共事件[[true,1]]=[12,5,2] #玩家装备1号武器后每5回合触发一次12号公共事件，从角色第2次行动开始
  ## 开始回合为0时会在战斗开始时立刻执行事件
  $装备触发公共事件[[false,254]]=[44,5,2] ## 
  $装备触发公共事件[[false,266]]=[45,15,2] ##亡灵灯
  $装备触发公共事件[[false,269]]=[46,6,2] ##阴阳玉 
  $装备触发公共事件[[false,271]]=[47,8,1] ##
  $装备触发公共事件[[false,276]]=[48,8,2] ##
  $装备触发公共事件[[false,278]]=[49,15,2] ##
  $装备触发公共事件[[false,279]]=[52,10,2] ##百宝袋
  $装备触发公共事件[[false,281]]=[53,8,2] ##独裁者
  $装备触发公共事件[[false,281]]=[53,8,2] ##独裁者
  $装备触发公共事件[[false,289]]=[55,1,1] ##鼠槌
  $装备触发公共事件[[nil,146]]=[101,1,1] ##帕秋莉
  $装备触发公共事件[[nil,178]]=[102,3,1] ##天子
  $装备触发公共事件[[true,114]]=[70,1,1] ## 博士充电
 
  ###天子EX
  
#  $装备触发公共事件[[true,119]]=["actor = $触发公共事件的角色
#  if actor.state?(114)
#    unless actor.states_turn[114].nil?
#      actor.states_turn[114] += 2 
 #   end
 # else
 #   actor.add_state(114)
  #  actor.states_turn[114] = 2 
   # $scene.status_window.refresh
 # end",1,1]
  ###铃仙EX
  
  $装备触发公共事件[[nil,151]]=["actor = $触发公共事件的角色
  state_ids=[2,3,4,5,6,7,8,32,33,35,37,39,41,46,53,59,60,61,62,63,64,86,342 ] #要传染的状态ids
  g=[]
  s=[]
  for state_id in state_ids
    if actor.state?(state_id)
      s.push(state_id)
    end
  end
  if actor.is_a?(Game_Actor)
    group = $game_party.actors
  else
    group = $game_troop.enemies
  end
  for e in group
    if e.exist? and e!=actor
      g.push(e)
    end
  end
  unless g.empty?
    a = g[rand(g.size)]
    for state_id in s
      a.add_state(state_id) unless a.state?(state_id)
    end
    $scene.status_window.refresh if a.is_a?(Game_Actor)
  end
  ",1,1] ##经过状态触发

  
  #################################
  # 事件记录
  $触发公共事件的角色ID = nil #### 最近一个通过本脚本发动公共事件的角色id，在对应的公共事件中读取这个变量就可以知道是谁触发了这个事件。
                              #### 为了表示区别，敌人角色的ID是负数。比如原来id为13的敌人在此记为-13
  
  $触发公共事件的角色 = nil   #### 最近一个通过本脚本发动公共事件的角色对象，在对应的公共事件中读取这个变量就可以知道是谁触发了这个事件。
                           
                              
  $触发公共事件的角色站位排序 = nil 
                              #### 最近一个通过本脚本发动公共事件的角色的站位排序，方便强制行动等脚本的使用
                              #### 为了表示区别，敌人角色的站位是负数

  ###下面这两个其实只能记录本回合行动的角色的属性，包括强制行动，如果是被动触发的无法记录                            
                              
  $触发公共事件的角色行动 = nil                            
                              #### 最近一个通过本脚本发动公共事件的角色所发动的行动
                              #### 这是一个Game_BattleAction对象
                              
  $触发公共事件的角色行动属性 = [] 
                              #### 这是一个数组
                              
  ####行动后执行公共事件
##########################################################################  
  
  $行动后执行公共事件列表 = {} 
# 格式：
#  $行动后执行公共事件列表[0] = 
#  { "行动ID"        =>2,    #### 角色进行该项行动时会触发事件
#                            #### 0为普攻，1为技能，2为物品，-1表示任意行动   

#    "开关ID"        =>0,    #### 该开关打开时，允许行动后执行该事件，为0表示无论何时都执行 
#    "角色ID"        =>1,    #### 针对的角色ID，填0表示任意角色
#    "是否为玩家角色"=>true, #### 为true时表明该ID是玩家，否则为敌人
#    "事件ID"        =>20    #### 符合条件时，行动后执行的公共事件ID
#  }

  $行动后执行公共事件列表[1] = 
  { "行动ID"        =>-1,
    "开关ID"        =>0, 
    "角色ID"        =>1400,
    "是否为玩家角色"=>true,
    "事件ID"        =>31
  }
  $行动后执行公共事件列表[2] = 
  { "行动ID"        =>-1,
    "开关ID"        =>9, 
    "角色ID"        =>299,
    "是否为玩家角色"=>false,
    "事件ID"        =>50
  }
  $行动后执行公共事件列表[3] = 
  { "行动ID"        =>-1,
    "开关ID"        =>46, 
    "角色ID"        =>14,
    "是否为玩家角色"=>true,
    "事件ID"        =>125
  }
  $行动后执行公共事件列表[4] = 
  { "行动ID"        =>0,
    "开关ID"        =>0, 
    "角色ID"        =>23,
    "是否为玩家角色"=>true,
    "事件ID"        =>135
  }
    $行动后执行公共事件列表[5] = 
  { "行动ID"        =>-1,
    "开关ID"        =>286, 
    "角色ID"        =>3,
    "是否为玩家角色"=>true,
    "事件ID"        =>108
  }
      $行动后执行公共事件列表[6] = 
  { "行动ID"        =>0,
    "开关ID"        =>0, 
    "角色ID"        =>3,
    "是否为玩家角色"=>true,
    "事件ID"        =>126
  }#芙兰四重
  
#神隐
  ####状态结束时执行公共事件
##########################################################################

    $状态结束时执行公共事件列表 = {} 
# 格式：
#  $状态结束时执行公共事件列表[0] = 
#  { "状态ID"        =>13    #### 该状态结束时会触发公共事件,-1表示任何状态

#    "开关ID"        =>0,    #### 该开关打开时，允许状态结束时执行该事件，为0表示无论何时都执行 
#    "角色ID"        =>1,    #### 针对的角色ID，填0表示任意角色
#    "是否为玩家角色"=>true, #### 为true时表明该ID是玩家，否则为敌人
#    "事件ID"        =>20,    #### 符合条件时，行动后执行的公共事件ID
#    "只能在自然消除时触发" =>false, #### 为true时只有在状态自动消除时才能触发事件
#    "即时执行"  => false               ###为true时不经过事件处理直接执行
#}

# 状态ID可为状态名，事件ID里可以直接写需要执行的代码
# 2011 09 18
  
  
    $状态结束时执行公共事件列表[1] = 
  { "状态ID"        =>97,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>0,
    "事件ID"        =>11,
    "只能在自然消除时触发" =>false,
    "即时执行"  => true
  } 
      $状态结束时执行公共事件列表[2] = 
  { "状态ID"        =>150,
    "开关ID"        =>0, 
    "是否为玩家角色"=>false,
    "角色ID"        =>0,
    "事件ID"        =>119,
    "只能在自然消除时触发" =>false,
    "即时执行"  => true
  } 
      $状态结束时执行公共事件列表[3] = 
  { "状态ID"        =>136,
    "开关ID"        =>0, 
    "是否为玩家角色"=>false,
    "角色ID"        =>0,
    "事件ID"        =>82,
    "只能在自然消除时触发" =>false,
    "即时执行"  => true
  } 
      $状态结束时执行公共事件列表[4] = 
  { "状态ID"        =>154,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>0,
    "事件ID"        =>127,
    "只能在自然消除时触发" =>true,
    "即时执行"  => true
  } 
      $状态结束时执行公共事件列表[5] = 
  { "状态ID"        =>159,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>0,
    "事件ID"        =>83,
    "只能在自然消除时触发" =>false,
    "即时执行"  => true
  } 
      $状态结束时执行公共事件列表[6] = 
  { "状态ID"        =>187,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>0,
    "事件ID"        =>24,
    "只能在自然消除时触发" =>false,
    "即时执行"  => true
  }
      $状态结束时执行公共事件列表[7] = 
  { "状态ID"        =>155,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>0,
    "事件ID"        =>133,
    "只能在自然消除时触发" =>true,
    "即时执行"  => true
  }
     $状态结束时执行公共事件列表[8] = 
  { "状态ID"        =>196,
    "开关ID"        =>0, 
    "是否为玩家角色"=>false,
    "角色ID"        =>0,
    "事件ID"        =>20,
    "只能在自然消除时触发" =>false,
    "即时执行"  => true
   } 
    $状态结束时执行公共事件列表[9] = 
  { "状态ID"        =>210,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>0,
    "事件ID"        =>107,
    "只能在自然消除时触发" =>false,
    "即时执行"  => true
   } 
    $状态结束时执行公共事件列表[10] = 
  { "状态ID"        =>239,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>0,
    "事件ID"        =>184,
    "只能在自然消除时触发" =>true,
    "即时执行"  => true
   } 
    $状态结束时执行公共事件列表[11] = 
  { "状态ID"        =>254,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>0,
    "事件ID"        =>"state/160_神隐_remove",
    "只能在自然消除时触发" =>false,
    "即时执行" => true
  }
      $状态结束时执行公共事件列表[12] = 
  { "状态ID"        =>255,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>0,
    "事件ID"        =>"state/160_神隐_remove",
    "只能在自然消除时触发" =>false,
    "即时执行" => true
  }
      $状态结束时执行公共事件列表[13] = 
  { "状态ID"        =>260,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>0,
    "事件ID"        =>39,
    "只能在自然消除时触发" =>false,
    "即时执行"  => true
   } #爱丽丝人偶炸弹

  $common_event_queue = []
 #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 6 : リフレッシュ)
  #--------------------------------------------------------------------------
  def update_common_events
    if !($game_system.battle_interpreter.running?) and !($common_event_queue.empty?) and @action_battlers.empty?
      #if judge
        #$common_event_queue.clear
      #else
       event_set = $common_event_queue.shift
        $触发公共事件的角色ID = event_set[1] # 触发者id
        $触发公共事件的角色站位排序 = event_set[2] # 角色站位
        $触发公共事件的角色 = event_set[3] # 角色对象
        ####允许在运行事件或者运行外部脚本间选择
        if event_set[0].is_a?(Numeric)
          if $不能连续触发公共事件编号.include?(event_set[0])
            new_queue = []
            for set in $common_event_queue
              if set[0] == event_set[0] and set[1] == event_set[1]
                next
              else
                new_queue.push(set)
              end
            end
            $common_event_queue = new_queue
          end
          common_event = $data_common_events[event_set[0]] # 事件id
          $game_system.battle_interpreter.setup(common_event.list,0) #开始事件
       else
         flag = load_script(event_set[0],event_set)
          eval(event_set[0]) unless flag
        end 
      #end
    end
  end
 #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ ステップ 6 : リフレッシュ)
  #--------------------------------------------------------------------------
  alias event_update_phase4_step6_zunk20100530 update_phase4_step6
  def update_phase4_step6(battler)
    
    battler_sprite = get_battler_sprite(battler)
    
    ##########################################
#    Talent.天赋角色行动后处理(battler,battler_sprite,@skill)
    ##########################################
    
    ###############################333
    ##元素盾效果
    for enemy in battler.target
      if enemy.is_a?(Game_Enemy)
        if enemy.state?(240)
          elements = []
          case battler.current_action.kind
          when 0 #普攻
            if battler.current_action.basic == 0
              elements = battler.element_set 
            end
          when 1 #技能
            elements = $data_skills[battler.current_action.skill_id].element_set
          when 2 #物品
            elements = $data_items[battler.current_action.item_id].element_set
          end
          noelement=true
          for i in 0...7
            if elements.include?(i+1)
              noelement=false
              break
            end
          end
          if noelement
            enemy.add_state(239) ##无属性吸收
          else
            for i in 0...7
              enemy.remove_state(231+i)
            end
            for i in 0...7
              if elements.include?(i+1)
                pre = (i-1+7)%7
                suf = (i+1)%7
                for j in 0...7
                  next if j==pre or j==suf
                  enemy.add_state(231+j)
                end
              end
            end
          end
        end
      end
    end
    ##################################
    #######双人链接######
    for enemy in battler.target
      if enemy.is_a?(Game_Enemy)    
        if enemy.state?(192) 
          hp_a = $game_troop.enemies[0].hp
          hp_b = $game_troop.enemies[1].hp
          
          if hp_a == 0 && hp_b == 0
            $game_troop.enemies[0].immortal = false
            $game_troop.enemies[1].immortal = false
          end
          if hp_a == 0 && hp_b != 0
            $game_troop.enemies[0].combohit=$game_variables[36]
          end
          if hp_a != 0 && hp_b == 0
            $game_troop.enemies[1].combohit=$game_variables[37]
          end
          
          maxhp_a = $game_troop.enemies[0].maxhp
          maxhp_b = $game_troop.enemies[1].maxhp
          total_hp = hp_a + hp_b
          total_maxhp = maxhp_a + maxhp_b
          $game_troop.enemies[0].hp = total_hp * (maxhp_a.to_f/total_maxhp.to_f)
          $game_troop.enemies[1].hp = total_hp * (maxhp_b.to_f/total_maxhp.to_f)
          
          
          #print total_hp
          #print maxhp_a.to_f/total_maxhp.to_f
          #print maxhp_b.to_f/total_maxhp.to_f
          #print total_maxhp
        end    
      end
    end
    
    event_update_phase4_step6_zunk20100530(battler)
    ############################################################
    if battler.movable? #可以下指令
      battler.check_event_trigger ### 检查装备事件
      for key in $行动后执行公共事件列表.keys
        each = $行动后执行公共事件列表[key]
        next if each.nil?
        next if each["是否为玩家角色"] == true and battler.is_a?(Game_Enemy)
        next if each["角色ID"] != battler.id and each["角色ID"] != 0
        
        if each["行动ID"] >= 0
          next if battler.current_action.kind != each["行动ID"]
        end
        
        if each["开关ID"] <= 0
          common_event_flag = true
        else
          common_event_flag = $game_switches[each["开关ID"]]
        end
        
        if common_event_flag == true 
          battler.trigger_common_event(each["事件ID"]) #触发事件
          #     if battler.is_a?(Game_Enemy) #### 敌人的id做成负数
          #       battler_id = -battler.id 
          #       battler_ord = -$game_troop.ordinal(battler)
          #     else
          #       battler_id = battler.id
          #       battler_ord = $game_party.ordinal(battler)
          #     end
          #     $触发公共事件的角色行动 = battler.current_action.clone #记录角色行动
          #     $触发公共事件的角色行动属性 = []
          #     case battler.current_action.kind
          #       when 0 #普攻
          #        if battler.current_action.basic == 0
          #           $触发公共事件的角色行动属性 = battler.element_set
          #         end
          #       when 1 #技能
          #         $触发公共事件的角色行动属性 = $data_skills[battler.current_action.skill_id].element_set
          #       when 2 #物品
          #         $触发公共事件的角色行动属性 = $data_items[battler.current_action.item_id].element_set
          #     end
          #     $common_event_queue.push([each["事件ID"],battler_id,battler_ord])   
        end
      end
    end
    ############################################################
  end
  #--------------------------------------------------------------------------
  # ● フレーム更新 (メインフェーズ)
  #--------------------------------------------------------------------------
  alias event_update_phase4_zunk20100613 update_phase4
  def update_phase4
    ### 作弊效果
    if $CHEAT and @cheated == nil and $game_temp.battle_can_escape
      actor = $game_party.actors[0]
      enemy = $game_troop.enemies[0]
      @ori_name = [actor.battler_name,actor.character_name,actor.name]
      actor.name = "??????????"
      actor.battler_name = "???"
      actor.character_name = "S娘"
      actor.make_attack_against_enemy(enemy,298)
      @cheated = true
    end
    #凤舞炎杀爆终极武器效果
    if @battle_init != true
      for actor in $game_party.actors
        if actor.weapon_id == 24000 #妹红终极武器
          for enemy in $game_troop.enemies
            if enemy.exist?
              enemy.animation.push([759,true]) # 纵火动画
              enemy.add_curse_state(46,nil,$game_party.actors[0])
            end
          end
        end
      end
      @battle_init = true
    end
    event_update_phase4_zunk20100613
    #if judge
    #  $common_event_queue.clear
    #end
=begin
    unless $game_system.battle_interpreter.running? or $common_event_queue.empty?
      #if judge
        #$common_event_queue.clear
      #else
       event_set = $common_event_queue.shift
        $触发公共事件的角色ID = event_set[1] # 触发者id
        $触发公共事件的角色站位排序 = event_set[2] # 角色站位
        $触发公共事件的角色 = event_set[3] # 角色对象
        ####允许在运行事件或者运行外部脚本间选择
        if event_set[0].is_a?(Numeric)
          common_event = $data_common_events[event_set[0]] # 事件id
          $game_system.battle_interpreter.setup(common_event.list,0) #开始事件
        else
          flag = load_script(event_set[0],event_set)
          eval(event_set[0]) unless flag
        end 
      #end
    end
=end
    #unless $game_system.battle_interpreter.running?
    #   $触发公共事件的角色ID = 0
    #   $触发公共事件的角色站位排序 = 0
    #end
  end
end

class Game_Actor # 作弊效果
  attr_accessor :name
  attr_accessor :battler_name
  attr_accessor :character_name
end

#==============================================================================
# ■ Game_Battler (分割定义 2)
#------------------------------------------------------------------------------
# 　处理战斗者的类。这个类作为 Game_Actor 类与 Game_Enemy 类的
# 超级类来使用。
#==============================================================================

class Game_Battler
  attr_accessor :state_makers
  attr_reader :equipment_events_counter
  #--------------------------------------------------------------------------
  # ● オブジェクト初期化
  #--------------------------------------------------------------------------
  alias :state_initialize_zunk_20101124 :initialize
  def initialize
    state_initialize_zunk_20101124
    @state_makers = {}
    @equipment_events_counter = {}
  end  

 #--------------------------------------------------------------------------
  # ● 每回合事件触发
  # 相关脚本：角色固有状态
  #--------------------------------------------------------------------------
  def check_event_trigger(game_start=false)
    return unless self.exist?
    for equipment in $装备触发公共事件.keys
      trigger_flag = false
      if equipment[0] == false #装备是防具
        armor_ids = [@armor1_id,@armor2_id,@armor3_id,@armor4_id] 
        for id in armor_ids
          trigger_flag = true if equipment[1] == id #有装备防具
        end
      elsif equipment[0] == true #装备武器
        trigger_flag = true if equipment[1] == self.weapon_id
      else #装备状态
        trigger_flag = true if self.state?(equipment[1])
      end
      if trigger_flag
        effect = $装备触发公共事件[equipment]
        
        if game_start
          if !effect[0].is_a?(Array)
            event_id = effect[0]
            trigger_common_event(event_id) if effect[2]==0
          else
            for e in effect
              event_id = e[0]
              trigger_common_event(event_id) if e[2]==0
            end
          end
        else
          if !effect[0].is_a?(Array)
          
            @equipment_events_counter = {} if @equipment_events_counter.nil?
            @equipment_events_counter[equipment] = 0 if @equipment_events_counter[equipment].nil?
            if $game_temp.battle_turn >= effect[2] ##第一次触发前
              trigger_count = 0
              for turn in effect[2]..$game_temp.battle_turn
                if (turn-effect[2]) % effect[1] == 0
                  trigger_count+=1
                end
              end
              #到达触发回合
              if @equipment_events_counter[equipment] < trigger_count
                @equipment_events_counter[equipment] = trigger_count
                event_id = effect[0]
                trigger_common_event(event_id)
              end
            end
            
            else
              for e in effect
                  @equipment_events_counter[e] = {} if @equipment_events_counter[e].nil?
                  @equipment_events_counter[e][equipment] = 0 if @equipment_events_counter[e][equipment].nil?
                  if $game_temp.battle_turn >= e[2] ##第一次触发前
                    trigger_count = 0
                    for turn in e[2]..$game_temp.battle_turn
                      if (turn-e[2]) % e[1] == 0
                        trigger_count+=1
                      end
                    end
                    #到达触发回合
                    if @equipment_events_counter[e][equipment] < trigger_count
                      @equipment_events_counter[e][equipment] = trigger_count
                      event_id = e[0]
                      trigger_common_event(event_id)
                    end
                  end
              end
            end
          end   
        end
    end
  end  
  
  #--------------------------------------------------------------------------
  # ● 触发并记录指定公共事件
  # excute: 为false时只记录不触发
  #--------------------------------------------------------------------------
  def trigger_common_event(event_id,excute = true,immediate = false,record=true)
      if self.is_a?(Game_Enemy) #### 敌人的id做成负数
        self_id = -self.id 
        self_ord = -$game_troop.ordinal(self)
      else
        self_id = self.id
        self_ord = $game_party.ordinal(self)
      end
      self_battler = self
      if $game_temp.in_battle and record
        $触发公共事件的角色行动 = self.current_action.clone #记录角色行动
        $触发公共事件的角色行动属性 = []
        case self.current_action.kind
        when 0 #普攻
          if self.current_action.basic == 0
            $触发公共事件的角色行动属性 = self.element_set 
          end
        when 1 #技能
          $触发公共事件的角色行动属性 = $data_skills[self.current_action.skill_id].element_set
        when 2 #物品
          $触发公共事件的角色行动属性 = $data_items[self.current_action.item_id].element_set
        end
      end
      if excute and $game_temp.in_battle
        if immediate
          if event_id.is_a?(Numeric)
            common_event = $data_common_events[event_id] # 事件id
            $game_system.battle_interpreter.setup(common_event.list,0) #开始事件
          else
            flag = load_script(event_id,[event_id,self_id,self_ord,self_battler])
            eval(event_id) unless flag
          end
        else
          $common_event_queue.push([event_id,self_id,self_ord,self_battler]) 
        end
      else
        if record
          $触发公共事件的角色ID = self_id # 触发者id
          $触发公共事件的角色站位排序 = self_ord # 角色站位
          $触发公共事件的角色 = self_battler
        end
      end
    end
    
  #--------------------------------------------------------------------------
  # ● 状态解除触发事件
  #--------------------------------------------------------------------------  
  def remove_state_event(i,auto = false,battle_end = false)
        #################################################
        for key in $状态结束时执行公共事件列表.keys
          each = $状态结束时执行公共事件列表[key]
          next if each.nil?
          next if each["是否为玩家角色"] == true and self.is_a?(Game_Enemy)
          next if each["角色ID"] != self.id and each["角色ID"] != 0
          
          if each["状态ID"].is_a?(Numeric)
            if each["状态ID"] >= 0
              next if $data_states[i].id != each["状态ID"]
            end
          else
            next if $data_states[i].name != each["状态ID"]
          end

          if each["开关ID"] <= 0
            common_event_flag = true
          else
            common_event_flag = $game_switches[each["开关ID"]]
          end
          
          if each["只能在自然消除时触发"] == true and auto == false
            common_event_flag = false
          end
          
          if common_event_flag == true 
               if self.is_a?(Game_Enemy) #### 敌人的id做成负数
                 battler_id = -self.id 
                 battler_ord = -$game_troop.ordinal(self)
               else
                 battler_id = self.id
                 battler_ord = $game_party.ordinal(self)
               end
               if each["即时执行"] == true
                  event_set = [each["事件ID"],battler_id,battler_ord,self]
                  $触发公共事件的角色ID = event_set[1] # 触发者id
                  $触发公共事件的角色站位排序 = event_set[2] # 角色站位
                  $触发公共事件的角色 = event_set[3] # 角色对象
                  ####允许在运行事件或者运行外部脚本间选择
                  if event_set[0].is_a?(Numeric)
                    common_event = $data_common_events[event_set[0]] # 事件id
                    $game_system.battle_interpreter.setup(common_event.list,0) #开始事件
                  else
                    flag = load_script(event_set[0],event_set)
                    eval(event_set[0]) unless flag
                  end 
               else
                 unless battle_end ##不在战斗结束时开始
                   $common_event_queue.push([each["事件ID"],battler_id,battler_ord,self])   
                 end
               end
          end
        end
        #################################################
  end
    
  #--------------------------------------------------------------------------
  # ● ステートの解除
  #     state_id : ステート ID
  #     force    : 強制解除フラグ (オートステートの処理で使用)
  #--------------------------------------------------------------------------
  def remove_state(state_id, force = false, battle_end = false)
    ##################################
    auto = false
    if force == "auto"
      auto = true
      force = false
    end
    @state_makers = {} if @state_makers.nil?
    old_maxhp = self.maxhp
    old_maxsp = self.maxsp
    ##################################
    # このステートが付加されている場合
    if state?(state_id)
      # 強制付加されたステートで、かつ解除が強制ではない場合
      unless @states_turn[state_id].nil?
        if @states_turn[state_id] < 0 and not force
          # メソッド終了
          return
        end
      end
      # 現在の HP が 0 かつ オプション [HP 0 の状態とみなす] が有効の場合
      if @hp == 0 and $data_states[state_id].zero_hp
        # ほかに [HP 0 の状態とみなす] ステートがあるかどうか判定
        zero_hp = false
        for i in @states
          if i != state_id and $data_states[i].zero_hp
            zero_hp = true
          end
        end
        # 戦闘不能を解除してよければ、HP を 1 に変更
        if zero_hp == false
          @hp = 1
        end
      end
      unless self.movable?
        # ステート ID を @states 配列および @states_turn ハッシュから削除
        remove_state_event(state_id,auto,battle_end)# unless battle_end
        @states.delete(state_id)
        @states_turn.delete(state_id)
        @state_makers.delete(state_id) ####
        #######################################
        #时停判断
        if $scene.is_a?(Scene_Battle)
          time_stop_flag = false
          if TIME_STOP_STATES.include?(state_id)
            time_stop_flag = true
          end
          if $scene.time_stop_battler == self
            if time_stop_flag
              $scene.time_stop_battler = nil
              $game_temp.freeze_flag = false
            end
          end
        end
        #######################################

        if self.movable?
          self.at = 0
        end
        ###
        if CONVERT_STATES.include?(state_id)
          add_state(CONVERT_STATES[state_id]) unless battle_end
        end
        ###
      else
        # ステート ID を @states 配列および @states_turn ハッシュから削除
        remove_state_event(state_id,auto,battle_end)# unless battle_end
        @states.delete(state_id)
        @states_turn.delete(state_id)
        @state_makers.delete(state_id) ####
        #######################################
        #时停判断
        if $scene.is_a?(Scene_Battle)
          time_stop_flag = false
          if TIME_STOP_STATES.include?(state_id)
            time_stop_flag = true
          end
          if $scene.time_stop_battler == self
            if time_stop_flag
              $scene.time_stop_battler = nil
              $game_temp.freeze_flag = false
            end
          end
        end
        #######################################
        ###
        if CONVERT_STATES.include?(state_id)
          add_state(CONVERT_STATES[state_id]) unless battle_end
        end
        ###
      end
    end
    # HP および SP の最大値チェック
    if old_maxhp != self.maxhp and self.hp != 0
      new_hp = self.hp * self.maxhp / old_maxhp
      @hp = [1, new_hp.round].max
    end
    if old_maxsp != self.maxsp
      new_sp = self.sp * self.maxsp / old_maxsp
      @sp = new_sp.round
    end
    @hp = [@hp, self.maxhp].min
    @sp = [@sp, self.maxsp].min
  end
  
  #--------------------------------------------------------------------------
  # ● 状态自然解除 (回合改变时调用)
  #--------------------------------------------------------------------------
  #def remove_states_auto
  #  return if @action_recorded ###记录中的回合不算在内
  #  for i in @states_turn.keys.clone
  #    if @states_turn[i] > 0
  #      @states_turn[i] -= 1
  #    elsif rand(100) < $data_states[i].auto_release_prob and @states_turn[i] == 0
  #      remove_state(i,"auto")
  #    end
  #  end
  #end
  
end

#==============================================================================
# ■ Game_Party
#------------------------------------------------------------------------------
# 　处理同伴的类。包含金钱以及物品的信息。本类的实例
# 请参考 $game_party。
#==============================================================================

class Game_Party
  # 返回角色在队伍中的序数，第一个角色序数为1，没有找到角色返回nil
  def ordinal(battler)
    if battler.is_a?(Game_Actor)      
      ord = self.actors.index(battler)
      return (ord+1) unless ord == nil
    else
      for key in 0 ... self.actors.size
        if self.actors[key].id == battler
          return key+1
        end
      end  
    end
    return nil
  end  
end


#==============================================================================
# ■ Game_Troop
#------------------------------------------------------------------------------
# 　处理队伍的类。本类的实例请参考 $game_troop で参照さ
# $game_troop。
#==============================================================================

class Game_Troop
  # 返回角色在队伍中的序数，第一个角色序数为1，没有找到角色返回nil
  def ordinal(battler)
    if battler.is_a?(Game_Enemy)     
      ord = @enemies.index(battler)
      return (ord+1) unless ord == nil
    else 
      for key in 0 ... @enemies.size
        if @enemies[key].id == battler
          return key+1
        end
      end  
    end
    return nil
  end  
end