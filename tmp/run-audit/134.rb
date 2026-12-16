# 相关脚本: RATB
# 2010 03 16 Zunk

$持有状态不消耗道具 = 500

$防御效果状态={}
#持有100号状态时防御值随血量下降上升，20%血量时上升为2倍，完全空血时上升为3倍……
$防御效果状态[90] = [2,3.5]
$防御效果状态[163] = [1.5,2]
$防御效果状态[178] = [1.5,2]

STATEPLUS_MODIFICATION = {}
#改变状态增加参数
#满足条件时增加某状态时增加特定状态
# 2012 02 02
# 格式：STATEPLUS_MODIFICATION[[改变的状态编号,附带的状态编号]]=条件
# 条件为字符串代码，嵌入在add_state方法中运行，返回true时增加状态

#大地之墙
#STATEPLUS_MODIFICATION[[53,223]]="self.weapon_id==108" #椛EX武器


STATEMINUS_MODIFICATION = {}
#改变状态消除参数
#满足条件时增加某状态时不消除特定状态
# 2012 02 02
# 格式：STATEMINUS_MODIFICATION[[增加的状态编号,不消除的状态编号]]=条件
# 条件为字符串代码，嵌入在add_state方法中运行，返回true时不消除状态
#帕秋莉EX武器判据
#STATEMINUS_MODIFICATION[[1,136]]="self.weapon_id==144"#帕秋莉EX不消除贤者

#爱丽丝EX武器判据
alice_ex_criterion="self.weapon_id==163"

#昏迷
#STATEMINUS_MODIFICATION[[1,179]]=alice_ex_criterion#爱丽丝EX不消除人偶


#天赋：火蜥蜴防驱散
#STATEMINUS_MODIFICATION[[27,20]]="self.talent_lv(\"火鼠皮裘\")>1 if self.can_use_talent?"

SCALES_OF_LIFE_STATES={}
# 生命天平效果
# 受伤害时同步回血
# 格式：SCALES_OF_LIFE_STATES[状态ID]=[每层状态对应回血量,每等级加成状态层数,开始加成等级,有效技能ID]
# 后两项不设定默认为无

SCALES_OF_LIFE_STATES[111]=[100,3,60]

$黑化效果状态={}
# 黑化效果 
# 其实也可以变成其它颜色
# $黑化效果状态[146]=[R,G,B] 
# 例：$黑化效果状态[146]=[-255,-255,-136] #获得146状态时色调变为(-255,-255,-136)
# 灰色色调不可指定，系统内部处理
$黑化效果状态[111111]=[255,255,255]

DEFLECTION_STATES ={}
# 攻击偏移状态
# 相关脚本：|-RTAB连击+连击数-计算部分
# 持有此状态的角色受到攻击时有几率将伤害偏移给别人（也有几率重新偏移给自己）
# 如果场上只有自己一个时则无效
# 例:DEFLECTION_STATES[193]=[5,852] #角色持有193状态时，遭受的每hit有5%几率偏移给队友，同时播放852动画
# 2011 09 14#配合跳转使用
DEFLECTION_STATES[87]=[5,830] #攻击偏移#永久
DEFLECTION_STATES[20]=[5,830]
DEFLECTION_STATES[191]=[100,1321]#爱丽丝攻击偏移#永久
# 探测者
# 持有此状态的角色就算是第一次碰到的敌人都可以探测到其弱点雷达图
# 2011 09 14
DETECTOR_STATES = [967]

CONVERT_STATES = {}
# 状态转换对
# 状态消失后会立刻加上下一个状态
# 格式：$CONVERT_STATES[消失的状态ID] = 要加上的状态ID
# 2011 06 14
CONVERT_STATES[115000000] = 1160000000000

#除了生命链接以外其他可以1血复活的状态
# 2011 06 14
SOUL_LINK_RERAISE_STATES = [993]      

#石化效果 2011 05 06
# 相关脚本：★RTAB 角色死亡后更换战斗图
#持有以下状态的角色会石化
$石化效果状态ID = [111]

#只要队伍中有一个人持有状态就会对全队生效
#如果持有多个状态，则取效果绝对值最大的状态

$状态改变战斗后获得经验={}
$状态改变战斗后获得金钱={}
$状态改变战斗后获得道具落率={}

# 前两个用法： $状态改变战斗后获得经验[状态ID] = 改变率（1表示100%）
# 例如 $状态改变战斗后获得经验[13] = 0.05 #持有13号状态时经验获得增加5%
# 现在变得只对装备者有效

# 最后一个用法： $状态改变战斗后获得道具落率[状态ID] = 改变率(100表示100%)
# 例如 $状态改变战斗后获得经验[13] = 0.5 #持有13号状态时道具落率增加5%


