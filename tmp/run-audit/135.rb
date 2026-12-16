# 请放在技能持续伤害脚本之后

# 增加了永久、固有、天赋状态的区别 Zunk 2010 09 03

# 修改了Game_Party和选人界面脚本来适应本脚本 2010 09 10

# 增加了状态附加选项定义 2010 09 18

## 状态附加选项定义说明
## 数据库中状态名后加 "-" 即可以打开特殊选项 
## 第一个"-"后接选项代码，第二个"-"后接回合计数单位（默认为“回合”） 
##  如： 混乱 -ha -层
## 注意：如果不使用选项代码直接使用计数单位，第一个"-"也不可省略
##  如： 混乱 - -层

# 如下所示，选项的优先度从上到下递减

##  -h : (h)idden, 在战斗画面隐藏本状态，但依然可以在状态画面看到★
##  -v : obli(v)ious, 无法在任何界面看到★
##  -s : (s)tatic, 这个状态的持续回合数不会随时间减少，对于固有和天赋状态意味着不会随着战斗回合刷新
##  -z : non(z)ero, 配合-s选项，带有这个选项的状态在持续回合数达到0时自动消失
##  -a : (a)ccumulative, 这个状态是累积状态，持续回合数会随时间增加，到达最大回合数时按设定机率消除
##  -d : (d)estructible, 受到攻击时状态持续数会减少
##  -o : (o)verflow, 允许超过持续回合数上限
##  -p ; (p)ile, 状态添加时会叠加持续回合数而不是覆盖
##  -b ; (b)umpkin, 状态效果随回合数累加
##  -n ; (n)onbattle, 战斗中不显示★
##  -e ; (e)ternal, 不会被全回复事件消除★
##  -t ; (t)opmost, 状态动画始终显示在最前★

class Game_Battler  
  attr_accessor :preserve_states
  attr_accessor :events_to_be_trigger
  attr_accessor :scalesoflife #同步回血

     #############################################################################  
     ############################角色固有状态###################################
     C_角色固有状态 = {}

     #格式：C_角色固有状态[角色id] = [状态id1,状态id2...]
     # 负数id表示敌人，正数id表示自机

  C_角色固有状态[13] =[20] # 梅莉的固有梦违
  C_角色固有状态[5] =[10]
  C_角色固有状态[20] =[163]#龙魂
  C_角色固有状态[21] =[168]#西瓜
  #C_角色固有状态[18] =[211]#佛法
  C_角色固有状态[11] =[90]
  C_角色固有状态[9] =[95]
  C_角色固有状态[15] =[501,130]
  C_角色固有状态[25] =[198]
  C_角色固有状态[27] =[238]
  C_角色固有状态[-123] =[158]
  C_角色固有状态[-238] =[220]
  C_角色固有状态[-239] =[221]
  C_角色固有状态[-215] =[222]
  C_角色固有状态[-241] =[224]
  C_角色固有状态[-204] =[250]#绵月丰姬
  #--------------------------------------------------------------------------
  # ● オブジェクト初期化
  #--------------------------------------------------------------------------
  #alias :birth_initialize_zunk_20100702 :initialize
  #def initialize
  #  birth_initialize_zunk_20100702
    #@state_init = false
  #  @state_makers = {}
