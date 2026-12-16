#==============================================================================
# ■ Window_Help
#------------------------------------------------------------------------------
# 　特技及物品的说明、角色的状态显示的窗口。
#==============================================================================

class Window_SkillHelp < Window_Base
  attr_accessor :actor
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #--------------------------------------------------------------------------
  def initialize(actor)
    @noframe = true
    super(320-50+18, 0, 320+50-18,416)
    
    self.contents = Bitmap.new(width - 32, height - 32)
    if $game_temp.in_battle
      self.height = 256+64+100
      self.back_opacity = 160
    end
    self.actor=actor  
  end
  
 #--------------------------------------------------------------------------
  # ● 设置角色
  #--------------------------------------------------------------------------
  def actor=(actor)
     @actor = actor
      #################################
      #词汇库设置
      @atk_word  = $data_system.words.atk 
      @pdef_word  = $data_system.words.pdef 
      @mdef_word  = $data_system.words.mdef
      @str_word = $data_system.words.str 
      @dex_word = $data_system.words.dex
      @agi_word = $data_system.words.agi 
      @int_word = $data_system.words.int 
      if @actor.is_a?(Game_Actor)
        unless STATUS_VOCABULARY[@actor.class_id].nil?
           unless STATUS_VOCABULARY[@actor.class_id]["atk"].nil?
            @atk_word = STATUS_VOCABULARY[@actor.class_id]["atk"]
          end
          unless STATUS_VOCABULARY[@actor.class_id]["pdef"].nil?
            @pdef_word = STATUS_VOCABULARY[@actor.class_id]["pdef"]
          end     
          unless STATUS_VOCABULARY[@actor.class_id]["mdef"].nil?
            @mdef_word = STATUS_VOCABULARY[@actor.class_id]["mdef"]
          end            
          unless STATUS_VOCABULARY[@actor.class_id]["str"].nil?
            @str_word = STATUS_VOCABULARY[@actor.class_id]["str"]
          end
          unless STATUS_VOCABULARY[@actor.class_id]["dex"].nil?
            @dex_word = STATUS_VOCABULARY[@actor.class_id]["dex"]
          end
          unless STATUS_VOCABULARY[@actor.class_id]["agi"].nil?
            @agi_word = STATUS_VOCABULARY[@actor.class_id]["agi"]
          end
          unless STATUS_VOCABULARY[@actor.class_id]["int"].nil?
            @int_word = STATUS_VOCABULARY[@actor.class_id]["int"]
          end
        end
      end
    #################################   
  end  
    
 #--------------------------------------------------------------------------
  # ● 设置文本
  #     text  : 窗口显示的字符串
  #     align : 对齐方式 (0..左对齐、1..中间对齐、2..右对齐)
  #--------------------------------------------------------------------------
  def set_text(skill,extra_desc="") 
    return if @actor.nil?
    if skill !=nil
      fontsize=16        #定义文字大小
      infx=140 -16          #定义说明文字左边内容的宽度
      y=20               #定义行距
      self.contents.clear
      self.contents.font.color = normal_color
      self.contents.font.size = fontsize
      xx=0 
      yy=0
      spec_effects = skill.special_effects ##战斗特效
      
      case skill.id
      when 16600000000
        skill.description = "椛椛有条不紊的组织队员组成阵地警戒模式，所有队员受到的伤害降低50%，处于阵地中的队员受到的治疗效果允许被暴击，如椛昏迷则效果消失。"
      when 2789999999
        skill.description = "魔理沙的最终压箱之技，一次性释放全部灵力，每消耗50点灵力可以提升1%的伤害，但每提升1%的伤害需要额外消耗1点灵力。"
      end
      
      if @actor.state?(650999999999)
        s=((EasyConv.s2u(skill.description)).chop+extra_desc).scan(/./)
      else      
        s=(skill.description+extra_desc).scan(/./)
      end
      
      
      space = self.contents.text_size(" ").width
      unless s.empty?
        #一行显示21个字
        for i in s
          sss = self.contents.text_size(i)
          if (xx+sss.width)>(width - 32)#超过屏幕就换行
            yy+=y
            xx=4
          end
          self.contents.draw_text(xx, yy, sss.width+4, sss.height+4, i)
          xx+=sss.width
        end
        self.contents.font.size = fontsize
        xx=0
        yy+=y
        ###########
        #pwdname="test.txt"
        #ff = File.open(pwdname,"w")
        #ff.write(i)
        #ff.close
        ########
      else
        sss = self.contents.text_size(" ")
      end
      
      self.contents.font.color=system_color
      if @actor.state?(6500000000000)
        self.contents.draw_text(xx, yy, infx, sss.height, EasyConv.s2u("效果范围").chop)
      else
        self.contents.draw_text(xx, yy, infx, sss.height, "效果范围")
      end
      
      xx=infx
      self.contents.font.color=normal_color
      case skill.scope
        when 0
          i="无"
        when 1
          i="敌方单体"
        when 2
          i="敌方全体"
        when 3
          i="我方单体"
        when 4
          i="我方全体"
        when 5
          i="我方濒死单体"
        when 6
          i="我方濒死全体"
        when 7
          i="自身"
        when 8
          i="全域"
        when 9
          i="敌方随机"
        when 10
          i="我方随机"
        when 11
          i="全域随机"
        else
          i="全域"
      end
      multi_target=XRXS.element_amount(skill.element_set, XRXS19::MULT_TARGETS)
      if multi_target.to_i > 0
        i+="×"+multi_target.to_i.to_s
      end
      if skill.jumps != 0
        i+=(", "+skill.jumps.to_s+"次跳转")
      end
      i = EasyConv.s2u(i).chop if @actor.state?(6500000000000)
      self.contents.draw_text(xx, yy, infx, sss.height, i)
      xx=0
      yy+=y
      self.contents.font.color=system_color
      if @actor.state?(6500000000)
        self.contents.draw_text(xx, yy, infx, sss.height, EasyConv.s2u("基础威力").chop)
      else
        self.contents.draw_text(xx, yy, infx, sss.height, "基础威力")
      end
      xx=infx
      self.contents.font.color=normal_color
      if spec_effects[10] == 0
        atk_power = skill.power(@actor)
        atk_text = atk_power.to_s
      else
        atk_power=spec_effects[10]
        atk_text = "固定伤害"+atk_power.to_s
      end
      if skill.hits != 1
        atk_text+=("×"+skill.hits.to_s+"Hits")
      end
      if @actor.state?(65000)
        self.contents.draw_text(xx, yy, infx*2, sss.height, EasyConv.s2u(atk_text).chop)
      else
        self.contents.draw_text(xx, yy, infx*2, sss.height, atk_text)
      end
      
      boost = (skill.red*100/10/skill.hits).round/100.0 #本应red==20时为100%攻击，现在算成10好了
      if boost != 1 and atk_power != 0
        xx=0
        yy+=y
        self.contents.font.color=system_color
        if @actor.state?(65000)
          self.contents.draw_text(xx, yy, infx, sss.height, EasyConv.s2u("伤害放大").chop)
        else
          self.contents.draw_text(xx, yy, infx, sss.height, "伤害放大")
        end
        
        xx=infx
        self.contents.font.color=normal_color
        atk_text=(boost.to_s+"倍")
        if @actor.state?(65000)
          self.contents.draw_text(xx, yy, infx*2, sss.height, EasyConv.s2u(atk_text).chop)
        else
          self.contents.draw_text(xx, yy, infx*2, sss.height, atk_text)
        end
        
      end
      xx=0
      yy+=y
      self.contents.font.color=system_color
      if @actor.state?(65000)
        self.contents.draw_text(xx, yy, infx, sss.height, EasyConv.s2u("受属性影响").chop)
      else
        self.contents.draw_text(xx, yy, infx, sss.height, "受属性影响")
      end
      
      xx=infx
      self.contents.font.color=normal_color
      #self.contents.draw_text(xx, yy, infx*2, sss.height, "攻击 "+skill.atk_f.to_s+" 魔力 "+skill.int_f.to_s)    
      if @actor.state?(65000)
        self.contents.draw_text(xx, yy, infx*2, sss.height, EasyConv.s2u(@atk_word).chop+" "+skill.atk_f.to_s+" "+EasyConv.s2u(@int_word).chop+" "+skill.int_f.to_s)    
      else
        self.contents.draw_text(xx, yy, infx*2, sss.height, @atk_word+" "+skill.atk_f.to_s+" "+@int_word+" "+skill.int_f.to_s)    
      end
      
      xx=0
      yy+=y
      #self.contents.font.color=system_color
      #self.contents.draw_text(xx, yy, infx, sss.height, "受能力影响度")
      xx=infx
      self.contents.font.color=normal_color
      #self.contents.draw_text(xx, yy, infx*2, sss.height, "力量 "+skill.str_f.to_s+" 灵巧 "+skill.dex_f.to_s+" 速度 "+skill.agi_f.to_s)      
      if @actor.state?(65000)
        self.contents.draw_text(xx, yy, infx*2, sss.height, EasyConv.s2u(@str_word).chop+" "+skill.str_f.to_s+" "+EasyConv.s2u(@dex_word).chop+" "+skill.dex_f.to_s+" "+EasyConv.s2u(@agi_word).chop+" "+skill.agi_f.to_s)  
      else
        self.contents.draw_text(xx, yy, infx*2, sss.height, @str_word+" "+skill.str_f.to_s+" "+@dex_word+" "+skill.dex_f.to_s+" "+@agi_word+" "+skill.agi_f.to_s) 
      end
      
      xx=0
      yy+=y
      self.contents.font.color=system_color
      if @actor.state?(65000)
        self.contents.draw_text(xx, yy, infx, sss.height, EasyConv.s2u("受对象属性影响").chop)
      else
        self.contents.draw_text(xx, yy, infx, sss.height, "受对象属性影响")
      end
      
      xx=infx
      self.contents.font.color=normal_color
      if @actor.state?(65000)
        self.contents.draw_text(xx, yy, infx*2, sss.height, EasyConv.s2u("物防").chop+" "+skill.pdef_f.to_s+" "+EasyConv.s2u("魔防").chop + " " +skill.mdef_f.to_s+" " +EasyConv.s2u("回避").chop+skill.eva_f.to_s)      
      else
        self.contents.draw_text(xx, yy, infx*2, sss.height, "物防 "+skill.pdef_f.to_s+" 魔防 "+skill.mdef_f.to_s+" 回避"+skill.eva_f.to_s)      
      end
      
      xx=0
      yy+=y
      self.contents.font.color=system_color
      if @actor.state?(65000)
        self.contents.draw_text(xx, yy, infx, sss.height,  EasyConv.s2u("威力波动度").chop)
      else
        self.contents.draw_text(xx, yy, infx, sss.height, "威力波动度")
      end
      
      xx=infx
      self.contents.font.color=normal_color
      self.contents.draw_text(xx, yy, infx*2, sss.height, skill.variance.to_s) 
      xx=0
      yy+=y
      self.contents.font.color=system_color
      if @actor.state?(65000)
        self.contents.draw_text(xx, yy, infx, sss.height, EasyConv.s2u("命中值(基/总)").chop)
      else
        self.contents.draw_text(xx, yy, infx, sss.height, "命中值(基/总)")
      end
      
      xx=infx
      self.contents.font.color=normal_color
      unless XRXS.element_include?(skill.element_set, XRXS19::IGNORE_EVADE)
        unless (@actor.state?(ABSOLUTE_HIT_STATE) or @actor.state?(755))  #绝对命中
          #base_total_hit = skill.hit + @actor.inherent_dex / 50.0
          base_total_hit = skill.hit + @actor.dex / 50.0
          total_hit = skill.hit + @actor.dex / 50.0
          #total_hit = Talent.天赋命中率修正(@actor,@actor,skill,total_hit)
          total_hit *= @actor.hit_bonus
          if total_hit.round > base_total_hit.round
            self.contents.font.color = buff_color
          elsif total_hit.round < base_total_hit.round
            self.contents.font.color = debuff_color
          end
          total_hit = (total_hit*100).round / 100.0
          self.contents.draw_text(xx, yy, infx*2, sss.height, skill.hit.to_s+"/"+total_hit.to_s)
          self.contents.font.color=normal_color
          self.contents.draw_text(xx, yy, infx*2, sss.height, skill.hit.to_s+"/")
        else
          self.contents.font.color = buff_color
          if @actor.state?(65000)
            self.contents.draw_text(xx, yy, infx*2, sss.height, EasyConv.s2u("绝对命中").chop)
          else
            self.contents.draw_text(xx, yy, infx*2, sss.height, "绝对命中")
          end
          
        end
      else
        if @actor.state?(65000)
          self.contents.draw_text(xx, yy, infx*2, sss.height, EasyConv.s2u("必然命中").chop)
        else
          self.contents.draw_text(xx, yy, infx*2, sss.height, "必然命中")
        end
        
      end
      xx=0
      yy+=y
      self.contents.font.color=system_color
      if @actor.state?(65000)
        self.contents.draw_text(xx, yy, infx, sss.height, EasyConv.s2u("咏唱时间").chop)
      else
        self.contents.draw_text(xx, yy, infx, sss.height, "咏唱时间")
      end
      
      xx=infx
      recite_time = @actor.recite_rtp(skill.id)
      base_recite_time = @actor.recite_rtp(skill.id,true)
      if recite_time < base_recite_time
        self.contents.font.color = buff_color
      elsif recite_time > base_recite_time
        self.contents.font.color = debuff_color
      else
        self.contents.font.color=normal_color
      end
      if base_recite_time - recite_time > 0        
        text1 = "  (↓"+(base_recite_time - recite_time).to_s+")"
      elsif base_recite_time - recite_time == 0
        text1 = ""
      else
        text1 = "  (↑"+(recite_time - base_recite_time).to_s+")"
      end    
      if recite_time > 0        
        text2 = recite_time.to_s
      else
        if @actor.state?(65000)
          text2 = EasyConv.s2u("瞬发").chop
        else
          text2 = "瞬发"
        end
        
      end       
      self.contents.draw_text(xx, yy, infx*2, sss.height, text2+text1)
      
      element=""
      race=""      
      for i in skill.element_set
        if i <=8
          element =element+" "+$data_system.elements[i]
        elsif i>8 and i<=16
          race=race+" "+$data_system.elements[i]
        end
        if i>16
          break
        end
      end
      begin
        coef = atk_power/atk_power.abs
      rescue
        coef = 1
      end
      for i in 0...spec_effects.size
        case i
        when 0 # AT伤害值(数值)(1.03)
          if spec_effects[i] > 0
            element =element+" "+"行动力伤害"
          elsif spec_effects[i] < 0
            element =element+" "+"行动力回复"
          end
        when 1# HP伤害率(数值%)
        when 2 # SP伤害率(数值%)
          next if spec_effects[4] != 0
          if spec_effects[i]*coef > 0
            element =element+" "+"灵力伤害"
          elsif spec_effects[i]*coef < 0
            element =element+" "+"灵力回复"
          end
        when 3 # HP吸收率(数值%)
          if spec_effects[i]*coef > 0
            element =element+" "+"体力吸收"
          elsif spec_effects[i]*coef < 0
            element =element+" "+"体力反吸收"
          end
        when 4 # SP吸收率(数值%)
          if spec_effects[i]*coef > 0
            element =element+" "+"灵力吸收"
          elsif spec_effects[i]*coef < 0
            element =element+" "+"灵力反吸收"
          end
        end
      end       
        
      unless race == ""
        xx=0 
        yy+=y
        self.contents.font.color=system_color
        if @actor.state?(65000000)
          self.contents.draw_text(xx, yy, infx, sss.height, EasyConv.s2u("特效对象种族").chop)
        else
          self.contents.draw_text(xx, yy, infx, sss.height, "特效对象种族")
        end
        
        xx=infx-space
        self.contents.font.color=normal_color
        s=[]
        if @actor.state?(6500000000)
          s=EasyConv.s2u(race).chop.scan(/./)
        else
          s=race.scan(/./)
        end
        #一行显示21个字
        for i in s
          sss = self.contents.text_size(i)
          if (xx+sss.width)>(width - 32)#超过屏幕就换行
            yy+=y
            xx=infx
          end
          self.contents.draw_text(xx, yy, sss.width, sss.height, i)
          xx+=sss.width
        end
      end
      unless element == ""
        yy+=y
        xx=0
        self.contents.font.color=system_color
        if @actor.state?(65000000000)
          self.contents.draw_text(xx, yy, infx, sss.height, EasyConv.s2u("攻击属性").chop)
        else
          self.contents.draw_text(xx, yy, infx, sss.height, "攻击属性")
        end
        
        xx=infx-space
        self.contents.font.color=normal_color
        s=[]
        if @actor.state?(650000000000)
          s=EasyConv.s2u(element).chop.scan(/./)
        else
          s=element.scan(/./)
        end
        
        #一行显示21个字
        for i in s
          sss = self.contents.text_size(i)
          if (xx+sss.width)>(width - 32)#超过屏幕就换行
            yy+=y
            xx=infx
          end
          self.contents.draw_text(xx, yy, sss.width, sss.height, i)
          xx+=sss.width
        end
      end
      
      unless skill.plus_state_set.empty?
        xx=0 
        yy+=y
        race=""
        for i in skill.plus_state_set
            race=race+"["+$data_states[i].name+"]"
        end
        self.contents.font.color=system_color
        if @actor.state?(6500000000000)
          self.contents.draw_text(xx, yy, infx, sss.height, EasyConv.s2u("附加状态").chop)
        else
          self.contents.draw_text(xx, yy, infx, sss.height, "附加状态")
        end
        
        xx=infx
        self.contents.font.color=normal_color
        s=[]
        if @actor.state?(6500000000)
          s=EasyConv.s2u(race).chop.scan(/./)
        else
          s=race.scan(/./)
        end
        #一行显示21个字
        for i in s
          sss = self.contents.text_size(i)
          if (xx+sss.width)>(width - 32)#超过屏幕就换行
            yy+=y
            xx=infx
          end
          self.contents.draw_text(xx, yy, sss.width, sss.height, i)
          xx+=sss.width
        end
      end
      
      unless skill.minus_state_set.empty?
        xx=0 
        yy+=y
        race=""
        for i in skill.minus_state_set
            race=race+"["+$data_states[i].name+"]"
        end
        self.contents.font.color=system_color
        if @actor.state?(65000000000000)
          self.contents.draw_text(xx, yy, infx, sss.height, EasyConv.s2u("解除状态").chop)
        else
          self.contents.draw_text(xx, yy, infx, sss.height, "解除状态")
        end
        
        xx=infx
        self.contents.font.color=normal_color
        s=[]
        if @actor.state?(6500000000000)
          s=EasyConv.s2u(race).chop.scan(/./)
        else
          s=race.scan(/./)
        end
        #一行显示21个字
        for i in s
          sss = self.contents.text_size(i)
          if (xx+sss.width)>(width - 32)#超过屏幕就换行
            yy+=y
            xx=infx
          end
          self.contents.draw_text(xx, yy, sss.width, sss.height, i)
          xx+=sss.width
        end
      end
    end
    
    #对敌人来说到此为止
    return if @actor.is_a?(Game_Enemy)
    
    ##释放需要物品
    req_item = @actor.medium(skill.id)
    unless req_item == false
      xx=0
      yy+=y
      race=""
      for set in req_item
        id = @actor.item_name(set[0])
        number = $game_party.item_number(id)
        race=race+"["+$data_items[id].name+"(剩余"+number.to_s+")]"
      end
      self.contents.font.color=system_color
      if @actor.state?(650000000000000)
        self.contents.draw_text(xx, yy, infx, sss.height, EasyConv.s2u("需要物品").chop)
      else
        self.contents.draw_text(xx, yy, infx, sss.height, "需要物品")
      end
      
      xx=infx   
      self.contents.font.color=normal_color
      s=[]
      if @actor.state?(65000000000000)
        s=EasyConv.s2u(race).chop.scan(/./)
      else
        s=race.scan(/./)
      end
      #一行显示21个字
      for i in s
        sss = self.contents.text_size(i)
        if (xx+sss.width)>(width - 32)#超过屏幕就换行
          yy+=y
          xx=infx
        end
        self.contents.draw_text(xx, yy, sss.width, sss.height, i)
        xx+=sss.width
      end   
    end
    
    
    #xx=0
   # yy+=y
    #self.contents.font.color=system_color
    stats = $game_party.get_stats_action("skill",skill.id,@actor.id)
   # self.contents.draw_text(xx, yy, infx*2, sss.height, )      
    
    
    ####调试：返回最近平均伤害
    #if $DEBUG or $BTEST or $内测阶段
      xx=0
      yy+=y
      self.contents.font.color=system_color
      
      if @actor.state?(6500000000)
        text = EasyConv.s2u("最近").chop+DETAIL_STATS_COUNT.to_s+EasyConv.s2u("次技能平均(伤害/回复/烧魔/回魔)：").chop
      else
        text = "最近"+DETAIL_STATS_COUNT.to_s+"次技能平均(伤害/回复/烧魔/回魔)："
      end
      
      self.contents.draw_text(xx, yy, infx*3, sss.height, text) 
      xx=0
      yy+=y
      avg = [0,0,0,0]
      for set in stats[5]
        for i in 0...4
          avg[i]+=(set[i]/stats[5].size)
        end
      end
      for i in 0...4
        if avg[i] >= 1000000
          avg[i] = avg[i].to_abbr
        else
          avg[i] = (avg[i]).to_s
        end
      end
      if @actor.state?(650000000000000)
        text = avg[0].to_s+"/"+avg[1].to_s+"/"+avg[2].to_s+"/"+avg[3].to_s+EasyConv.s2u(" (共使用").chop+stats[0].to_s+EasyConv.s2u("次)").chop
      else
        text = avg[0].to_s+"/"+avg[1].to_s+"/"+avg[2].to_s+"/"+avg[3].to_s+" (共使用"+stats[0].to_s+"次)"
      end
      
      self.contents.draw_text(xx, yy, infx*4, sss.height, text)      
    #end
    #####################################
    
    self.visible = true
  end
  
