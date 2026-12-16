# 对错误和不兼容做了修正 2011 03 20
# 相关脚本： |-状态特殊效果

class Window_BattleResult < Window_Base
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     exp       : EXP
  #     gold      : 金钱
  #     treasures : 宝物
  #--------------------------------------------------------------------------
  def initialize(exp, gold, treasures,exp_got,lvl_up)
    @exp = exp
    @gold = gold
    @treasures = treasures
    @expup = []
    @expnow = []
    @exp_got = exp_got
    @lvl_up = lvl_up
    for i in 0...$game_party.actors.size
     actor = $game_party.actors[i]
     now = actor.now_exp
     max = actor.next_exp
     now = now > max ? max : now
     @expnow[i] = max != 0 ? 98 * now / max.to_f : 0
      now2 = actor.now_exp - @exp_got[i]
      now2 = now2 > max ? max : now2
     @expup[i] = max != 0 ? 98 * now2 / max.to_f : 0
   end
=begin   
   #######酱油党经验获得
    for i in 0...$game_party.followers.size
     actor = $game_party.followers[i]
     now = actor.now_exp
     max = actor.next_exp
     now = now > max ? max : now
     @expnow[i+$game_party.actors.size] = max != 0 ? 98 * now / max.to_f : 0
      now2 = actor.now_exp - @exp_got[i+$game_party.actors.size]
      now2 = now2 > max ? max : now2
     @expup[i+$game_party.actors.size] = max != 0 ? 98 * now2 / max.to_f : 0
   end
   #######
=end
    h = 8 * 24 + 60
    d = $game_party.actors.size #+ $game_party.followers.size - 4
    if d > 0
      h = h+48
    end
    super(120, 34, 400, h)
    self.contents = Bitmap.new(width - 32, height - 32)    
    self.y = (480 - self.height)/2
    self.z = 9999
    self.back_opacity = 160
    self.visible = false
    refresh
  end
  #--------------------------------------------------------------------------
  # ● 刷新
  #--------------------------------------------------------------------------
  def refresh
    self.contents.clear
    self.contents.font.size = 16
    x = 220
    self.contents.font.color = normal_color
    cx = contents.text_size(@exp.to_s).width
    self.contents.draw_text(x, 0, cx, 24, @exp.to_s)
    x += cx + 4
    self.contents.font.color = system_color
    cx = contents.text_size("EXP").width
    self.contents.draw_text(x, 0, 64, 24, "EXP")
    x += cx + 16
    self.contents.font.color = normal_color
    cx = contents.text_size(@gold.to_s).width
    self.contents.draw_text(x, 0, cx, 24, @gold.to_s)
    x += cx + 4
    self.contents.font.color = system_color
    self.contents.draw_text(x, 0, 128, 24, $data_system.words.gold)
    cx = contents.text_size($data_system.words.gold).width
    for i in 0...$game_party.actors.size
      actor = $game_party.actors[i]
      draw_actor_graphic(actor, 20, i*48+52)
      draw_actor_name(actor, 40, i*48+10) 
      self.contents.fill_rect(36, i*48+36, 100, 8,Color.new(192,192,192,255))
      self.contents.fill_rect(38, i*48+38, 96, 4, Color.new(128,128,128,128))
      now = actor.now_exp - @exp_got[i]
      max = actor.next_exp
      now = now > max ? max : now
      a = max != 0 ? 78 * now / max.to_f : 0
      self.contents.fill_rect(37, i*48+37, @expup[i], 6, Color.new(150, 255, 150, 255))
      self.contents.font.color = up_color
      if @lvl_up[i] == true
        self.contents.font.size = 12
        self.contents.draw_text(40+100, i*48+16, 60, 24, "Level up!")
        self.contents.font.size = 16
      end
      if @exp_got[i] <= 0
        self.contents.font.color = normal_color
      end
      self.contents.draw_text(40+100, i*48+27, 60, 24, "+"+@exp_got[i].to_s)
    end
=begin
    for i in 0...$game_party.followers.size      
      actor = $game_party.followers[i]
      draw_actor_graphic(actor, 20+i*80, $game_party.actors.size*48+52)
      self.contents.font.color = up_color
      if @lvl_up[i+$game_party.actors.size] == true
        self.contents.font.size = 12
        self.contents.draw_text(40+i*80, $game_party.actors.size*48+16, 60, 24, "Level up!")
        self.contents.font.size = 16
      end
      if @exp_got[i+$game_party.actors.size] <= 0
        self.contents.font.color = normal_color
      end      
      self.contents.draw_text(40+i*80, $game_party.actors.size*48+27, 60, 24, "+"+@exp_got[i+$game_party.actors.size].to_s)
    end
=end
    y = 32
    for item in @treasures
      draw_item_name(item, 214, y)
      y += 32
    end
  end
 def update
   for i in 0...$game_party.actors.size
     if @expup[i] < @expnow[i]
       @expup[i] += 1
     end
   end
   refresh
 end
end