# end
  
  #--------------------------------------------------------------------------
  # ● 获取 HP
  #--------------------------------------------------------------------------
  #def hp
  #  #unless @state_init == true
  #    @state_init = initial_states
  #  #end
  #  return @hp
  #end
  
  #--------------------------------------------------------------------------
  # ● 解除状态
  #     state_id : 状态 ID
  #     force    : 强制解除标志 (处理自动状态时使用)
  #--------------------------------------------------------------------------
  #alias :birth_remove_state_20100702 :remove_state
  #def remove_state(state_id, force = false)
  #  birth_remove_state_20100702(state_id, force)
  #  #initial_states
  #end
  
  #--------------------------------------------------------------------------
  # ● 检查状态
  #     state_id : 状态 ID
  #--------------------------------------------------------------------------
  #def state?(state_id)
  #  initial_states
  #  # 如果符合被附加的状态的条件就返回 ture
  #  return @states.include?(state_id)
  #end
  #--------------------------------------------------------------------------
  # ● 检查状态保存
  #--------------------------------------------------------------------------
  def preserve_states=(value)
    if $scene.is_a?(Scene_Battle)
      if value
        $scene.preserve_state_battlers.push(self) unless $scene.preserve_state_battlers.include?(self)
      else
        $scene.preserve_state_battlers.delete(self)
      end 
    end
    @preserve_states=value
  end
  #--------------------------------------------------------------------------
  # ● 检查状态自然解除 (回合改变时调用)
  #--------------------------------------------------------------------------
  def is_sub_turn?
    return true if @counter_flag ###反击不算
    return true if @action_recorded ###记录中的回合不算在内
    return true if @preserve_states == true ###特殊情况保留状态回合数
    return false
  end
  #--------------------------------------------------------------------------
  # ● 状态自然解除 (回合改变时调用)
  #--------------------------------------------------------------------------
  def remove_states_auto
    @self_add_states = [] if @self_add_states.nil?
    return if is_sub_turn? ###特殊情况保留状态回合数
    for i in @states_turn.keys.clone #克隆有什么用处……似乎是这里导致之后的BUG
      next if @states_turn[i].nil? #针对131行出现的BUG进行特殊处理（BUG疑似复数状态同时消除后引起）
      remove_state(i,true) if $data_states[i].options.include?("z") and @states_turn[i] == 0
      next if $data_states[i].options.include?("s")
      next if @states_turn[i] < 0
      
      if @self_add_states.include?(i)
        @self_add_states.delete(i) # 对自己添加给自己的状态
        next
      end
      
      unless $data_states[i].options.include?("a")
        
        if @states_turn[i] > 0
          @states_turn[i] -= 1
          @states_turn[i] = 0 if @states_turn[i] < 0
        elsif rand(100) < $data_states[i].auto_release_prob
          remove_state(i,"auto")
        end
      else
      # p $data_states[i].hold_turn
     #   p $data_states[i].auto_release_prob
        if @states_turn[i] < $data_states[i].hold_turn
          @states_turn[i] += 1
        elsif rand(100) < $data_states[i].auto_release_prob
          remove_state(i,"auto") unless $data_states[i].options.include?("o ")
        end
      end
    end
    @self_add_states.clear
  end 
  
  #--------------------------------------------------------------------------
  # ● 解除战斗用状态 (战斗结束时调用)
  #--------------------------------------------------------------------------
  def remove_states_battle
    @equipment_events_counter = {} ###配合装备事件触发
    for i in @states.clone
      if $data_states[i].battle_only
        if @states_turn[i] == -3 or @states_turn[i] == -4 #### 如果是战斗后取消的天赋状态
          remove_state(i,true,true)
        else
          remove_state(i,false,true)
        end
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● 重设固有状态
  #-------------------------------------------------------------------------- 
  def reset_initial_states
    for i in @states.clone
      if @states_turn[i] < -1 # 刷新固有状态
        remove_state(i,true) unless $data_states[i].options.include?("s")
      end
    end
    initial_states
  end
  #--------------------------------------------------------------------------
  # ● 固有状态初期化
  #-------------------------------------------------------------------------- 
  def initial_states
    return false if self.nil?
    #return false unless self.exist?
    return false if self.id.nil?
    return false if @states.nil?
    if self.is_a?(Game_Enemy)
      self_id = -self.id
    else
      self_id = self.id
    end
    #角色附加状态追加
    add_states_list
    if C_角色固有状态.include?(self_id)
      for i in C_角色固有状态[self_id]
        add_state(i,true,-2) #unless @states.include?(i)
      end
    end
    ############################################################
#    Talent.天赋状态附加(self)
    ############################################################
    ##简单模式状态buff
#    if $game_party.easy_mode 
     # if self.is_a?(Game_Actor)
    #    add_state(346,true,-2) ###简单难度buff
    #  end
   # end
    ##商人状态
   # if $game_switches[620]
    #  if self.is_a?(Game_Actor)
    #    add_state(347,true,-2) ###商人洞察
   #   end
   # end
    return true
  end
  
  #角色附加状态追加
  def add_states_list
    #莲子
    if $game_switches[58000] && !C_角色固有状态[8].include?(197)
      C_角色固有状态[8] << 197
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 附加状态
  #     state_id : 状态 ID
  #     force    : 强制附加标志 (处理自动状态时使用)
  #     force_turn : 强制持续回合，若为负数，-1为永久状态，-2为固有状态,-3为天赋状态
  #--------------------------------------------------------------------------
