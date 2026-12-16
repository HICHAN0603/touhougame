# ▼▲▼ XRXS65A. CP制御ターンシステム「シンセ?ゲージ」 ▼▲▼ built201202
# by 桜雅 在土



$测试加速 = 40
$戰鬥加速 = 40



#==============================================================================
# □ カスタマイズポイント
#==============================================================================
class XRXS65A
  #--------------------------------------------------------------------------
  # 「シンセ?ゲージ」
  #--------------------------------------------------------------------------
  SKIN = "atb_gauge"  # スキン
  #X    =  2         # X 座標
  #Y    =  430         # Y 座標
  X = 40#0
  Y = 0#-10
  #Z    =  1600      # Z 座標
  Z = 20
  CHA = true   #是否使用行走图来代替战斗图，建议使用默认RTP的人使用，否则需要给每个怪物配套与战斗图同名的行走图，色调将根据战斗图色调自动变更
  N=0.5#隔几帧才刷新，这个数越大可以加快效率，但是图标的移动会看起来“一跳一跳”，不推荐大于10。
end
#==============================================================================
# --- CP メーターをまとめて管理するクラス、表示関係はすべてココ --- [再定義]
#==============================================================================
class CP_Meters
  attr_accessor :icon_set
  #--------------------------------------------------------------------------
  # ○ オブジェクト初期化
  #--------------------------------------------------------------------------
  def initialize
    @base = Sprite.new
    @base.bitmap = RPG::Cache.windowskin(XRXS65A::SKIN).dup
    @base.x = XRXS65A::X
    @base.y = XRXS65A::Y+10
    @base.z = XRXS65A::Z
    @width  = @base.bitmap.width
    @height = @base.bitmap.height    
    
    # シンセゲージの生成
    @kk = Sprite.new
    #@kk.bitmap = RPG::Cache.windowskin("456").dup
    @kk.bitmap = RPG::Cache.windowskin("atb_end").dup
    @kk.x = XRXS65A::X + @width - 6
    @kk.y = XRXS65A::Y+6
    @kk.z = XRXS65A::Z+1
    
    @gauge_back = Sprite.new
    @gauge_back = Sprite.new
    @gauge_back.bitmap = RPG::Cache.windowskin("atb_gauge_background").dup
    @gauge_back.x = XRXS65A::X-24
    @gauge_back.y = XRXS65A::Y+10
    @gauge_back.z = XRXS65A::Z-1
    
    @icon_set = []
    refresh
  end
  #--------------------------------------------------------------------------
  # ○ リフレッシュ
  #--------------------------------------------------------------------------
  def refresh(enemy=nil,force=false)
    if Graphics.frame_count % XRXS65A::N  == 0 or force==true
    # 生成すべきバトラーの取得
    need_initializes = []
    for battler in $game_party.actors + $game_troop.enemies
      exist = false
      for set in @icon_set
        exist |= (set[1] == battler)
      end
      need_initializes.push(battler) unless exist
    end
    for battler in need_initializes
      iconname = nil
      if battler.is_a?(Game_Actor)
        en = $data_actors[battler.id]
      else
        en = $data_enemies[battler.id]
      end
      sprite = Sprite.new
      
      if XRXS65A::CHA==true
        unless en.battler_name == ""
          begin
            bitmap = RPG::Cache.character(en.battler_name, en.battler_hue).dup
          rescue
            bitmap = RPG::Cache.character(en.character_name, en.character_hue).dup
          end
        else
          begin
            if en.is_a?(RPG::Actor)
              bitmap = RPG::Cache.character(en.character_name, en.character_hue).dup
            else
              bitmap = RPG::Cache.character(en.name, en.battler_hue).dup
            end
          rescue
            bitmap = RPG::Cache.character("", en.battler_hue).dup
          end
        end
      cw=bitmap.width/4
      ch=bitmap.height/4
      src_rect = Rect.new(0, 0, cw, ch)
      sprite.y = 32+XRXS65A::Y
      sprite.z = XRXS65A::Z+1
      sprite.bitmap = Bitmap.new(cw, ch) 
      sprite.bitmap.blt(0, 0, bitmap, src_rect)
      sprite.oy=ch/2
      sprite.ox=cw/2-25
      else  
      sprite.bitmap = RPG::Cache.battler(en.battler_name, en.battler_hue).dup
      sprite.y = 0+XRXS65A::Y 
      sprite.z = XRXS65A::Z+1
      sprite.zoom_x = 64.0/sprite.bitmap.height
      sprite.zoom_y = 64.0/sprite.bitmap.height 
      end

      
     # item=[sprite,name]
      
      @icon_set.push([sprite, battler])
    end
    # 更新
    for set in @icon_set
      next if set[1].action_recorded ###|-状态触发行动
      next if set[1].counter_flag == true ### 反击效果
      
    set[0].color = Color.new(0,0,0,0)  
    set[0].visible = true if set[0].visible ==false  
    ###角色是自机但是在战场以外的时候
    if set[1].is_a?(Game_Actor)
      unless $game_party.actors.include?(set[1])
        set[0].visible =false  
      end
    end
    ###
    if set[1].rtp>0
      set[0].color = Color.new(0,255,255,128)
      set[0].x = XRXS65A::X + @width * [[set[1].rt,0].max,set[1].rtp].min / set[1].rtp - 12
      set[0].visible = false if set[1].dead? or !set[1].exist?
    elsif set[1].guarding?
      set[0].color = Color.new(255,255,0,128)
      set[0].x = XRXS65A::X + @width * [[set[1].atp,0].max,100].min / 100 - 12
      set[0].visible = false if set[1].dead? or !set[1].exist?
    else 
      set[0].x = XRXS65A::X + @width * [[set[1].atp,0].max,100].min  / 100 - 12
      set[0].visible = false if set[1].dead? or !set[1].exist?
    end
    if set[1].atp>=100 and set[1].rtp==0
      set[0].color = Color.new(255,255,255,128)
    elsif set[1]==enemy 
      set[0].color = Color.new(255,0,0,128)
    end
    end
    end

  end
  #----------敌人变身时的处理
  def change(enemy)
  for set in @icon_set
     if  set[1] == enemy
       if enemy.is_a?(Game_Actor)
       en = $data_actors[enemy.id]
       else
       en = $data_enemies[enemy.id]
     end
       if XRXS65A::CHA==true
        unless en.battler_name == ""
          begin
            bitmap = RPG::Cache.character(en.battler_name, en.battler_hue).dup
          rescue
            bitmap = RPG::Cache.character(en.character_name, en.character_hue).dup
          end
        else
          begin
            if en.is_a?(RPG::Actor)
              bitmap = RPG::Cache.character(en.character_name, en.character_hue).dup
            else
              bitmap = RPG::Cache.character(en.name, en.battler_hue).dup
            end
          rescue
            bitmap = RPG::Cache.character("", en.battler_hue).dup
          end
        end
        cw=bitmap.width/4
        ch=bitmap.height/4
        src_rect = Rect.new(0, 0, cw, ch)
        set[0].bitmap.dispose
        set[0].bitmap = Bitmap.new(cw, ch) 
        set[0].bitmap.blt(0, 0, bitmap, src_rect)
        set[0].oy=ch/2
        set[0].ox=cw/2-25
        set[0].y = 32+XRXS65A::Y
        set[0].z = XRXS65A::Z+1  
       else  
       set[0].bitmap = RPG::Cache.battler(en.battler_name, en.battler_hue).dup
       set[0].y = 0+XRXS65A::Y
       set[0].z = XRXS65A::Z+1
       set[0].zoom_x = 64.0/set[0].bitmap.height
       set[0].zoom_y = 64.0/set[0].bitmap.height 
       end
     end  
   end
