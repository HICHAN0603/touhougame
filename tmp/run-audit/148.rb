#==============================================================================
# ■ Sprite_Battler
#==============================================================================
class Sprite_Battler < RPG::Sprite 
  HOVER_CYCLE_STEP = 60  #一次漂浮效果的间隔
  $hover_unit_list = [9999] #会漂浮的敌人ID列表
  
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #    添加跳跃记录
  #--------------------------------------------------------------------------
  alias shadow_initialize_zunk20100318 initialize
  def initialize(viewport, battler = nil)
    srand()
    shadow_initialize_zunk20100318(viewport, battler)
    @hover_step = 0 # rand(HOVER_CYCLE_STEP+1)
    @hover_y = 0
  end
  #--------------------------------------------------------------------------
  # ● 刷新画面
  #    增添跳跃功能
  #--------------------------------------------------------------------------
  alias shadow_update_zunk20100318 update
  def update
    shadow_update_zunk20100318    
    unless @battler.nil?
      unless $game_temp.freeze_flag and @battler != $scene.time_stop_battler
        if $hover_unit_list.include?(@battler.id) and @battler.is_a?(Game_Enemy)
          hover_flag = true
          ###命令回合不播放状态
          unless $game_temp.battle_main_phase
            if !$scene.actor_command_window.active or $game_temp.freeze_flag
              hover_flag = false
            end
          end
          if @battler.dead?
            hover_flag = false
          end
          if !hover_flag
            @hover_step = 0
          else
            if @hover_step * 10 % HOVER_CYCLE_STEP == 0
              case (@hover_step * 10 / HOVER_CYCLE_STEP)
              when 9..10
                @hover_y -= 2
              when 6..8
                @hover_y -= 1
              when 3..5
                @hover_y += 1
              when 2
                @hover_y += 2
              when 1
                @hover_y = 0 #@battler.screen_y
              end
            end
            @hover_step += 1
            if @hover_step > HOVER_CYCLE_STEP      
               @hover_step = 0
            end
          end
        end
      end
    end
  end
end