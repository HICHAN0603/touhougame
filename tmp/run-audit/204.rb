#==============================================================================
# ■ Window_Status
#------------------------------------------------------------------------------
# 　显示状态画面、完全规格的状态窗口。
#==============================================================================

class Window_Enemy_Status < Window_Base
  attr_accessor :actor
  attr_accessor :state_window
  attr_accessor :active
  attr_accessor :show_help
  
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     actor : 角色
  #--------------------------------------------------------------------------
  def initialize(actor = nil,state_details_active = false)#,show_help = true)
    @noframe = true
    super(40, 40, 560, 400-4)
    self.contents = Bitmap.new(width-32, height-32)
    @actor = actor
    @character_window = Window_Base.new(40-12,40-12,width+32+12,height+32+12)
    @character_window.contents = Bitmap.new(12+width-20, 12+height-20-1)
    @character_window.windowskin = nil
    @character_window.back_opacity = 0
    @character_window.z = self.z + 1
    
    @state_window = Window_State_Details.new(actor,true)
    @state_window.visible = state_details_active
    @state_window.active = state_details_active
    @state_window.z = self.z + 3
    
    @help_window = Window_Enemy_Command_Status.new
    @help_window.z = self.z + 2
    @help_window.active = false
    @help_window.index = 0
    
    #@show_help = show_help
    #if state_details_active # or @show_help == false 
      @help_window.visible = false
    #end
    @active = false
    #self.opacity = 0
    @bg_sprite = BG_Sprite.new(["Window_Status"])
    @bg_sprite.z = 10350
    if $game_temp.in_battle
      @bg_sprite.opacity = 255
    end
   
    refresh
  end
  #--------------------------------------------------------------------------
  # ● 更换可见性
  #--------------------------------------------------------------------------
  def phase
    return @help_window.index
  end
  #--------------------------------------------------------------------------
  # ● 更换可见性
  #--------------------------------------------------------------------------
  def visible=(value)
    @bg_sprite.visible = value
    super(value)
  end
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def update
    super
    @character_window.z = self.z + 1
    @state_window.z = self.z + 3
    @help_window.z = self.z + 2   
    @bg_sprite.z = self.z - 1
    return if @actor == nil
    if @active
      @bg_sprite.update
    #if @show_help
      if @help_window.index == 1#@state_window.active
        @help_window.visible = true unless $game_temp.message_window_showing
        @state_window.update
        # 按下 B 键的情况下
        if Input.trigger?(Input::B) or Input.trigger?(Input::LEFT)
          # 演奏取消 SE
          $game_system.se_play($data_system.cursor_se)
          @state_window.visible = false
          @state_window.active = false
          @help_window.visible = true# if @show_help
          @help_window.index = 0
          @help_window.update
          self.refresh
        end
        # 按下 C 键的情况下
        if Input.trigger?(Input::C)
          $game_system.se_play($data_system.decision_se)
          @help_window.visible = false
          unless @state_window.active_state_id == nil or $状态介绍[@state_window.active_state_id].nil?
            chat([300,460],"nil",["Blue",true],true)
            text = ""
            statetext = ""
            rate = 0
            #自动生成目标状态的数据
            if $data_states[@state_window.active_state_id].hit_rate != 100 #命中
              rate = ($data_states[@state_window.active_state_id].hit_rate-100).to_i
              if rate > 0
              text += "命中+"+rate.abs.to_s+"%，"
              elsif rate < 0
              text += "命中-"+rate.abs.to_s+"%，"
              end
            end   
            if $data_states[@state_window.active_state_id].maxhp_rate != 100 
              rate = ($data_states[@state_window.active_state_id].maxhp_rate-100).to_i
              if rate > 0
              text += "MAXHP+"+rate.abs.to_s+"%，"
              elsif rate < 0
              text += "MAXHP-"+rate.abs.to_s+"%，"
              end
            end             
            if $data_states[@state_window.active_state_id].maxsp_rate != 100 
              rate = ($data_states[@state_window.active_state_id].maxsp_rate-100).to_i
              if rate > 0
              text += "MAXSP+"+rate.abs.to_s+"%，"
              elsif rate < 0
              text += "MAXSP-"+rate.abs.to_s+"%，"
              end
            end   
            if $data_states[@state_window.active_state_id].atk_rate != 100 #攻击
              rate = ($data_states[@state_window.active_state_id].atk_rate-100).to_i
              if rate > 0
              text += "攻击+"+rate.abs.to_s+"%，"
              elsif rate < 0
              text += "攻击-"+rate.abs.to_s+"%，"
              end
            end
            if $data_states[@state_window.active_state_id].pdef_rate != 100 #物防
              rate = ($data_states[@state_window.active_state_id].pdef_rate-100).to_i
              if rate > 0
              text += "物防+"+rate.abs.to_s+"%，"
              elsif rate < 0
              text += "物防-"+rate.abs.to_s+"%，"
              end
            end
            if $data_states[@state_window.active_state_id].mdef_rate != 100 #魔防
              rate = ($data_states[@state_window.active_state_id].mdef_rate-100).to_i
              if rate > 0
              text += "魔防+"+rate.abs.to_s+"%，"
              elsif rate < 0
              text += "魔防-"+rate.abs.to_s+"%，"
              end
            end
            if $data_states[@state_window.active_state_id].str_rate != 100 
              rate = ($data_states[@state_window.active_state_id].str_rate-100).to_i
              if rate > 0
              text += "力量+"+rate.abs.to_s+"%，"
              elsif rate < 0
              text += "力量-"+rate.abs.to_s+"%，"
              end
            end
           if $data_states[@state_window.active_state_id].dex_rate != 100 
              rate = ($data_states[@state_window.active_state_id].dex_rate-100).to_i
              if rate > 0
              text += "灵巧+"+rate.abs.to_s+"%，"
              elsif rate < 0
              text += "灵巧-"+rate.abs.to_s+"%，"
              end
            end
            if $data_states[@state_window.active_state_id].agi_rate != 100 
              rate = ($data_states[@state_window.active_state_id].agi_rate-100).to_i
              if rate > 0
              text += "速度+"+rate.abs.to_s+"%，"
              elsif rate < 0
              text += "速度-"+rate.abs.to_s+"%，"
              end
            end
            if $data_states[@state_window.active_state_id].int_rate != 100 
              rate = ($data_states[@state_window.active_state_id].int_rate-100).to_i
              if rate > 0
              text += "术力+"+rate.abs.to_s+"%，"
              elsif rate < 0
              text += "术力-"+rate.abs.to_s+"%，"
              end
            end
            if $data_states[@state_window.active_state_id].eva != 0 #回避
              rate = ($data_states[@state_window.active_state_id].eva-0).to_i
              if rate > 0
                rate /= 2
              text += "回避+"+rate.abs.to_s+"，"
            elsif rate < 0
                rate /= 2
              text += "回避-"+rate.abs.to_s+"，"
              end
            end
            
      text +=$状态介绍[@state_window.active_state_id]
      s=(text).scan(/./)
      unless s.empty? 
        #一行显示32个字
        n = 0
        for i in s
          if i.length == 1
          n += 1.5
          else
          n += i.length
          end
          if n > 89
          n = 0
          statetext += "\n"
          end
          statetext += i.to_s
        end  
      end
           $game_temp.message_text = statetext 
            #$game_temp.message_text = $状态介绍[@state_window.active_state_id]+" \n"
          end
        end
        # 按下 C 键的情况下
        if Input.trigger?(Input::RIGHT)
          $game_system.se_play($data_system.cursor_se)
          @state_window.visible = false
          @state_window.active = false
          @help_window.visible = true# if @show_help
          @help_window.index = 0
          @help_window.update
          self.refresh
        end
        
       # if Input.trigger?(Input::ALT) #恋恋本我超我切换
      #   if $game_switches[814] == false
      #   $game_system.se_play($data_system.decision_se)
      #   $game_switches[814] = true
      #   else
      #   $game_system.se_play($data_system.cancel_se)
      #   $game_switches[814] = false
      #   end
      #  end

        
        
      elsif @help_window.index == 0
        @help_window.visible = true# if @show_help
        # 按下 C 键的情况下
        if Input.trigger?(Input::C) or Input.trigger?(Input::RIGHT)
          $game_system.se_play($data_system.cursor_se)
          @state_window.visible = true
          @state_window.active = true
          @help_window.visible = true
          @help_window.index = 1
          @help_window.update
          @state_window.index = 0
          self.refresh
        end
        # 按下 C 键的情况下
        if Input.trigger?(Input::LEFT)
          $game_system.se_play($data_system.cursor_se)
          @state_window.visible = false
          @state_window.active = false
          @help_window.visible = true# if @show_help
          @help_window.index = 1
          @help_window.update
          self.refresh
        end
      
      end
    else
      @help_window.visible = false
      @state_window.visible = false
      @state_window.active = false
    end
  end
  def refresh
    self.contents.clear
    
    @state_window.contents.clear
    @character_window.contents.clear
    #@help_window.contents.clear
    return if @actor == nil
    @state_window.actor = @actor
    state_spacing = 0
    y_bias = 12
    #draw_actor_pic(@actor,220,0)
    #@character_window.draw_actor_pic(@actor,270,0)
  #  begin
     @character_window.draw_enemy_pic(@actor,360,160)
  #  rescue
  #  end
    #draw_actor_graphic(@actor, 40, 112)
    #draw_actor_name(@actor, 4, 0)
    @character_window.contents.font.size = 20
    @character_window.contents.font.color = Color.new(255,255,255,192)