end   
   
  #--------------------------------------------------------------------------
  # ○ 寻找battler_sprite
  #--------------------------------------------------------------------------
  def battler_sprite(battler)
    for set in @icon_set
       if  set[1] == battler
         return set[0]
       end
    end
  end
  #--------------------------------------------------------------------------
  # ○ 可視状態
  #--------------------------------------------------------------------------
  def visible=(b)
    @base.visible = b
    @icon_set.each{|set| set[0].visible = b }
  end
  #--------------------------------------------------------------------------
  # ○ 解放
  #--------------------------------------------------------------------------
  def dispose
    @base.dispose
    @kk.dispose
    @gauge_back.dispose
    @icon_set.each{|set| set[0].dispose }
  end
end


#==============================================================================
#其它的重定义部分
#==============================================================================
#战斗中敌人变身追加change过程
class Interpreter
def command_336
    # 获取敌人
    enemy = $game_troop.enemies[@parameters[0]]
    # 变身处理
    if enemy != nil
      enemy.transform(@parameters[1])
    end
    $scene.cp_meters.change(enemy)#新增，调用change #zzzzzzzzzzzzzzzzzzzzzzzzzzzzz
    # 继续
    return true
  end
end
#==============================================================================
#RTAB追加变数,重定义
#==============================================================================
class Scene_Battle
    attr_accessor :cp_meters ###
    attr_reader :spriteset_map
    attr_accessor :subscene
    COLOR_RED = Color.new(224,0,0,128) ####
