#请放在人物状态装备脚本之后

#==============================================================================
# ■ Scene_Status
#------------------------------------------------------------------------------
# 　处理状态画面的类。
#==============================================================================

class Scene_Status
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     actor_index : 角色索引
  #--------------------------------------------------------------------------
  def initialize(actor_index = 0, equip_index = 0, command_flag = true)
    @actor_index = actor_index
    @equip_index = equip_index
    @command_flag = command_flag
  end
  #--------------------------------------------------------------------------
  # ● 主处理
  #--------------------------------------------------------------------------
  def main
    
    mapsprite_tempcopy = Spriteset_Map.new
    # 获取角色
    @actor = $game_party.actors[@actor_index]
    # 生成状态窗口
    @status_window = Window_Status.new(@actor)
    @status_window.z = 5000
    @status_window.opacity = 0# 边框透明度（0为完全透明）
    @status_window.back_opacity = 0 
    @command_window = Window_StatusCommand.new
    @command_window.z = @status_window.z+4
    @command_window.opacity = 240
    @command_window.visible = @command_flag
    @command_window.active = @command_flag
    @status_window.active = !@command_flag
        
    @message_window = Window_Message.new #信息窗口
    $game_system.message_position = 2
    TouhouMenuLayers.sync_status_layers(@status_window)
    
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
      # 如果画面被切换的话就中断循环
      if $scene != self
        break
      end
    end
    # 准备过渡
    Graphics.freeze
    
    $game_system.message_position = 0
    # 释放窗口
    @status_window.dispose
    @command_window.dispose        
    @message_window.dispose
    
    mapsprite_tempcopy.dispose
  end
  

  #--------------------------------------------------------------------------
  # ● 刷新画面
  #--------------------------------------------------------------------------
  def update
    unless @command_window.active
      @message_window.update
      if $game_temp.message_window_showing
         return
       end      
      # 按下 B 键的情况下
      if Input.trigger?(Input::B) and @status_window.phase==0#@status_window.state_window.active
        # 演奏取消 SE
        $game_system.se_play($data_system.cancel_se)
        # 切换到别的状态画面
        @status_window.active = false
        @command_window.active = true
        @command_window.visible = true
        return
      end
      # 按下 R 键的情况下
      if Input.trigger?(Input::R)
        # 演奏光标 SE
        $game_system.se_play($data_system.cursor_se)
        # 移至下一位角色
        @actor_index += 1
        @actor_index %= $game_party.actors.size
        # 切换到别的状态画面
        $scene = Scene_Status.new(@actor_index,@equip_index,false)
        return
      end
      # 按下 L 键的情况下
      if Input.trigger?(Input::L)
        # 演奏光标 SE
        $game_system.se_play($data_system.cursor_se)
        # 移至上一位角色
        @actor_index += $game_party.actors.size - 1
        @actor_index %= $game_party.actors.size
        # 切换到别的状态画面
        $scene = Scene_Status.new(@actor_index,@equip_index,false)
        return
      end
      @status_window.update
    else
      @command_window.update
      @status_window.update
      # 按下 B 键的情况下
      if Input.trigger?(Input::B)
        # 全局称号检测 - 装备组合
        #TitleRewardUtils.checkEquip
        # 全局称号检测 - 属性
        #TitleRewardUtils.checkActorAttribute("str", 3000, 203)
        #TitleRewardUtils.checkActorAttribute("dex", 3000, 204)
        #TitleRewardUtils.checkActorAttribute("agi", 2000, 205)
        #TitleRewardUtils.checkActorAttribute("int", 3000, 206)
        #TitleRewardUtils.checkActorAttribute("maxhp", 25000, 221)
        #TitleRewardUtils.checkActorAttribute("maxsp", 20000, 222)
        
        #不可能称号 - 任意基础属性达到9999
    #    TitleRewardUtils.checkActorAttributes(9999, 999)
        
        # 演奏取消 SE
        $game_system.se_play($data_system.cancel_se)
        # 切换到菜单画面
        #$scene = Scene_Menu.new(3)
        $scene = Scene_Menu.new(0) #####适应选人界面
        return
      end    
    
        # 按下 C 键的情况下
        if Input.trigger?(Input::C)
          $game_system.se_play($data_system.decision_se)
          case @command_window.index
          when 0
            $scene = Scene_Equip.new(@actor_index, @equip_index)
             return
          when 1
            @status_window.active = true
            @command_window.active = false
            @command_window.visible = false
            @status_window.refresh
            return
          end
        end
        
      # 按下 R 键的情况下
      if Input.trigger?(Input::R)
        # 演奏光标 SE
        $game_system.se_play($data_system.cursor_se)
        # 移至下一位角色
        @actor_index += 1
        @actor_index %= $game_party.actors.size
        # 切换到别的状态画面
        $scene = Scene_Status.new(@actor_index,@equip_index,true)
        return
      end
      # 按下 L 键的情况下
      if Input.trigger?(Input::L)
        # 演奏光标 SE
        $game_system.se_play($data_system.cursor_se)
        # 移至上一位角色
        @actor_index += $game_party.actors.size - 1
        @actor_index %= $game_party.actors.size
        # 切换到别的状态画面
        $scene = Scene_Status.new(@actor_index,@equip_index,true)
        return
      end

        
      end
  end
end


#==============================================================================
# ■ Window_StatusCommand
#==============================================================================

class Window_StatusCommand < Window_Selectable
  attr_accessor :commands
  #--------------------------------------------------------------------------
  # ● 初始化，生成commands窗口
  #--------------------------------------------------------------------------
  def initialize
    super(640-200, 480-100, 200, 100)
    @commands = []
    #————————生成commands窗口
    @commands.push("整理装备")
    @commands.push("查看状态")
    @item_max = @commands.size
    self.contents = Bitmap.new(width - 32, @item_max * 32)
    refresh
    self.index = 0
  end
  #--------------------------------------------------------------------------
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear
    for i in 0...@item_max
      draw_item(i, normal_color)
    end
  end
  #--------------------------------------------------------------------------
  #--------------------------------------------------------------------------
  def draw_item(index, color)
    self.contents.font.color = color
    y = index * 32
    self.contents.draw_text(4, y, 160, 32, @commands[index],1)
  end
  #--------------------------------------------------------------------------
  # 只描绘原文字
  #--------------------------------------------------------------------------
  def update_help
    @help_window.set_text(@commands[self.index])
  end
end