#    @character_window.draw_shade(20, 28+y_bias, 120, 32, actor.name)
    @character_window.contents.font.color = system_color
    #@character_window.draw_actor_name(@actor, 20, 24+y_bias)
    @character_window.contents.draw_text(20, 28+y_bias, 120, 32, @actor.name)
    #draw_actor_class(@actor, 4 + 144, 0)
    #draw_actor_class(@actor, 20, 0)    
   # @character_window.contents.font.size = 18
   # @character_window.contents.font.color = Color.new(255,255,255,192)
    #@character_window.draw_shade(20, 4+y_bias, 128, 32,  "Lv."+@actor.level.to_s+" "+@actor.class_name.to_s, 0)
   # @character_window.contents.font.color = system_color
   # @character_window.contents.draw_text(20, 4+y_bias, 128, 32, "Lv."+@actor.level.to_s+" "+@actor.class_name.to_s, 0)
    #draw_actor_level(@actor, 96, 32)
    #draw_actor_level(@actor, 120, 0)
    #@character_window.contents.font.size = 16
    #@character_window.contents.font.color = normal_color
    #draw_actor_state(@actor, 96, 64)
    #draw_actor_hp(@actor, 96, 112, 172)
    #@character_window.contents.font.color = system_color
    #@character_window.contents.draw_text(144, 16+y_bias, 80, 32, "EXP")
    #@character_window.contents.draw_text(144, 32+y_bias, 80, 32, "NEXT")
    #@character_window.contents.font.color = normal_color
    #@character_window.contents.draw_text(144, 16+y_bias, 84, 32, @actor.exp_s, 2)
    #@character_window.contents.draw_text(144, 32+y_bias, 84, 32, @actor.next_rest_exp_s, 2)
    case @help_window.index
    when 0 ##属性/装备
      if @character_window.draw_actor_state(@actor, 60, 120+y_bias) > 0
        state_spacing = 12
      end
      #draw_actor_sp(@actor, 96, 144, 172)
      @character_window.carol3_draw_hp_bar(@actor, 70, 70+y_bias, 150, 12) 
      @character_window.carol3_draw_sp_bar(@actor, 70, 96+y_bias, 150, 12)
      @character_window.draw_actor_hp(@actor, 22, 60+y_bias, 172,true)
      @character_window.draw_actor_sp(@actor, 22, 86+y_bias, 172,true)
      @character_window.draw_actor_parameter(@actor, 32, 138+y_bias+state_spacing, 0)
      @character_window.draw_actor_parameter(@actor, 32, 138+y_bias+state_spacing+16, 1)
      @character_window.draw_actor_parameter(@actor, 32, 138+y_bias+state_spacing+32, 2)
      @character_window.draw_actor_parameter(@actor, 32, 142+y_bias+state_spacing+48, 7)
      @character_window.draw_actor_parameter(@actor, 32, 142+y_bias+state_spacing+64, 3)
      @character_window.draw_actor_parameter(@actor, 32, 142+y_bias+state_spacing+80, 4)
      @character_window.draw_actor_parameter(@actor, 32, 142+y_bias+state_spacing+96, 5)
      @character_window.draw_actor_parameter(@actor, 32, 142+y_bias+state_spacing+112,6)
      #draw_actor_parameter(@actor, 96, 192, 0)
      #draw_actor_parameter(@actor, 96, 224, 1)
      #draw_actor_parameter(@actor, 96, 256, 2)
      #draw_actor_parameter(@actor, 96, 304, 3)
      #draw_actor_parameter(@actor, 96, 336, 4)
      #draw_actor_parameter(@actor, 96, 368, 5)
      #draw_actor_parameter(@actor, 96, 400, 6)      
      #self.contents.font.color = system_color
      #self.contents.draw_text(320, 48, 80, 32, "EXP")
      #self.contents.draw_text(320, 80, 80, 32, "NEXT")
      #self.contents.font.color = normal_color
      #self.contents.draw_text(320 + 80, 48, 84, 32, @actor.exp_s, 2)
      #self.contents.draw_text(320 + 80, 80, 84, 32, @actor.next_rest_exp_s, 2)
     # @character_window.contents.font.color = system_color
     # self.contents.draw_text(200, 140, 96, 32, "装备")
     # @character_window.draw_item_name($data_weapons[@actor.weapon_id], 200, 180)
     
     # @character_window.draw_item_name($data_armors[@actor.armor1_id], 200, 210)
     # @character_window.draw_item_name($data_armors[@actor.armor2_id], 200, 240)
     # @character_window.draw_item_name($data_armors[@actor.armor3_id], 200, 270)
     # @character_window.draw_item_name($data_armors[@actor.armor4_id], 200, 300)
     # @character_window.draw_item_name($data_armors[@actor.armor5_id], 200, 330)
     # @character_window.draw_item_name($data_armors[@actor.armor6_id], 200, 360)
    #####################################
    when 1 ##状态/其它
      #p @actor.id.to_s
      @character_window.contents.font.size = 16
      @character_window.contents.font.color = system_color
      @character_window.draw_actor_critical_rate(@actor,32,62+y_bias)
      @character_window.draw_actor_power_bonus(@actor,32,82+y_bias)
     # @character_window.draw_actor_attack_element(@actor,32,102+y_bias)
      @character_window.draw_race(@actor,14,152+y_bias)
      @character_window.draw_actor_element_radar_graph(@actor, 14, 170+y_bias)
      @character_window.contents.font.color = normal_color
      @character_window.contents.draw_text(10, 48+y_bias, 224, 32, "-----------------------------------------------------------")
      @character_window.contents.draw_text(10, 136+y_bias, 224, 32, "-----------------------------------------------------------")
      
      @character_window.contents.font.size = 18
      @character_window.contents.font.color = system_color
      @character_window.contents.draw_text(20, 152+y_bias, 224, 32,"抵抗")
      @character_window.contents.draw_text(20+180, 152+y_bias, 224, 32,"弱点")
      @character_window.contents.font.size = 16
      @state_window.refresh

    

      end
  end
  def dispose
    chat(nil,"nil",nil,nil)
    @state_window.dispose
    @help_window.dispose
    @character_window.dispose
    @bg_sprite.dispose
    #@enemy_pic.dispose unless @enemy_pic.nil?
    super
  end