#--------------------------------------------------------------------------
# ○ 重新定义main过程，追加CP条的生成，包括“RTAB连击数-计算部分”里对此部分的追加定义，如果脱离“RTAB连击数-计算部分”，请删除标记了"#$$$$$$$$$$"的三个语句
#--------------------------------------------------------------------------
#--------------------------------------------------------------------------
  # ● メイン処理
  #--------------------------------------------------------------------------
  def main
    # 戦闘用の各種一時データを初期化 
    if $DEBUG == true
       Graphics.frame_rate = $测试加速
    else
       Graphics.frame_rate = $戰鬥加速
    end#特别说明，这行就是RTAB战斗时加速的原因
    $game_party.apply_formation_states_in_battle
    $game_temp.in_battle = true
    $game_temp.battle_turn = 0
    $game_temp.battle_event_flags.clear
    $game_temp.battle_abort = false
    $game_temp.battle_main_phase = false
    $game_temp.battleback_name = $game_map.battleback_name
    $game_temp.forcing_battler = nil
    # バトルイベント用インタプリタを初期化
    $game_system.battle_interpreter.setup(nil, 0)
    # トループを準備
    @troop_id = $game_temp.battle_troop_id
    $game_troop.setup(@troop_id)
    atb_setup
    # アクターコマンドウィンドウを作成
#==============================================================================
#RTAB观光游第三站，战斗菜单增加逃跑选项
#==============================================================================    
    s1 = $data_system.words.attack
    s2 = $data_system.words.skill
    s3 = $data_system.words.guard
    s4 = $data_system.words.item
    
    s5 = "逃跑"
#    @actor_command_window = Window_Battle_Command.new(160, [s1, s2, s3, s4,s6,s5]) 
    @actor_command_window = Window_Command.new(160, [s1, s2, s3, s4,s5])
#   @actor_command_window.y = 160
    #@actor_command_window.y = 104
    @actor_command_window.y =96#200
    @actor_command_window.z = 500
    @actor_command_window.back_opacity = 192
    @actor_command_window.active = false
    @actor_command_window.visible = false
#==============================================================================    
    # その他のウィンドウを作成
#------------------------------------------------------------------------------
#RTAB观光游第一站，去除“战斗/逃跑”选项部分    
#    @party_command_window = Window_PartyCommand.new
#------------------------------------------------------------------------------    
#    @help_window = Window_Help_Battle.new
    @help_window = Window_Help.new  ##戰鬥上方小窗口
    @help_window.z = 510
    @help_window.back_opacity = 192
    @help_window.visible = false
  #  @window_element = Window_Element_Panel.new(625,-16,190,180)
  #    @window_element.z = -100
   
    @status_window = Window_BattleStatus.new
   # @assist_window = Window_AssistStatus.new ###########3
    #@status_window.z = 510
    @message_window = Window_Message.new
    #@message_window.z = 1520
    @cp_meters = CP_Meters.new#zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz
    @combohit_window = Window_ComboHit.new#$$$$$$$$$$$$$$$$$$$$$$$$$
    # スプライトセットを作成
    @spriteset = Spriteset_Battle.new
    # ウェイトカウントを初期化
    @wait_count = 0
    # トランジション実行