end
#==============================================================================
# ■ Window_Skill
#------------------------------------------------------------------------------
# 　特技画面、战斗画面、显示可以使用的特技浏览的窗口。
#==============================================================================

class Window_Skill < Window_Selectable
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     actor : 角色
  #--------------------------------------------------------------------------
  def initialize(actor)#改变大小和位置★★★★★
    @noframe = true
    super(0, 0, 320-50+18, 416)
    @actor = actor
    @column_max = 1#改变列数,原版是1..........★★★★★
    self.index = 0
    # 战斗中的情况下将窗口移至中央并将其半透明化
    #@bg_sprite = BG_Sprite.new([""]) 
    @bg_sprite = BG_Sprite.new(["Window_Skill"]) 
    if $game_temp.in_battle
      self.y = 0
      self.height = 256+64+100
      self.back_opacity = 160
      @bg_sprite.opacity = 0
      @bg_sprite.z = 9998
    end
    refresh
  end
  #--------------------------------------------------------------------------
  # ● 更换可见性
  #--------------------------------------------------------------------------
  def visible=(value)
    @bg_sprite.visible = value
    super(value)
  end
  #--------------------------------------------------------------------------
  # ● 获取特技
  #--------------------------------------------------------------------------
  def skill(i = self.index)
    plus_id = 0
    
    skill_id = @data[i].id
    for state_id in ALTERNATIVE_SKILL_STATES.keys
      if @actor.state?(state_id)
        if ALTERNATIVE_SKILL_STATES[state_id][skill_id] != nil
          plus_id = ALTERNATIVE_SKILL_STATES[state_id][skill_id] - skill_id
          break
        end
      end
    end
    if plus_id == 0
      return @data[i]
    else
      return $data_skills[skill_id+plus_id]
    end
  end
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    if self.contents != nil
      self.contents.dispose
      self.contents = nil
    end
    @data = []    