end






#==============================================================================
# ■ Window_Command
#------------------------------------------------------------------------------
# 　一般的命令选择行窗口。
#==============================================================================

class Window_Enemy_Command_Status < Window_Selectable
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     width    : 窗口的宽
  #     commands : 命令字符串序列
  #--------------------------------------------------------------------------
  def initialize
    @no_cursor_arrow = true
    # 由命令的个数计算出窗口的高
    super(200,-8,300,64)
    @item_max = 2
    @commands = ["属性","状态"]
    @align  = 1
    @column_max = @item_max
    @row_spacing=32
    self.contents = Bitmap.new(width - 32, height - 32)
    self.contents.font.color = normal_color
    self.contents.font.size = 19
    self.index = 0
    refresh
  end
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear
    for i in 0...@item_max
      draw_item(i)
    end

    
  end
  #--------------------------------------------------------------------------
  # ● 描绘项目
  #     index : 项目编号
  #     color : 文字色
  #--------------------------------------------------------------------------
  def draw_item(index)
    self.contents.draw_text((self.width-32)/@column_max*index,4,(self.width-32)/@column_max,16,@commands[index],@align)
  end
  #--------------------------------------------------------------------------
  # ● 项目无效化
  #     index : 项目编号
  #--------------------------------------------------------------------------
  def disable_item(index)
    draw_item(index, disabled_color)
  end
  #--------------------------------------------------------------------------
  # ● 光标宽度
  #--------------------------------------------------------------------------
  def cursor_width
    return (self.width-32) / @column_max
  end
  #--------------------------------------------------------------------------
  # ● 更新光标举行
  #--------------------------------------------------------------------------
  def update_cursor_rect
    # 光标位置不满 0 的情况下
    if @index < 0
      self.cursor_rect.empty
      @arrow_left.visible = false unless @arrow_left.nil?
      @arrow_right.visible = false unless @arrow_right.nil?
      return
    end
    # 获取当前的行
    row = @index / @column_max
    # 当前行被显示开头行前面的情况下
    if row < self.top_row
      # 从当前行向开头行滚动
      self.top_row = row
    end
    # 当前行被显示末尾行之后的情况下
    if row > self.top_row + (self.page_row_max - 1)
      # 从当前行向末尾滚动
      self.top_row = row - (self.page_row_max - 1)
    end
    # 计算光标的宽
    # 计算光标坐标
    x = @index % @column_max * (cursor_width)
    y = @index / @column_max * @row_spacing - self.oy
    # 更新国标矩形
    self.cursor_rect.set(x, y, cursor_width, @row_spacing)
    if self.active and (not @no_cursor_arrow == true)
      if @arrow_left.nil? or @arrow_right.nil?
        @arrow_left = Sprite.new
        @arrow_left.visible = false
        @arrow_right = Sprite.new
        @arrow_right.visible = false 
        refresh_cursor_arrow
        update_cursor_arrow(x,y)
      else
        update_cursor_arrow(x,y)
      end
    end
  end

end