#    if $data_system.battle_transition == ""
#      Graphics.transition(20)
#    else
#      Graphics.transition(40, "Graphics/Transitions/" +
#        $data_system.battle_transition)
#      end
      # One-second bloom and horizontal streak wipe, before ATB starts.
    XuanYuanBattleTransition.play 
  #  if $game_settings.doublespeed_battle
  #    Graphics.frame_rate = NORMAL_FRAME_RATE*2
  #  end    
#    preload # 预载数据  
    # プレバトルフェーズ開始
   # Talent.天赋战斗开始初始化
    start_phase1
    $game_party.apply_formation_states_in_battle
    @subscene = nil ##内嵌外部场景
    # メインループ
    loop do
      # ゲーム画面を更新
      Graphics.update
      # 入力情報を更新
      Input.update
   #   Screen.check_input
      # フレーム更新
      update
      # 画面が切り替わったらループを中断
      if $scene != self
        break
      end
    end
  #  if $game_settings.doublespeed_battle
  #    Graphics.frame_rate = NORMAL_FRAME_RATE
   # end 
   # Talent.天赋战斗解除处理
    # マップをリフレッシュ
    $game_map.refresh
    # トランジション準備
    Graphics.freeze
    # ウィンドウを解放
    @actor_command_window.dispose
    @cp_meters.dispose#zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz
    # ウィンドウを解放
    @combohit_window.dispose#$$$$$$$$$$$$$$$$$$$$$$$$$
    # コンボクリア
    $game_party.actors.each {|actor| actor.combohit_clear}#$$$$$$$$$$$$$$$$$$$$$$$$$
#------------------------------------------------------------------------------
#RTAB观光游第一站，去除“战斗/逃跑”选项部分    
#    @party_command_window.dispose
#------------------------------------------------------------------------------    
    @help_window.dispose
#    @assist_window.dispose
    @status_window.dispose
    @message_window.dispose
    if @skill_window != nil
      @skill_window.dispose
    end
    if @item_window != nil
      @item_window.dispose
    end
    if @result_window != nil
      @result_window.dispose
    end
    # スプライトセットを解放
    @spriteset.dispose
    unless @spriteset_map.nil?
      @spriteset_map.dispose 
      UI.ui_map_end
      UI.ui_map_dispose
    end
    # タイトル画面に切り替え中の場合
    if $scene.is_a?(Scene_Title)
      # 画面をフェードアウト
      Graphics.transition
      Graphics.freeze
    end
    # 戦闘テストからゲームオーバー画面以外に切り替え中の場合
    if $BTEST and not $scene.is_a?(Scene_Gameover)
      $scene = nil
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 设置背景地图
  #--------------------------------------------------------------------------
 def set_back_map(map_id,z_base = -5000)
    if $EXTRA_MODE != "0"
      case map_id
        when 447
          $game_map.battleback_name = "神话幻想"
          $game_temp.battleback_name = "神话幻想"
          #return
      end
    end
#    UI.ui_map_init(map_id)
    #@spriteset_map = Spriteset_UI.new(0,0,false,z_base)
    #end
  end
  
  #--------------------------------------------------------------------------
  # ● フレーム更新
  #--------------------------------------------------------------------------
  def update
    @skill_name_window.update if @skill_name_window
    unless @subscene.nil?
      Graphics.freeze
      return_set = @subscene.main
      return_scene=return_set[0]
      return_transition=return_set[1]
      unless return_transition.nil?
        Graphics.full_transition(return_transition[0],return_transition[1])
      else
        Graphics.full_transition
      end
      @subscene=return_scene
      return
    end
    #  # フレーム更新
    @combohit_window.update
    $game_party.actors.each {|actor| actor.combohit_update}
    $game_troop.enemies.each{|enemy| enemy.combohit_update}
    # バトルイベント実行中の場合
    update_common_events
    if $game_system.battle_interpreter.running?
      if @command.size > 0
        @command_a = false
        @command = []
        command_delete
      end
      @status_window.at_refresh
      # インタプリタを更新
      $game_system.battle_interpreter.update
      # アクションを強制されているバトラーが存在しない場合
      if $game_temp.forcing_battler == nil
        # バトルイベントの実行が終わった場合
        unless $game_system.battle_interpreter.running?
          # バトルイベントのセットアップを再実行
          @status_window.refresh
          setup_battle_event
        end
      end
    end
    # システム (タイマー)、画面を更新
    $game_system.update
    $game_screen.update
    # タイマーが 0 になった場合
   # if $game_system.timer_working and $game_system.timer == 0
      # バトル中断
    #  $game_temp.battle_abort = true
   # end
    # ウィンドウを更新
    @help_window.update
  #  @window_element.update