=begin
    ######战斗换人技能
    if $scene.is_a?(Scene_Battle) and $game_switches[$队伍系统启用开关编号] 
      if $game_party.actors.index(@actor) == 0
        skill_alter = []
        skill_alter[0] = $data_skills[$换人技能编号A]
        skill_alter[1] = $data_skills[$换人技能编号B]           
        for i in 0...2
          alter_flag = true 
          alter_actor = $game_party.followers[i]
          if alter_actor.nil? #不存在替换
            alter_flag = false
          elsif alter_actor.class_id == SOY_SAUCE_PARTY_ID #替换是酱油党
            alter_flag = false
          elsif $scene.actor_fixed?(alter_actor) and $game_party.team_id!=ARENA_TEAM_ID #锁定角色
            alter_flag = false
          end
          if alter_flag
            skill_alter[i].name = "替换 "+alter_actor.name+" 上场"
            @data.push(skill_alter[i])
            @index = i+1
          end        
        end
      end
    end
=end    
    ######    
    for i in 0...@actor.skills.size
      skill = $data_skills[@actor.skills[i]]
      if skill != nil
        @data.push(skill)
      end
    end
    
    @data = shuffle(@data) if @actor.state?(650)
    
    if !$game_variables[559].is_a?(Array)
      $game_variables[559] = []
    end
    
    if @actor.state?(378)
      if $game_variables[558] != @actor.id
        $game_variables[558] = @actor.id
        $game_variables[559] = skill_delete(@data)
      end
    end
    @data = $game_variables[559] if @actor.state?(378)
    
    
     # 如果项目数不是 0 就生成位图、重新描绘全部项目
    @item_max = @data.size
    if @item_max > 0
      self.contents = Bitmap.new(width - 32, row_max * 32)
      self.contents.font.size = 16
      for i in 0...@item_max
        draw_item(i)
      end
    end
  end
  ########
  def shuffle(skill_list)
    tmpList1 = skill_list #存放旧数组
    tmpList2 = [] #存放新数组
    i = skill_list.size
    j = i
    for a in 0...i
      b = rand(j).floor
      tmpList2.push(tmpList1[b])
      tmpList1.delete(tmpList1[b])
      j -= 1
    end
    return tmpList2
  end
  def skill_delete(skill_list)
    i = skill_list.size
    for a in 0...i
      if rand(100)<[(30 + $game_temp.battle_turn),80].min
        skill_list[a]=$data_skills[1578]
      end
    end
    return skill_list
  end
  
  
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def update
    @bg_sprite.update
    @bg_sprite.z = self.z - 1
    super
  end
  #--------------------------------------------------------------------------
  # ● 描绘项目
  #     index : 项目编号
  #--------------------------------------------------------------------------
  def draw_item(index)
    skill = self.skill(index)#@data[index]
    if @actor.skill_can_use?(skill.id)
      self.contents.font.color = normal_color
    else
      self.contents.font.color = disabled_color
    end