$状态改变战斗后获得经验[108] = 0.1
$状态改变战斗后获得金钱[701] = 0.2
$状态改变战斗后获得道具落率[702] = 10
$状态改变战斗后获得金钱[703] = 0.1

$状态HP效果={}
# 状态HP效果
# 例 $状态HP效果[100] = [1.5,3] #持有100号状态时伤害值随血量下降上升，20%血量时上升为1.5倍，完全空血时上升为3倍
# 会覆盖战斗特效中的「使用者HP差值比例」

$状态HP效果[98] = [2,3]
$状态HP效果[163] = [2,5]
$状态HP效果[168] = [2,2.5]
$状态HP效果[202] = [3,5]

$暴击加效果={}
# $暴击加效果 相关脚本：RTAB连击+连击数-计算部分
# 例 $暴击加效果[51] = [["hp",0.02]] #持有51号状态时每下暴击增加2%的hp
# 例 $暴击加效果[51] = [["sp",0.02]] #持有51号状态时每下暴击增加2%的sp
# 例 $暴击加效果[51] = [["state",2],["state",4],["sp",0.02]] 
      #持有51号状态时每下暴击增加2号状态、4号状态，并增加2%的sp

$暴击加效果[98] = [["hp",0.5]]     

$暴击加效果[133] = [["hp",0.01],["sp",0.05]]

$暴击加效果[133] = [["hp",0.01],["sp",0.05]]
$暴击加效果[161] = [["state",162],["hp",0.02],["sp",0.05]] 
$暴击加效果[165] = [["state",166],["hp",0.01],["sp",0.01]] 
$暴击加效果[190] = [["hp",0.001],["sp",0.01]] 
$暴击加效果[222] = [["state",93]] 
$暴击加效果[220] = [
  ["hp",0.005],
  ["maxhp",0.01], # 按当前最大HP增加1%，只增加上限。
  ["agi",0.004],
  ["dex",0.004],
  ["str",0.005]
]
$暴击加效果[668] = [["hp",0.05]]
$暴击加效果[669] = [["sp",0.05]]     
#$暴击加效果[357] = [["hp",0.001],["state",10],["state",47]]
#==============================================================================
# ■ Scene_Battle (分割定義 2)
#------------------------------------------------------------------------------
# 　バトル画面の処理を行うクラスです。
#==============================================================================

class Scene_Battle
  #--------------------------------------------------------------------------
  # ● アフターバトルフェーズ開始
  #--------------------------------------------------------------------------
=begin
  def exp_deteriorated(actor,enemy_level,exp)
  #EXP递减
    if actor.level>=enemy_level +30
      exp=exp*(1-0.01*(actor.level-enemy_level-20))
    elsif actor.level>enemy_level
      exp=exp*(1-0.0033*(actor.level-enemy_level))
    end
    return exp
  end
=end
  def exp_deteriorated(actor,enemy_level,exp)
    # [2026-09-22 经验惩罚调整]
    # 角色每高于敌方平均等级 1 级，经验减半；最低保留 5%。
    # 惩罚前经验为正数时，最终至少获得 1 点经验。
    return exp if exp <= 0
    level_difference = actor.level - enemy_level
    if level_difference > 0
      penalty_rate = [0.5 ** level_difference, 0.05].max
      exp *= penalty_rate
    end
    exp = exp.round
    exp = 1 if exp < 1
    return exp
  end
  
  #--------------------------------------------------------------------------
  # ● アフターバトルフェーズ開始
  #--------------------------------------------------------------------------
  def start_phase5
    # フェーズ 5 に移行
    @phase = 5
    # バトル終了 ME を演奏
    $game_system.me_play($game_system.battle_end_me)
    # バトル開始前の BGM に戻す
    $game_system.bgm_play($game_temp.map_bgm)
    # EXP、ゴールド、トレジャーを初期化
    exp = 0
    gold = 0
    treasures = []
    if @active_actor != nil
      @active_actor.blink = false
    end
    # メインフェーズフラグをセット
    $game_temp.battle_main_phase = true
    # パーティコマンドウィンドウを無効化
