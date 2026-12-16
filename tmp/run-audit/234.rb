#==============================================================================
# 本脚本来自www.66RPG.com，使用和转载请保留此信息
#============================================================================== 
#==============================================================================
# ■ Window_DetailsStatus
#------------------------------------------------------------------------------
# 　バトル画面でアクターのステータスを個々に表示するウィンドウです。
#==============================================================================

class Window_DetailsStatus < Window_Base
  #--------------------------------------------------------------------------
  # ● オブジェクト初期化
  #--------------------------------------------------------------------------
  def initialize(actor, id, x)
    @status_id = id
    super(x, 320 + id * 26, 200, 64)
    self.contents = Bitmap.new(width - 32, height - 32)
    self.opacity = 0
    self.back_opacity = 0
    self.z = 515
    refresh(actor, false)
  end
  #--------------------------------------------------------------------------
  # ● 解放
  #--------------------------------------------------------------------------
  def dispose
    super
  end
  #--------------------------------------------------------------------------
  # ● リフレッシュ
  #--------------------------------------------------------------------------
  def refresh(actor, level_up_flags = false)
    self.contents.clear
    case @status_id
    when 0
      #draw_actor_name(actor, 4, 0)
      self.contents.font.size = 20
      self.contents.font.color = Color.new(255,255,255,192)
      draw_shade(0, -4, 120, 32, actor.name)
      self.contents.font.color = normal_color
      self.contents.draw_text(0, -4, 120, 32, actor.name)
      
    when 1  # ★ HP - 图片血条 ★
      draw_actor_hp_pic(actor, 60, 0, true)
      # 显示"HP"标签
      self.contents.font.size = 18
      self.contents.font.color = Color.new(255,255,255,224)
      #draw_shade(6, 2, 196, 24, $data_system.words.hp)
      self.contents.font.color = system_color
      #self.contents.draw_text(6, 2, 196, 24, $data_system.words.hp)
      
    when 2  # ★ SP - 图片血条 ★
      draw_actor_sp_pic(actor, 60, 0, true)
      # 显示"SP"标签
      self.contents.font.size = 18
      self.contents.font.color = Color.new(255,255,255,224)
      #draw_shade(6, 2, 196, 24, $data_system.words.sp)
      self.contents.font.color = system_color
      #self.contents.draw_text(6, 2, 196, 24, $data_system.words.sp)
      
    when 3
      if level_up_flags
        self.contents.font.color = normal_color
        self.contents.draw_text(4, 0, 120, 32, "LEVEL UP!")
      else
        draw_actor_state(actor, 4, 0)
      end
    when 4
      draw_actor_atg(actor, 4, 0, 120)
    end
  end
  #--------------------------------------------------------------------------
  # ● フレーム更新
  #--------------------------------------------------------------------------
  def update
    # メインフェーズのときは不透明度をやや下げる
    if $game_temp.battle_main_phase
      self.contents_opacity -= 4 if self.contents_opacity > 191
    else
      self.contents_opacity += 4 if self.contents_opacity < 255
    end
  end
end