#    x = 4 + index % 2 * (288 + 32)
#    y = index / 2 * 32
    x=0########33
    y=index*32###########改变xy的计算方法★★★★★
    rect = Rect.new(x, y, self.width / @column_max - 32, 32)
    self.contents.fill_rect(rect, Color.new(0, 0, 0, 0))
    if @actor.state?(650000)
      bitmap = RPG::Cache.icon("乱码")
    else
      bitmap = RPG::Cache.icon(skill.icon_name)
    end
    
    opacity = self.contents.font.color == normal_color ? 255 : 128
    self.contents.blt(x, y + 4, bitmap, Rect.new(0, 0, 24, 24), opacity)
    if @actor.state?(650000)
      self.contents.draw_text(x + 24, y, 204, 32, (EasyConv.s2u(skill.name).delete "?qwertyuioplkjhgfdsazxcvbnmMNBVCXZASDFGHJKLPOIUYTREWQ "), 0)
    else
      self.contents.draw_text(x + 24, y, 204, 32, skill.name, 0)
    end
    
    if @actor.state?(650000) && (!$game_party.ultra_mode)
      self.contents.draw_text(x + 232-50+18+26-6, y, 48, 32, "????", 0)   
    else
#      if skill.sp_cost(@actor) !=0
 #       self.contents.draw_text(x + 232-50+18+26, y, 48, 32, skill.sp_cost(@actor).to_s, 0)    
        #new_sp_cost = Talent.天赋技能消耗修正(@actor,skill)
        #self.contents.draw_text(x + 232-50+18+26-6, y, 48, 32, new_sp_cost.to_s, 0)   
  #    end
       if skill.sp_cost(@actor) !=0
  # ★★★ 判断是否为 HP 消耗 ★★★
        if skill.element_set.include?($data_system.elements.index("HP消费"))
          self.contents.font.color = Color.new(255, 0, 0)   # 红色
        else
          self.contents.font.color = normal_color            # 白色
        end
       self.contents.draw_text(x + 232-50+18+26, y, 48, 32, skill.sp_cost(@actor).to_s, 0)
       self.contents.font.color = normal_color              # 恢复白色
     end
  end