#    @party_command_window.update
    @actor_command_window.update
#    @assist_window.update
    @status_window.update
    @message_window.update
    # スプライトセットを更新
    @spriteset.update
    unless @spriteset_map.nil?
      # 按照地图、实例、主角的顺序刷新
      # (本更新顺序不会在的满足事件的执行条件下成为给予角色瞬间移动
      #  的机会的重要因素)
      $game_map.update
      $game_system.map_interpreter.update
      # 刷新活动块
      @spriteset_map.update
    end
    
    # トランジション処理中の場合
    if $game_temp.transition_processing
      # トランジション処理中フラグをクリア
      $game_temp.transition_processing = false
      # トランジション実行
      if $game_temp.transition_name == ""
        Graphics.transition(20)
      else
        Graphics.transition(40, "Graphics/Transitions/" +
          $game_temp.transition_name)
      end
    end
    # メッセージウィンドウ表示中の場合
    if $game_temp.message_window_showing
      return
    end
    # ゲームオーバーの場合
    if $game_temp.gameover
      # ゲームオーバー画面に切り替え
      $scene = Scene_Gameover.new#(true) ##战斗中灭团
      return
    end
    # タイトル画面に戻す場合
    if $game_temp.to_title
      # タイトル画面に切り替え
      $scene = Scene_Title.new
      return
    end
    # バトル中断の場合
    if $game_temp.battle_abort
      # バトル開始前の BGM に戻す
      $game_system.bgm_play($game_temp.map_bgm)
      # バトル終了
      battle_end(1)
      return
    end
    # ヘルプウィンドウ表示中の場合
    if @help_wait > 0
      @help_wait -= 1
      if @help_wait == 0
        # ヘルプウィンドウを隠す
        @help_window.visible = false
      end
    end
    
    if $game_temp.battle_turn == 0 and @start_event_triggered!=true #如果游戏刚开始
      #检测装备事件触发
      for actor in $game_party.actors+$game_troop.enemies
        actor.check_event_trigger(true)
      end
      @start_event_triggered = true
    end
    
    # フェーズによって分岐
    case @phase
    when 0  # ATゲージ更新フェーズ
      if anime_wait_return
        update_phase0
      end
    when 1  # プレバトルフェーズ
      update_phase1
      return
    when 2  # パーティコマンドフェーズ
      update_phase2
      return
    when 5  # アフターバトルフェーズ
      update_phase5
      return
    end
    if $scene != self
      return
    end
    if @phase == 0
      if @command.size != 0  # アクターコマンドフェーズ
        if @command_a == false
          start_phase3
        end
        update_phase3
      end
      # ウェイト中の場合
      if @wait_count > 0
        # ウェイトカウントを減らす
        @wait_count -= 1
        return
      end
      update_phase4
    end
  end
  
 
  
  
  #--------------------------------------------------------------------------
  # ● フレーム更新 (アクターコマンドフェーズ : アクター選択)
  #--------------------------------------------------------------------------
  def update_phase3_actor_select
    # コマンド選択中に行動不能になった場合
    unless @active_actor.inputable?
      @active_actor.current_action.clear
      command_delete
      # 次のアクターのコマンド入力へ
      phase3_next_actor
      return
    end
    # アクターアローを更新
    $scene.cp_meters.battler_sprite(@actor_arrow.actor).z = XRXS65A::Z+1 ####
    $scene.cp_meters.battler_sprite(@actor_arrow.actor).y = (XRXS65A::CHA==true)?(XRXS65A::Y+32):(XRXS65A::Y)####
    $scene.cp_meters.refresh(nil,false)
    @actor_arrow.help_window = @help_window if @actor_arrow.help_window.nil?
    @actor_arrow.update
    # B ボタンが押された場合
    if Input.trigger?(Input::B)
      # キャンセル SE を演奏
      $game_system.se_play($data_system.cancel_se)
      # アクターの選択を終了
      end_actor_select
      return
    end
    # C ボタンが押された場合
    if Input.trigger?(Input::C)
      # 決定 SE を演奏
      $game_system.se_play($data_system.decision_se)
      # アクションを設定
      @active_actor.current_action.kind = 0
      @active_actor.current_action.basic = 0
      @active_actor.current_action.target_index = @actor_arrow.index
      # アクターの選択を終了
      end_actor_select
      # スキルウィンドウ表示中の場合
      if @skill_window != nil
        # アクションを再設定
        @active_actor.current_action.kind = 1
        # スキルの選択を終了
        end_skill_select
      end
      # アイテムウィンドウ表示中の場合
      if @item_window != nil
        # アクションを再設定
        @active_actor.current_action.kind = 2
        # アイテムの選択を終了
        end_item_select
      end
      # 次のアクターのコマンド入力へ
      phase3_next_actor
      return
    end
    $scene.cp_meters.battler_sprite(@actor_arrow.actor).z = XRXS65A::Z+2 ###
    $scene.cp_meters.battler_sprite(@actor_arrow.actor).y = (XRXS65A::CHA)?(XRXS65A::Y+24):(XRXS65A::Y-8)
    $scene.cp_meters.battler_sprite(@actor_arrow.actor).color = COLOR_RED ####
  end
  