#    @party_command_window.active = false
 #   @party_command_window.visible = false
    # アクターコマンドウィンドウを無効化
    @actor_command_window.active = false
    @actor_command_window.visible = false
    if @skill_window != nil
      # スキルウィンドウを解放
      @skill_window.dispose
      @skill_window = nil
    end
    if @item_window != nil
      # アイテムウィンドウを解放
      @item_window.dispose
      @item_window = nil
    end
    # ヘルプウィンドウを隠す
    @help_window.visible = false
    # ループ
    exp_plus = []
    gold_plus = 0
    item_plus = 0
    for actor in $game_party.actors
     if actor.hp<= 0
       actor.hp = (0.01*actor.maxhp)
     end
    end
    
    for i in 0...$game_party.actors.size
        actor = $game_party.actors[i]
        exp_plus[i] = 0
        for state_id in $状态改变战斗后获得经验.keys
          if actor.state?(state_id)
            exp_plus[i]+=$状态改变战斗后获得经验[state_id]
            #exp_plus[i]  = [$状态改变战斗后获得经验[state_id].abs,exp_plus[i]].max
            #exp_plus[i] *= -1 if $状态改变战斗后获得经验[state_id] < 0
          end
        end
        for state_id in $状态改变战斗后获得金钱.keys
          if actor.state?(state_id)
            gold_plus+=$状态改变战斗后获得金钱[state_id]
            #gold_plus = [$状态改变战斗后获得金钱[state_id].abs,gold_plus].max
            #gold_plus *= -1 if $状态改变战斗后获得金钱[state_id] < 0
          end
        end
        for state_id in $状态改变战斗后获得道具落率.keys
          if actor.state?(state_id)
            item_plus+=$状态改变战斗后获得道具落率[state_id]
            #item_plus = [$状态改变战斗后获得道具落率[state_id].abs,item_plus].max
            #item_plus *= -1 if $状态改变战斗后获得道具落率[state_id] < 0
          end
        end
    end
   
      
    for enemy in $game_troop.enemies
      # エネミーが隠れ状態でない場合
      unless enemy.hidden
        # 獲得 EXP、ゴールドを追加
        exp += enemy.exp# * (1+exp_plus)
        gold += enemy.gold * (1+gold_plus) * ((100+10*$game_variables[959]**0.5)/100)
        $game_variables[958] += (enemy.gold * (1+gold_plus) * ((100+10*$game_variables[959]**0.5)/100)).round
        #p $game_variables[959].to_s
        $game_variables[959] = 0 #额外金钱倍率归零
        #p gold.to_s
        # トレジャー出現判定
        if rand(100) < enemy.treasure_prob + item_plus
          if enemy.item_id > 0
            treasures.push($data_items[enemy.item_id])
          end
          if enemy.weapon_id > 0
            treasures.push($data_weapons[enemy.weapon_id])
          end
          if enemy.armor_id > 0
            treasures.push($data_armors[enemy.armor_id])
          end
        end
      end
    end
    exp = exp.round
    gold = gold.round
    # トレジャーの数を 6 個までに限定
    treasures = treasures[0..5]
    enemy_level = $game_troop.average_level#20级后经验递减 #$game_troop.average_level
    # EXP 獲得
    exp_got = []
    lvl_up = []
    for i in 0...$game_party.actors.size
      actor = $game_party.actors[i]
      exp_got[i] = 0
      lvl_up[i] = false
      if actor.cant_get_exp? == false
        last_level = actor.level
    #   actor.exp += exp
        #actor.exp += actor.armor4_id == (4) ? exp * 2 : exp #4号装备   
        exp_got[i] = (exp * (1+exp_plus[i]))
        exp_got[i]=exp_deteriorated(actor,enemy_level,exp_got[i])
        exp_got[i]=exp_got[i].round
        actor.exp += exp_got[i]
        if actor.level > last_level
          actor.hp=actor.maxhp
          actor.sp=actor.maxsp
          @status_window.level_up(i)
          actor.damage[[actor, -1]] = "LEVEL UP!"
          actor.up_level = actor.level - last_level
          lvl_up[i] = true
        end
      end
    end
    
    # ゴールド獲得
    $game_party.gain_gold(gold)
    # トレジャー獲得
    for item in treasures
      case item
      when RPG::Item
        $game_party.gain_item(item.id, 1)
      when RPG::Weapon
        $game_party.gain_weapon(item.id, 1)
      when RPG::Armor
        $game_party.gain_armor(item.id, 1)
      end
    end
    # バトルリザルトウィンドウを作成
    #@result_window = Window_BattleResult.new(exp, gold, treasures)
    @result_window = Window_BattleResult.new(exp, gold, treasures, exp_got, lvl_up)
    @result_window.visible = false
    # 战斗后例行回复
    for battler in $game_party.actors#+$game_party.followers
      next if battler.nil?
      if battler.exist?
        percentage=0.5+0.5*battler.level
        recoverhp=battler.maxhp*percentage/100
        recoversp=battler.maxsp*percentage/100
        battler.hp += recoverhp
        battler.sp += recoversp
        #battler_sprite = $scene.get_battler_sprite(battler)
        #battler_sprite.damage(-recoverhp,false,0)
        #battler_sprite.damage(-recoversp,false,1)
      end
    end
    # ウェイトカウントを設定
    @phase5_wait_count = 20
  end
end