end
  #--------------------------------------------------------------------------
  # ● 刷新帮助文本
  #--------------------------------------------------------------------------
  def update_help
    @help_window.set_text(skill)#★★★★★
  end
  #--------------------------------------------------------------------------
  # ● 释放
  #--------------------------------------------------------------------------
  def dispose
    @bg_sprite.dispose
    super
  end

end

#==============================================================================
# ■ Window_SkillStatus
#------------------------------------------------------------------------------
# 　显示特技画面、特技使用者的窗口。
#==============================================================================

class Window_SkillStatus < Window_Base
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     actor : 角色
  #--------------------------------------------------------------------------
  def initialize(actor)#改变大小和位置★★★★★
    super(0, 416, 640, 64)
    self.contents = Bitmap.new(width - 32, height - 32)
    @actor = actor
=begin
    @ani_sprite = Sprite_Character_Ani.new(nil)
    @ani_sprite.x = 4+32+4
    @ani_sprite.y = 416+48+8
    # 特殊处理
    if actor.name == "梅莉"
      @ani_sprite.character_name = "梅莉"
      @ani_sprite.character_hue = 0
    elsif actor.name == "帕蒂尔·玛蒂尔"
      @ani_sprite.character_name = ""
      @ani_sprite.character_hue = 0
    else
      @ani_sprite.character_name = actor.character_name
      @ani_sprite.character_hue = actor.character_hue
    end
    @ani_sprite.z = self.z + 5
    @ani_sprite.play("down")