#--------------------------------------------------------------------------
# ● フレーム更新 (アクターコマンドフェーズ : エネミー選択)
#(武器范围定义必须)
#--------------------------------------------------------------------------
  def update_phase3_enemy_select
    # コマンド選択中に行動不能になった場合
    unless @active_actor.inputable?
      # カメラを元に戻す
      if @camera == "select"
        @spriteset.screen_target(0, 0, 1)
      end
      @active_actor.current_action.clear
      command_delete
      # 次のアクターのコマンド入力へ
      phase3_next_actor
      return
    end
    @active_actor.set_xrxs19_special_scope(@active_actor.equip_element_set) if @skill_window == nil
    @active_actor.set_xrxs19_special_scope(@active_actor.skill_element_set(@skill)) if @skill_window != nil
  case @active_actor.current_action.scope_force 
  when 2,4,6,7,8,9,10,11
        # アクションを設定
        @active_actor.current_action.kind = 0
        @active_actor.current_action.basic = 0
        # スキルの選択を終了
        end_enemy_select
        # 次のアクターのコマンド入力へ
        phase3_next_actor
  when 3
        # アクターアローを更新
    $scene.cp_meters.battler_sprite(@actor_arrow.actor).z = XRXS65A::Z+1 ####
    $scene.cp_meters.battler_sprite(@actor_arrow.actor).y = (XRXS65A::CHA==true)?(XRXS65A::Y+32):(XRXS65A::Y)####
    $scene.cp_meters.refresh(nil,false)    
    @actor_arrow.update
    # B ボタンが押された場合
    if Input.trigger?(Input::B)
      # キャンセル SE を演奏
      $game_system.se_play($data_system.cancel_se)
      # アクターの選択を終了
      end_enemy_select
      return
    end
    # C ボタンが押された場合
    if Input.trigger?(Input::C)
    # 決定 SE を演奏
      $game_system.se_play($data_system.decision_se)
      # アクションを設定
      @active_actor.current_action.kind = 0
      @active_actor.current_action.basic = 0
      @active_actor.current_action.target_index = @actor_arrow.index
      # アクターの選択を終了
      end_enemy_select
      # 次のアクターのコマンド入力へ
        phase3_next_actor
    end 
    $scene.cp_meters.battler_sprite(@actor_arrow.actor).z = XRXS65A::Z+2 ###
    $scene.cp_meters.battler_sprite(@actor_arrow.actor).y = (XRXS65A::CHA)?(XRXS65A::Y+24):(XRXS65A::Y-8)
    $scene.cp_meters.battler_sprite(@actor_arrow.actor).color = COLOR_RED ####

    else
    # エネミーアローを更新
    $scene.cp_meters.battler_sprite(@enemy_arrow.enemy).z = XRXS65A::Z+1 ####
    $scene.cp_meters.battler_sprite(@enemy_arrow.enemy).y = (XRXS65A::CHA==true)?(XRXS65A::Y+32):(XRXS65A::Y)####
    $scene.cp_meters.refresh(nil,false)
    @enemy_arrow.update
    # B ボタンが押された場合
    if Input.trigger?(Input::B)
      # キャンセル SE を演奏
      $game_system.se_play($data_system.cancel_se)
      end_enemy_select
     return
    end
    # C ボタンが押された場合
    if Input.trigger?(Input::C)
      # 決定 SE を演奏
      $game_system.se_play($data_system.decision_se)
      # アクションを設定
      @active_actor.current_action.kind = 0
      @active_actor.current_action.basic = 0
      @active_actor.current_action.target_index = @enemy_arrow.index
      # スキルウィンドウ表示中の場合
      if @skill_window != nil
        # アクションを再設定
        @active_actor.current_action.kind = 1
        # スキルの選択を終了
        end_skill_select
      end
      # アイテムウィンドウ表示中の場合
      if @item_window != nil
        # アクションを再設定
        @active_actor.current_action.kind = 2
        # アイテムの選択を終了
        end_item_select
      end
      # エネミーの選択を終了
      end_enemy_select
      # 次のアクターのコマンド入力へ
      phase3_next_actor
      return
    end
      $scene.cp_meters.battler_sprite(@enemy_arrow.enemy).z = XRXS65A::Z+2 ####
      $scene.cp_meters.battler_sprite(@enemy_arrow.enemy).y = (XRXS65A::CHA)?(XRXS65A::Y+24):(XRXS65A::Y-8)####
      $scene.cp_meters.battler_sprite(@enemy_arrow.enemy).color = COLOR_RED ####
    end
  end
  
  # 
  #==============================================================================
  #选择敌人时的重定义，这是为了实现选择敌人时的变色效果,由于这是针对“RTAB战斗特效” 重定义，而请不要脱离“RTAB战斗特效” 
  #==============================================================================