def add_state(state_id, force = false, force_turn = -1, maker = self)
    # 无效状态的情况下
    if $data_states[state_id] == nil
      # 过程结束
      return
    end
    old_maxhp = self.maxhp
    old_maxsp = self.maxsp
         
    # 无法强制附加的情况下
    unless force
      # 已存在的状态循环
      for i in @states
        # 新的状态和已经存在的状态 (-) 同时包含的情况下、
        # 本状态不包含变化为新状态的状态变化 (-) 
        # (ex : 战斗不能与附加中毒同时存在的场合)
        if $data_states[i].minus_state_set.include?(state_id) and
           not $data_states[state_id].minus_state_set.include?(i)
          # 过程结束
          return
        end
      end
    end
    # 无法附加本状态的情况下
    unless state?(state_id)
      # 状态 ID 追加到 @states 序列中
      @states.push(state_id)
      @state_makers = {} if @state_makers.nil?
      @state_makers[state_id] = maker ####
      ###################################################
      # 状态添加触发公共事件
      state_name = $data_states[state_id].name
      event_id = nil
      if $状态触发公共事件.include?(state_id)
        event_id = $状态触发公共事件[state_id]
      elsif $状态触发公共事件.include?(state_name)
        event_id = $状态触发公共事件[state_name]
      end
      unless event_id.nil?
        if event_id[1] == true #即时执行
          self.trigger_common_event(event_id[0],true,true,false)
        else
          maker.events_to_be_trigger = [] if maker.events_to_be_trigger.nil?
          maker.events_to_be_trigger.push([event_id[0],self])
        end
      end
      ###################################################
      # 选项 [当作 HP 0 的状态] 有效的情况下
      if $data_states[state_id].zero_hp
        # HP 更改为 0
        self.hp = 0
      end
      # 所有状态的循环
      for i in 1...$data_states.size
        # 状态变化 (+) 处理
        if $data_states[state_id].plus_state_set.include?(i)
          add_state(i)
        elsif !STATEPLUS_MODIFICATION[[state_id,i]].nil?
          add_flag = eval(STATEPLUS_MODIFICATION[[state_id,i]])
          add_state(i) if add_flag
        end
        # 状态变化 (-) 处理
        if $data_states[state_id].minus_state_set.include?(i)
          ###状态去除修正
          keep_flag = false
          if !STATEMINUS_MODIFICATION[[state_id,i]].nil?
            keep_flag = eval(STATEMINUS_MODIFICATION[[state_id,i]])
          end
          remove_state(i) if keep_flag == false
        end
      end
      # 按比例大的排序 (值相等的情况下按照强度排序)
      @states.sort! do |a, b|
        state_a = $data_states[a]
        state_b = $data_states[b]
        if state_a.rating > state_b.rating
          -1
        elsif state_a.rating < state_b.rating
          +1
        elsif state_a.restriction > state_b.restriction
          -1
        elsif state_a.restriction < state_b.restriction
          +1
        else
          a <=> b
        end
      end
    end
    # 强制附加的场合
    if force
      # 设置为自然解除的最低回数 -1 (无效)
      @states_turn[state_id] = force_turn
    #end
    # 不能强制附加的场合
    else
    #if @states_turn[state_id].nil?
    #unless @states_turn[state_id] < 0
        # 设置为自然解除的最低回数
        #@states_turn[state_id] = $data_states[state_id].hold_turn
    #end
    
      ##########################
      # 根据状态的附加选项       
      if $data_states[state_id].options.include?("a")
        stateturn = 0
      else
        stateturn = $data_states[state_id].hold_turn
      end
      if $data_states[state_id].options.include?("p") and !@states_turn[state_id].nil?
        @states_turn[state_id] += stateturn 
      else
        @states_turn[state_id] = stateturn
      end
      ##########################
    
    end
    # 无法行动的场合
    unless movable?
      # 清除行动
      @current_action.clear
    end
    # 检查 HP 及 SP 的最大值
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
  # ● 判断状态是否为 full
  #     state_id : 状态 ID
  #--------------------------------------------------------------------------
  def state_full?(state_id)
    # 如果符合被附加的状态的条件就返回 false
    unless self.state?(state_id)
      return false
    end
    # 秩序回合数 -1 (自动状态) 然后返回 true
    unless @states_turn[state_id].nil?
      if @states_turn[state_id] < 0
        return true
      end
    end
    # 当持续回合数等于自然解除的最低回合数时返回 ture
    return @states_turn[state_id] >= $data_states[state_id].hold_turn
  end
end

#==============================================================================
# ■ Game_Actor
#------------------------------------------------------------------------------
# 　处理角色的类。本类在 Game_Actors 类 ($game_actors)
# 的内部使用、Game_Party 类请参考 ($game_party) 。
#==============================================================================

class Game_Actor < Game_Battler
  #--------------------------------------------------------------------------
  # ● 设置
  #     actor_id : 角色 ID
  #--------------------------------------------------------------------------
  alias :birth_setup_20100702 :setup
  def setup(actor_id)
    birth_setup_20100702(actor_id)
    reset_initial_states
    # 刷新自动状态
    #update_auto_state(nil, $data_armors[@armor1_id])
    #update_auto_state(nil, $data_armors[@armor2_id])
    #update_auto_state(nil, $data_armors[@armor3_id])
    #update_auto_state(nil, $data_armors[@armor4_id])
  end
end

class Game_Enemy < Game_Battler
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     troop_id     : 循环 ID
  #     member_index : 循环成员的索引
  #--------------------------------------------------------------------------
  alias :birth_initialize_zunk_20100703 :initialize
  def initialize(troop_id, member_index)
    birth_initialize_zunk_20100703(troop_id, member_index)
    reset_initial_states
  end
end



module RPG
  class State
    def name
      if @new_name.nil?
        name_setting()
      end
      return @new_name
    end
    
    def options
      if @options.nil?
        name_setting()
      end
      return @options
    end
    
    def unit
      if @unit.nil?
        name_setting()
      end
      return @unit
    end
    
    def name_setting
      names = @name.split(/ +-/)
      @new_name = names.shift
      if @new_name.nil?
        @new_name = ''
      end
      @options = names.shift
      if @options.nil?
        @options = []
      else
        @options = @options.scan(/./)
      end
      @unit = names.shift
      if @unit.nil?
        @unit = "回合"
      end
    end
    
  end
end