=end
    refresh
  end
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear
    self.contents.font.size = 16
    draw_actor_name(@actor, 44, 0)
    draw_actor_state(@actor, 160, 0)
    draw_actor_hp_meter_line(@actor, 314, 11, 110, 12) ####
    draw_actor_hp(@actor, 274, 0 ,152)
    draw_actor_sp_meter_line(@actor, 490, 11, 110, 12) ####
    draw_actor_sp(@actor, 450, 0 , 152)
  end
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def update
=begin
    if @ani_sprite.update == true
      @assit_walk_count = 0 if @assit_walk_count.nil?
      @assit_walk_count += 1
      if @assit_walk_count > 2
        turn_seq = [2,4,8,6]
        @assit_seq_number = 0 if @assit_seq_number.nil?
        @assit_seq_number += 1
        @assit_seq_number = 0 if @assit_seq_number > 3
        @ani_sprite.character_direction = turn_seq[@assit_seq_number]
        @assit_walk_count = 0
      end
    end
=end
    super
  end
  #--------------------------------------------------------------------------
  # ● 清除
  #--------------------------------------------------------------------------
  def dispose
#    @ani_sprite.dispose
    super
  end
end

#==============================================================================
# ■ Scene_Skill
#------------------------------------------------------------------------------
# 　处理特技画面的类。
#==============================================================================
# 修正了和RATB物品消耗脚本的兼容性 Zunk 2010 02 24
# 请将本脚本放在RATB物品消耗剧本的后面

class Scene_Skill
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     actor_index : 角色索引
  #--------------------------------------------------------------------------
  def initialize(actor_index = 0, equip_index = 0)
    @actor_index = actor_index
    ##记录队伍
    #@followers_party = $game_party.select_followers
  end
  #--------------------------------------------------------------------------
  # ● 主处理
  #--------------------------------------------------------------------------
  def main
    # 获取角色
    @actor = $game_party.actors[@actor_index]
    @actor.reset_external_skills ###技能习得管理
    # 生成帮助窗口、状态窗口、特技窗口
    @help_window = Window_SkillHelp.new(@actor)#★★★★★★★★★★★★★★★★★★
    @status_window = Window_SkillStatus.new(@actor)
    @skill_window = Window_Skill.new(@actor)
    TouhouMenuLayers.set_windows([@help_window, @status_window, @skill_window])
    @skill_window.update
    # 关联帮助窗口
    @skill_window.help_window = @help_window
    # 生成目标窗口 (设置为不可见?不活动)
    @target_window = Window_Target.new
    TouhouMenuLayers.set_target(@target_window)
    @target_window.visible = false
    @target_window.active = false
    # 执行过渡
    Graphics.transition
    # 主循环
    loop do
      # 刷新游戏画面
      Graphics.update
      # 刷新输入信息
      Input.update
      Screen.check_input
      # 刷新画面
      update
      # 如果画面切换的话就中断循环
      if $scene != self
        break
      end
    end
    # 准备过渡
    Graphics.freeze
    # 释放窗口
    @help_window.dispose
    @status_window.dispose
    @skill_window.dispose
    @target_window.dispose
  end
  #--------------------------------------------------------------------------
  # ● 刷新画面
  #--------------------------------------------------------------------------
  def update
    # 刷新窗口
#===========================到此一游==========================================    
    @target_window.update
    @status_window.update
    if Input.repeat?(Input::UP) or  Input.repeat?(Input::DOWN)
      @skill_window.update  
      @help_window.update
    end
  #=============================================================================
    # 特技窗口被激活的情况下: 调用 update_skill
    if @skill_window.active
      update_skill
      return
    end
    # 目标窗口被激活的情况下: 调用 update_target
    if @target_window.active
      update_target
      return
    end
  end
  #--------------------------------------------------------------------------
  # ● 刷新画面 (特技窗口被激活的情况下)
  #--------------------------------------------------------------------------
  def update_skill
    # 按下 B 键的情况下
    if Input.trigger?(Input::B)
      # 演奏取消 SE
      $game_system.se_play($data_system.cancel_se)
      # 切换到菜单画面
      ##$scene = Scene_Map.new#########
      $scene = Scene_Menu.new#(0,@actor_index) #####适应选人界面
      return
    end
    # 按下 C 键的情况下
    if Input.trigger?(Input::C)
      # 获取特技窗口现在选择的特技的数据
      @skill = @skill_window.skill
      # 不能使用的情况下
      if @skill == nil or not @actor.skill_can_use?(@skill.id)
        # 演奏冻结 SE
        $game_system.se_play($data_system.buzzer_se)
        return
      end
      # 演奏确定 SE
      $game_system.se_play($data_system.decision_se)
      # 效果范围是我方的情况下
      if @skill.scope >= 3
        # 激活目标窗口
        @skill_window.active = false
        #@target_window.x = (@skill_window.index + 1) % 2 * 304
        @target_window.visible = true
        @target_window.active = true
        # 设置效果范围 (单体/全体) 的对应光标位置
        if @skill.scope == 4 || @skill.scope == 6
          @target_window.index = -1
        elsif @skill.scope == 7
          @target_window.index = @actor_index - 10
        else
          @target_window.index = 0
        end
      # 效果在我方以外的情况下
      else
        # 公共事件 ID 有效的情况下
        if @skill.common_event_id > 0
          # 记录事件信息
          $触发公共事件的角色ID = @actor.id # 触发者id
          $触发公共事件的角色站位排序 = $game_party.ordinal(@actor) # 角色站位
          $触发公共事件的角色 = @actor # 角色对象
          # 预约调用公共事件
          $game_temp.common_event_id = @skill.common_event_id
          # 演奏特技使用时的 SE
          $game_system.se_play(@skill.menu_se)
          # 消耗 SP
          new_sp_cost = Talent.天赋技能消耗修正(@actor,@skill)
          #@actor.sp -= @skill.sp_cost(@actor)
          @actor.sp -= new_sp_cost
          # 再生成各窗口的内容
          @status_window.refresh
          @skill_window.refresh
          @target_window.refresh
          # 关闭菜单
          $menu_exit = true
          # 切换到地图画面
          $scene = Scene_Map.new
          # 关闭菜单
          $game_switches[$菜单使用中开关编号] = false
          return
        end
      end
      return
    end
    # 按下 R 键的情况下
    if Input.trigger?(Input::R)
      # 演奏光标 SE
      $game_system.se_play($data_system.cursor_se)
      #$game_party.select_followers = @followers_party ###切换队伍
      # 移至下一位角色
      @actor_index += 1
      @actor_index %= $game_party.actors.size
      # 切换到别的特技画面
      $scene = Scene_Skill.new(@actor_index)
      return
    end
    # 按下 L 键的情况下
    if Input.trigger?(Input::L)
      # 演奏光标 SE
      $game_system.se_play($data_system.cursor_se)
      #$game_party.select_followers = @followers_party ###切换队伍
      # 移至上一位角色
      @actor_index += $game_party.actors.size - 1
      @actor_index %= $game_party.actors.size
      # 切换到别的特技画面
      $scene = Scene_Skill.new(@actor_index)
      return
    end
  end
  #--------------------------------------------------------------------------
  # ● 刷新画面 (目标窗口被激活的情况下)
  #--------------------------------------------------------------------------
  # RTAB技能消耗物品和状态