#--------------------------------------------------------------------------
# ● 开始选择敌人#(武器范围定义必须)(1.03修正显示BUG)
#--------------------------------------------------------------------------
  def start_enemy_select   
    
    for i in $game_troop.enemies
      break if i.exist?
    end#得到1位置的敌人
    $scene.cp_meters.refresh(i,true) #zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz
    @active_actor.set_xrxs19_special_scope(@active_actor.equip_element_set) if @skill_window == nil
    @active_actor.set_xrxs19_special_scope(@active_actor.skill_element_set(@skill)) if @skill_window != nil
  if @active_actor.current_action.scope_force == 3
     # 生成敌人箭头
     @actor_arrow = Arrow_Actor.new(@spriteset.viewport2)
     # 关联帮助窗口
     #@actor_arrow.help_window = @help_window #### 该功能移动到固定范围提示中
  else
    # 生成敌人箭头
     @enemy_arrow = Arrow_Enemy.new(@spriteset.viewport2)
     # 关联帮助窗口
    #@enemy_arrow.help_window = @help_window #### 该功能移动到固定范围提示中
  end

    # 无效化角色指令窗口
    @actor_command_window.active = false
    @actor_command_window.visible = false
  end
#--------------------------------------------------------------------------
# ● 结束选择敌人#武器范围定义必须)
#--------------------------------------------------------------------------
  def end_enemy_select

    $scene.cp_meters.refresh(nil,true) #zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz
    # 释放敌人箭头
    @enemy_arrow.dispose if @enemy_arrow != nil
    @actor_arrow.dispose if @actor_arrow != nil
    @enemy_arrow = nil
    @actor_arrow = nil
    # 指令为 [战斗] 的情况下
    if @actor_command_window.index == 0
      # 有效化角色指令窗口
      @actor_command_window.active = true
      @actor_command_window.visible = true
      # 隐藏帮助窗口
      @help_window.visible = false
    end
  end
end
#==============================================================================
#修改RTAB默认的刷新方法
#==============================================================================
class Window_BattleStatus < Window_Base
  def at_refresh(number = 0)
  $scene.cp_meters.refresh
end
end

#==============================================================================
#清除RTAB的描绘AT条过程
#==============================================================================
class Window_Base < Window
  def draw_actor_atg(actor, x, y, width = 144)
  end
end