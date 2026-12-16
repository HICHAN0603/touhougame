#==============================================================================
# ■ Window_Element_Panel
#------------------------------------------------------------------------------
#==============================================================================
class Window_Element_Panel < Window_Base
  attr_accessor :actor
  attr_accessor :stats_panel
  attr_accessor :detected
  #--------------------------------------------------------------------------
  # ● 初始化窗口
  #--------------------------------------------------------------------------
  def initialize(x,y,viewport)
    super(x,y,212,212,viewport)
    self.contents = Bitmap.new(width-32, height-32)
    @bg_bitmap = RPG::Cache.kamon("element_panel")
    @bg_no_bitmap = RPG::Cache.kamon("element_no")
    @actor = nil
    @current_actor = nil
    @detected = false
    refresh
    self.visible = false
  end
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear
    self.contents.blt(0,0,@bg_bitmap,@bg_bitmap.rect)
    if @detected
      unless @actor.nil?
#        p @actor.id.to_s
        #self.contents.fill_rect(self.contents.rect,Color.new(0,0,0))
        draw_actor_element_radar_graph_small(@actor, -5, 9)#雷达图
      end
    else
      self.contents.blt(0,0,@bg_no_bitmap,@bg_no_bitmap.rect)
    end
    @current_actor = @actor
    unless @stats_panel.nil?
      @stats_panel.phase = 0
      @stats_panel.actor = @current_actor if @stats_panel.actor != @current_actor
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 雷达图描绘
  #--------------------------------------------------------------------------
  def draw_actor_element_radar_graph_small(actor, x, y)
    radius = 32
    cx = x + radius + FONT_SIZE + 48
    cy = y + radius + FONT_SIZE + 32
    #self.contents.font.color = system_color
    #self.contents.draw_text(x, y, 104, 32, WORD_ELEMENT_GUARD)
    for loop_i in 0..NUMBER_OF_ELEMENTS
    if loop_i == 0
    
    else
    @pre_x = @now_x
    @pre_y = @now_y
    @pre_ex = @now_ex
    @pre_ey = @now_ey
    @color1 = @color2
    end
    if loop_i == NUMBER_OF_ELEMENTS
    eo = ELEMENT_ORDER[0]
    else
    eo = ELEMENT_ORDER[loop_i]
    end
    er = actor.element_rate(eo)
    estr = $data_system.elements[eo]
    @color2 = er < 0 ? GRAPH_LINE_COLOR_MINUS : er > 100 ? GRAPH_LINE_COLOR_PLUS : GRAPH_LINE_COLOR
    if er <0 
      then xsh=true
    else xsh=false
    end
    er = er.abs
    th = Math::PI * (0.5 - 2.0 * loop_i / NUMBER_OF_ELEMENTS)
    @now_x = cx + (radius * Math.cos(th)).floor
    @now_y = cy - (radius * Math.sin(th)).floor
    @now_wx = cx + ((radius+FONT_SIZE*2/2) * Math.cos(th)).floor - FONT_SIZE
    @now_wy = cy - ((radius+FONT_SIZE*1/2) * Math.sin(th)).floor - FONT_SIZE/2
    @now_vx = cx + ((radius+FONT_SIZE*6/2) * Math.cos(th)).floor - FONT_SIZE
    @now_vy = cy - ((radius+FONT_SIZE*3/2) * Math.sin(th)).floor - FONT_SIZE/2
    @now_ex = cx + (er*radius/100 * Math.cos(th)).floor
    @now_ey = cy - (er*radius/100 * Math.sin(th)).floor
    if loop_i == 0
    @pre_x = @now_x
    @pre_y = @now_y
    @pre_ex = @now_ex
    @pre_ey = @now_ey
    @color1 = @color2
    else
    
    end
    next if loop_i == 0
    self.contents.draw_line(cx+1,cy+1, @now_x+1,@now_y+1, GRAPH_SCALINE_COLOR_SHADOW)
    self.contents.draw_line(@pre_x+1,@pre_y+1, @now_x+1,@now_y+1, GRAPH_SCALINE_COLOR_SHADOW)
    self.contents.draw_line(cx,cy, @now_x,@now_y, GRAPH_SCALINE_COLOR)
    self.contents.draw_line(@pre_x,@pre_y, @now_x,@now_y, GRAPH_SCALINE_COLOR)
    self.contents.draw_line(@pre_ex,@pre_ey, @now_ex,@now_ey, @color1, 2, @color2)
    self.contents.font.size = FONT_SIZE
    if xsh == true 
      then self.contents.font.color = Color.new(100,255,128,128)
      sdd="-"
    else self.contents.font.color = Color.new(255,255,255)
      sdd=""
    end
    self.contents.draw_text(@now_wx,@now_wy, FONT_SIZE*2, FONT_SIZE, estr, 1)
    #self.contents.font.color = normal_color
    #self.contents.draw_text(@now_vx,@now_vy, FONT_SIZE*2, FONT_SIZE, sdd+er.to_s + "%", 2)
    end
    end
    #_----------------------------------------------
  
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def update
    super
    if self.y >240
      self.y -= 10
    end
    
    if @current_actor != @actor
      if @actor.nil?
        self.contents.clear
        self.contents.blt(0,0,@bg_bitmap,@bg_bitmap.rect)
        @current_actor = nil
        unless @stats_panel.nil?
          @stats_panel.actor = @current_actor if @stats_panel.actor != @current_actor
        end
        return
      else
        refresh
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def clear_effect
    self.contents.clear
    self.contents.blt(0,0,@bg_bitmap,@bg_bitmap.rect)
    @actor = nil
    @current_actor = nil
    super
  end
  