end


#==============================================================================
# ■ Scene_Battle (分割定义 3)
#------------------------------------------------------------------------------
# 　处理战斗画面的类。
#==============================================================================
# 修正了和RATB战斗脚本的兼容性 Zunk 2010 02 24
# 请将本脚本放在RATB战斗剧本的后面

class Scene_Battle
  
#--------------------------------------------------------------------------
# ● 刷新画面 (角色命令回合 : 选择特技)
#--------------------------------------------------------------------------
def update_phase3_skill_select
    # コマンド選択中に行動不能になった場合
    unless @active_actor.inputable?
      @active_actor.current_action.clear
      command_delete
      # 次のアクターのコマンド入力へ
      phase3_next_actor
      return
    end
    @help_window.visible = false####隐藏显示敌人名称的帮助窗口★★★★★★★★★★★★★★★★★★★★★★★★★★★★
    # 设置特技窗口为可视状态 スキルウィンドウを可視状態にする
    @skill_window.visible = true
    
#==============================到此一游=======================================    
    # 刷新特技窗口 スキルウィンドウを更新
    #  @skill_window.update
    #if Input.trigger?(Input::UP) or  Input.trigger?(Input::DOWN)
    @skill_window.update
    #end
#=============================================================================
 
    # B ボタンが押された場合
    if Input.trigger?(Input::B)
      # キャンセル SE を演奏
      $game_system.se_play($data_system.cancel_se)
      # スキルの選択を終了
      end_skill_select
      return
    end
    # C ボタンが押された場合
    if Input.trigger?(Input::C)
      # スキルウィンドウで現在選択されているデータを取得
      @skill = @skill_window.skill
      # 使用できない場合
      if @skill == nil or not @active_actor.skill_can_use?(@skill.id)
        # ブザー SE を演奏
        $game_system.se_play($data_system.buzzer_se)
        return
      end
      if @skill.scope == 1 or @skill.scope == 2
        if victory?
          # ブザー SE を演奏
          $game_system.se_play($data_system.buzzer_se)
          return
        end
      end        
      # 決定 SE を演奏
      $game_system.se_play($data_system.decision_se)
      # アクションを設定
      @active_actor.current_action.skill_id = @skill.id
      # スキルウィンドウを不可視状態にする
      @skill_window.visible = false
      @skill_window.help_window.visible=false#隐藏技能信息窗口★★★★★★★#########
      # 効果範囲が敵単体の場合
      if @skill.scope == 1
        # エネミーの選択を開始
        start_enemy_select
      # 効果範囲が味方単体の場合
      elsif @skill.scope == 3 or @skill.scope == 5
        # アクターの選択を開始
        start_actor_select
      # 効果範囲が単体ではない場合
      else
        # アクションを設定
        @active_actor.current_action.kind = 1
        # スキルの選択を終了
        end_skill_select
        # 次のアクターのコマンド入力へ
        phase3_next_actor
      end
      return
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 选择特技开始
  #--------------------------------------------------------------------------

  def start_skill_select
    
    @help_window.visible = false#隐藏显示敌人名称的帮助窗口★★★★★★★★★★★★★★★★★★★★★★★★★★★★
    # スキルウィンドウを作成
    @skill_window = Window_Skill.new(@active_actor)
    @skill_window.z = 9999
    #@skill_window.index = [[@active_actor.last_use_skill_index.to_i,@skill_window.item_max-1].min,0].max
    @skill_window.index = [[@active_actor.last_use_skill_index.to_i, @skill_window.instance_variable_get(:@item_max) - 1].min, 0].max
    # 关联帮助窗口★★★★修改★★★★★★★★★★★★★★★★★★★★★★★★★★
    # ヘルプウィンドウを関連付け
    # @skill_window.help_window = @help_window
    @skill_window.help_window = Window_SkillHelp.new(@active_actor)
    @skill_window.help_window.z = 9999
    #@alter_skill_window = Window_CompositeSkill.new(@active_actor)
    #@alter_skill_window.help_window = @skill_window.help_window
    #@alter_skill_window.status_window = Window_CompositeSkillStatus.new([])
    #@alter_skill_window.z = 9999
    #@alter_skill_window.visible = false
    #@alter_skill_window.status_window.z=9999
    #@alter_skill_window.status_window.y=256+64+92
    #@alter_skill_window.status_window.visible = false 
    # アクターコマンドウィンドウを無効化
    #@alter_skill_window.update
    @skill_window.help_window.actor = @active_actor
    @skill_window.update
    @actor_command_window.active = false
    @actor_command_window.visible = false
  end
  
  #--------------------------------------------------------------------------
  # ● 选择特技结束
  #--------------------------------------------------------------------------
  alias ratb_end_skill_select_zunk end_skill_select
  def end_skill_select

    @skill_window.help_window.dispose#释放技能信息窗口★★★★★★★
    #@alter_skill_window.status_window.dispose
    #@alter_skill_window.dispose
    ratb_end_skill_select_zunk
  end