#============================================================================== 
# ■ Window_Base 
#============================================================================== 
class Window_Base < Window 
  #-------------------------------------------------------------------------- 
  # ● HPメーター の描画 
  #-------------------------------------------------------------------------- 
  def draw_actor_hp_meter_line(actor, x, y, width = 156, height = 4) 
    w = width * actor.hp / [actor.maxhp,1].max 
    hp_color_1 = Color.new(255, 0, 0, 192) 
    hp_color_2 = Color.new(255, 255, 0, 192) 
    back_color = Color.new(128, 128, 128, 128)
    self.contents.fill_rect(x+8, y+4, width, (height/4).floor, back_color) 
    draw_line(x, y, x + w, y, hp_color_1, (height/4).floor, hp_color_2) 
    x -= 1 
    y += (height/4).floor 
    self.contents.fill_rect(x+8, y+4, width, (height/4).ceil , back_color) 
    draw_line(x, y, x + w, y, hp_color_1, (height/4).ceil , hp_color_2) 
    x -= 1 
    y += (height/4).ceil 
    self.contents.fill_rect(x+8, y+4, width, (height/4).ceil , back_color) 
    draw_line(x, y, x + w, y, hp_color_1, (height/4).ceil , hp_color_2) 
    x -= 1 
    y += (height/4).ceil 
    self.contents.fill_rect(x+8, y+4, width, (height/4).floor, back_color) 
    draw_line(x, y, x + w, y, hp_color_1, (height/4).floor, hp_color_2) 
  end 
  #-------------------------------------------------------------------------- 
  # ● SPメーター の描画 
  #-------------------------------------------------------------------------- 
  def draw_actor_sp_meter_line(actor, x, y, width = 156, height = 4) 
    w = width * actor.sp / [actor.maxsp,1].max 
    hp_color_1 = Color.new( 0, 0, 255, 192) 
    hp_color_2 = Color.new( 0, 255, 255, 192) 
     back_color = Color.new(128, 128, 128, 128)
    self.contents.fill_rect(x+8, y+4, width, (height/4).floor, back_color) 
    draw_line(x, y, x + w, y, hp_color_1, (height/4).floor, hp_color_2) 
    x -= 1 
    y += (height/4).floor 
    self.contents.fill_rect(x+8, y+4, width, (height/4).ceil , back_color) 
    draw_line(x, y, x + w, y, hp_color_1, (height/4).ceil , hp_color_2) 
    x -= 1 
    y += (height/4).ceil 
    self.contents.fill_rect(x+8, y+4, width, (height/4).ceil , back_color) 
    draw_line(x, y, x + w, y, hp_color_1, (height/4).ceil , hp_color_2) 
    x -= 1 
    y += (height/4).ceil 
    self.contents.fill_rect(x+8, y+4, width, (height/4).floor, back_color) 
    draw_line(x, y, x + w, y, hp_color_1, (height/4).floor, hp_color_2) 
  end
  #-------------------------------------------------------------------------- 
  # ● 名前の描画 
  #-------------------------------------------------------------------------- 
  alias xrxs_bp7_draw_actor_name draw_actor_name 
  def draw_actor_name(actor, x, y) 
    xrxs_bp7_draw_actor_name(actor, x, y) if @draw_ban != true 
  end 
  #-------------------------------------------------------------------------- 
  # ● HP の描画 
  #-------------------------------------------------------------------------- 
  alias xrxs_bp7_draw_actor_hp draw_actor_hp 
  def draw_actor_hp(actor, x, y, width = 144) 
    xrxs_bp7_draw_actor_hp(actor, x, y, width) if @draw_ban != true 
  end 
  #-------------------------------------------------------------------------- 
  # ● SP の描画 
  #-------------------------------------------------------------------------- 
  alias xrxs_bp7_draw_actor_sp draw_actor_sp 
  def draw_actor_sp(actor, x, y, width = 144) 
    xrxs_bp7_draw_actor_sp(actor, x, y, width) if @draw_ban != true 
  end 
  #-------------------------------------------------------------------------- 
  # ● ライン描画　軽量版 by 桜雅 在土 
  #-------------------------------------------------------------------------- 
  def draw_lineght(start_x, start_y, end_x, end_y, start_color) 
    # 描写距離の計算。大きめに直角時の長さ。 
    distance = (start_x - end_x).abs + (start_y - end_y).abs 
    # 描写開始 
    for i in 1..distance 
      x = (start_x + 1.0 * (end_x - start_x) * i / distance).to_i 
      y = (start_y + 1.0 * (end_y - start_y) * i / distance).to_i 
      self.contents.set_pixel(x, y, start_color) 
    end 
  end 
  #-------------------------------------------------------------------------- 
  # ● ライン描画 by 桜雅 在土 
  #-------------------------------------------------------------------------- 
  def draw_line(start_x, start_y, end_x, end_y, start_color, width = 1, end_color = start_color) 
    # 描写距離の計算。大きめに直角時の長さ。 
    distance = (start_x - end_x).abs + (start_y - end_y).abs 
    # 描写開始 
    if end_color == start_color 
      for i in 1..distance 
        x = (start_x + 1.0 * (end_x - start_x) * i / distance).to_i 
        y = (start_y + 1.0 * (end_y - start_y) * i / distance).to_i 
        if width == 1 
          self.contents.set_pixel(x, y, start_color) 
        else 
          self.contents.fill_rect(x, y, width, width, start_color) 
        end 
      end 
    else 
      for i in 1..distance 
        x = (start_x + 1.0 * (end_x - start_x) * i / distance).to_i 
        y = (start_y + 1.0 * (end_y - start_y) * i / distance).to_i 
        r = start_color.red * (distance-i)/distance + end_color.red * i/distance 
        g = start_color.green * (distance-i)/distance + end_color.green * i/distance 
        b = start_color.blue * (distance-i)/distance + end_color.blue * i/distance 
        a = start_color.alpha * (distance-i)/distance + end_color.alpha * i/distance 
        if width == 1 
          self.contents.set_pixel(x, y, Color.new(r, g, b, a)) 
        else 
          self.contents.fill_rect(x, y, width, width, Color.new(r, g, b, a)) 
        end 
      end 
    end 
  end 
end 

#==============================================================================
# 本脚本来自www.66RPG.com，使用和转载请保留此信息
#==============================================================================