end # of Window_Element_Panel




#==============================================================================
# ■ Window_Stats_Panel
#------------------------------------------------------------------------------
#==============================================================================

class Window_Stats_Panel < Window_Base
  attr_accessor :actor
  attr_accessor :phase
  attr_accessor :action_turn
  attr_accessor :total_damage
  #--------------------------------------------------------------------------
  # ● 初始化窗口
  #--------------------------------------------------------------------------
  def initialize(x,y,viewport)
    super(x,y,171+32,64+32,viewport)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.contents.font.size = 14
    self.contents.font.color = Color.new(255,255,255)
    @bg_bitmap = RPG::Cache.kamon("stats_panel")
    @actor = nil
    @current_actor = nil
    @action_turn = 0
    @current_action_turn = 0
    @total_damage = 0
    @phase = 0
    
    refresh
    self.visible = false
  end
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear
    self.contents.blt(0,0,@bg_bitmap,@bg_bitmap.rect)
    case @phase
    when 0 ##最近伤害
      unless @actor.nil?
        x = 24+6
        y = 12
       spr = $scene.get_battler_sprite(actor)
       damage = spr._combo_damage.to_i
       if damage >= 1000000
         damage = (damage).to_abbr
       else
         damage = (damage).to_s
       end
       text = "——最近受到伤害——"
       self.contents.draw_text(x,y,171-48,16,text,1)
       text = damage+" HP"
       self.contents.draw_text(x,y+12,171-48,16,text,1)
       #if spr._combo_sp_damage.to_i != 0
         text = spr._combo_sp_damage.to_i.to_s+" SP"
         self.contents.draw_text(x,y+24,171-48,16,text,1)
       #end
      end
      @current_actor = @actor
    when 1 #技能伤害总计
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def update
    super
    if self.y >405
      self.y -= 10
    end
    case @phase
    when 0 #最近伤害
      if @current_actor != @actor
        if @actor.nil?
          self.contents.clear
          self.contents.blt(0,0,@bg_bitmap,@bg_bitmap.rect)
          @current_actor = nil
          return
        else
          refresh
        end
      end
    when 1 #技能伤害总计
    end
  end
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def clear_effect
    self.contents.clear
    self.contents.blt(0,0,@bg_bitmap,@bg_bitmap.rect)
    @actor = nil
    @current_actor = nil
    @action_turn = 0
    @current_action_turn = 0
    @total_damage = 0
    @phase = 0
    super
  end
  
end # of Window_Stats_Panel