end

module RPG
  class Skill
  #--------------------------------------------------------------------------
  # ○ 特殊效果设置
  #--------------------------------------------------------------------------
  def special_effects
    set=self.element_set
    effects = []
    # AT伤害值(数值)(1.03)
    at_damage = XRXS.element_amount(set, XRXS19::AT_DAMAGE)
    effects.push(at_damage) #0
    # HP/SP伤害率(数值%)
    hp_damage = XRXS.element_percent(set, XRXS19::HP_DAMAGE)
    sp_damage = XRXS.element_percent(set, XRXS19::SP_DAMAGE)
    effects.push(hp_damage) #1
    effects.push(sp_damage) #2
    # HP/SP吸收率(数值%)
    hp_drain  = XRXS.element_percent(set, XRXS19::HP_DRAIN)
    sp_drain  = XRXS.element_percent(set, XRXS19::SP_DRAIN)
    effects.push(hp_drain) #3
    effects.push(sp_drain) #4

    # 现HP/SP威力 (true/false)
    hp_rate = XRXS.element_include?(set, XRXS19::HP_RATE)
    sp_rate = XRXS.element_include?(set, XRXS19::SP_RATE)
    effects.push(hp_rate) #5
    effects.push(hp_rate) #6
    # 会心一击率(数值%)
    returnar = XRXS.element_check(set, XRXS19::CRITICAL_HIT)
    percent = returnar[0] ? (returnar[2] == 0 ? 100 : returnar[2]) : 0
    critical_hit = percent
    effects.push(critical_hit) #7
    # 忽视躲闪 (true/false)
    ignore_evade = XRXS.element_include?(set, XRXS19::IGNORE_EVADE)
    effects.push(ignore_evade) #8
    # 追加分散度(数值)
    add_variance = XRXS.element_amount(set, XRXS19::ADD_VARIANCE)
    effects.push(add_variance) #9
    # 固定伤害值(数值)
    fix_damage = XRXS.element_amount(set, XRXS19::FIXDAMAGE)
    effects.push(fix_damage) #10
    # 追加伤害类
    special_damage_kind = 
      XRXS.element_include?(set, XRXS19::FIXDAMAGE_NOWHPTA) ? 1 :
      XRXS.element_include?(set, XRXS19::FIXDAMAGE_MAXHPTA) ? 2 :
      XRXS.element_include?(set, XRXS19::FIXDAMAGE_DIFHPTA) ? 3 :
      XRXS.element_include?(set, XRXS19::FIXDAMAGE_NOWHPUS) ? 4 :
      XRXS.element_include?(set, XRXS19::FIXDAMAGE_MAXHPUS) ? 5 :
      XRXS.element_include?(set, XRXS19::FIXDAMAGE_DIFHPUS) ? 6 :
      XRXS.element_include?(set, XRXS19::FIXDAMAGE_NOWSPTA) ? 7 :
      XRXS.element_include?(set, XRXS19::FIXDAMAGE_MAXSPTA) ? 8 :
      XRXS.element_include?(set, XRXS19::FIXDAMAGE_DIFSPTA) ? 9 :
      XRXS.element_include?(set, XRXS19::FIXDAMAGE_NOWSPUS) ? 10 :
      XRXS.element_include?(set, XRXS19::FIXDAMAGE_MAXSPUS) ? 11 :
      XRXS.element_include?(set, XRXS19::FIXDAMAGE_DIFSPUS) ? 12 :      
      0
    effects.push(special_damage_kind)
    # 行动时附加/解除自身状态(ID)
    p_state = XRXS.element_amount(set, XRXS19::P_STATE)
    m_state = XRXS.element_amount(set, XRXS19::M_STATE)
    effects.push(p_state) #11
    effects.push(m_state) #12
    # 收招时修正使用者HP/SP(数值)(1.03)
    hp_correct = XRXS.element_amount(set, XRXS19::HP_CORRECT)
    sp_correct = XRXS.element_amount(set, XRXS19::SP_CORRECT)
    effects.push(hp_correct) #13
    effects.push(sp_correct) #14
    return effects
  end
  #--------------------------------------------------------------------------
  # ○ 自动属性
  #--------------------------------------------------------------------------
  def elements
    elements = []
    for i in self.element_set
      if i <=8
        elements.push(i)
      end
      if i>8
        break
      end
    end
    return elements
  end
  #--------------------------------------------------------------------------
  # ○ 自动图标设置
  #--------------------------------------------------------------------------
  def element_icon_name
    #取得属性
    es=self.elements
    unless es.empty?
      element_name=$data_system.elements[es[0]]
    else
      element_name=nil
    end
    if es.size <= 1
      if element_name.nil?
        icon_name="物理-无"
      else
        if self.mdef_f>0
          icon_name=element_name+"-魔法"
        else
          element_name = "无" if element_name == "灵"
          icon_name="物理-"+element_name
        end
      end
    else
      icon_name = "合体技能"
    end
    return icon_name
  end
  #--------------------------------------------------------------------------
  # ○ 增加状态
  #--------------------------------------------------------------------------
  def plus_state_set
    plus=[]
    begin
      ###灵梦EX
      if @id>=985 and @id <= 992
        if $game_actors[35].weapon_id == 170
          plus.push(1) if @power > 0
          #附加MHT属性
          self.element_set.push(50) if @power > 0 && !self.element_set.include?(50)
        else
          #移除MHT属性
          self.element_set.delete(50) if @power > 0 && self.element_set.include?(50)
        end
      end
    rescue
    end
    return @plus_state_set+plus
  end
  end

  class Item
    #--------------------------------------------------------------------------
    # ○ 自动属性
    #--------------------------------------------------------------------------
    def elements
      elements = []
      for i in self.element_set
        if i <=8
          elements.push(i)
        end
        if i>8
          break
        end
      end
      return elements
    end
  end
end

class Game_Battler
  #--------------------------------------------------------------------------
  # ○ 自动属性
  #--------------------------------------------------------------------------
  def elements
    elements = []
    for i in self.element_set
      if i <=8
        elements.push(i)
      end
      if i>8
        break
      end
    end
    return elements
  end 
end