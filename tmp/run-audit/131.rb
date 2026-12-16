#==============================================================================
# ■ Window_BattleStatus
#------------------------------------------------------------------------------
# 　バトル画面でパーティメンバーのステータスを表示するウィンドウです。
#==============================================================================
class Window_Base
  def draw_shade(x,y,w,h,text,align = 0,bias = 1)    
    self.contents.draw_shade(x,y,w,h,text,align,bias)
  end
  #--------------------------------------------------------------------------
  # ● リフレッシュ
  #--------------------------------------------------------------------------
  def draw_actor_name_pic(actor, x,y)
    #draw_actor_name(actor, 4, 0)
    begin
      ##图片型人名
      name_bitmap = RPG::Cache.dogtag(actor.name)
      self.contents.blt(x, y-4, name_bitmap, name_bitmap.rect)
    rescue
      self.contents.font.color = Color.new(255,255,255,192)
      draw_shade(x, y-4, 128, 32, actor.name,1)
      self.contents.font.color = normal_color
      self.contents.draw_text(x, y-4, 128, 32, actor.name,1)
    end
  end
  #--------------------------------------------------------------------------
  # ● リフレッシュ
  #--------------------------------------------------------------------------
  def draw_actor_hp_pic(actor, x,y ,number=false,diamond=false)
    #  draw_actor_hp(actor, 4, 0, 120)
      hp_bitmap = RPG::Cache.windowskin("hp_border") if diamond
      hp_bar = RPG::Cache.windowskin("hp_bar")
      bar_blank = RPG::Cache.windowskin("bar_blank")
      #draw_actor_hp_meter_line(actor, 4, 12, 112, 12) 
      ratio = actor.hp.to_f/([actor.maxhp,1].max)
      hp_rect = Rect.new(0,0,hp_bar.width*ratio,hp_bar.height)
      self.contents.blt(x+4,y+6,bar_blank,bar_blank.rect)
      self.contents.blt(x+4,y+6,hp_bar,hp_rect)
      self.contents.blt(x+0,y+0,hp_bitmap,hp_bitmap.rect) if diamond
      if actor.hp <= actor.maxhp / 4
        red_mask = Bitmap.new(bar_blank.width,bar_blank.height)
        red_mask.fill_rect(red_mask.rect,Color.new(255,0,0,32))
        self.contents.blt(x+4,y+6,red_mask,red_mask.rect)
      end
      if number
        self.contents.font.size = 18 # HP/SP数値の文字の大きさ 
        #self.contents.font.color = Color.new(255,255,255,96) 
        #self.contents.draw_text(0, 0, 116, 24, actor.hp.to_s, 2) 
        self.contents.font.color = normal_color
        text = actor.hp.to_s+"/"+actor.maxhp.to_s
        #draw_shade(x+6, y+4, 126, 26, text, 1)
        self.contents.font.color = actor.hp == 0 ? knockout_color : 
        actor.hp <= actor.maxhp / 4 ? crisis_color : normal_color
        self.contents.draw_text(x+6, y+4, 126, 26, text, 0) 
        #self.contents.draw_text(6, 2, 196, 26, $data_system.words.hp) 
        #################################
        #词汇库设置
        #parameter_name = $data_system.words.hp
        #if actor.is_a?(Game_Actor)
        #  unless STATUS_VOCABULARY[actor.class_id].nil?
        #    unless STATUS_VOCABULARY[actor.class_id]["hp"].nil?
        #      parameter_name = STATUS_VOCABULARY[actor.class_id]["hp"]
        #    end
        #  end
        #end
        #self.contents.font.size = 18 # 用語「HP/SP」の文字の大きさ 
        #self.contents.font.color = Color.new(255,255,255,224) 
        #draw_shade(6, 2, 196, 24, $data_system.words.hp)
        #draw_shade(20, 2, 196, 26, parameter_name)
        #self.contents.font.color = system_color # 用語「HP/SP」の文字の色       
        #self.contents.draw_text(6, 2, 196, 24, $data_system.words.hp)   
        #self.contents.draw_text(20, 2, 196, 26, parameter_name)
        #################################  
      end
    end
  #--------------------------------------------------------------------------
  # ● リフレッシュ
  #--------------------------------------------------------------------------
  def draw_actor_sp_pic(actor, x,y ,number=false,diamond=false)
  #  draw_actor_sp(actor, 4, 0, 120)
    sp_bitmap = RPG::Cache.windowskin("sp_border") if diamond
    #sp_bar = RPG::Cache.windowskin("sp_bar")
    # 梦美使用专属能量条，其他角色使用原蓝条
    bar_name = actor.is_a?(Game_Actor) && actor.id == 11 ?
    "sp_bar_yumemi" : "sp_bar"
    sp_bar = RPG::Cache.windowskin(bar_name)
    bar_blank = RPG::Cache.windowskin("bar_blank")
    #draw_actor_sp_meter_line(actor, 4, 12, 112, 12)
    ratio = actor.sp.to_f/([actor.maxsp,1].max)
    sp_rect = Rect.new(0,0,sp_bar.width*ratio,sp_bar.height)
    self.contents.blt(x+4,y+6,bar_blank,bar_blank.rect)
    self.contents.blt(x+4,y+6,sp_bar,sp_rect)
    self.contents.blt(x+0,y+0,sp_bitmap,sp_bitmap.rect) if diamond
    if number
      self.contents.font.size = 18 # HP/SP数値の文字の大きさ 
      #self.contents.font.color = Color.new(255,255,255,192) 
      #self.contents.draw_text(0, 0, 116, 24, actor.sp.to_s, 2)
      self.contents.font.color = normal_color
      text = actor.sp.to_s+"/"+actor.maxsp.to_s
      #draw_shade(x+6, y+4, 126, 26, text, 1)
      self.contents.font.color = actor.sp == 0 ? knockout_color : 
      actor.sp <= actor.maxsp / 4 ? crisis_color : normal_color 
      self.contents.draw_text(x+6, y+4, 126, 26, text, 0) 
      #self.contents.draw_text(6, 2, 196, 26, $data_system.words.sp)   
      #################################
      #词汇库设置
      #parameter_name = $data_system.words.sp
      #if actor.is_a?(Game_Actor)
      #  unless STATUS_VOCABULARY[actor.class_id].nil?
      #    unless STATUS_VOCABULARY[actor.class_id]["sp"].nil?
      #      parameter_name = STATUS_VOCABULARY[actor.class_id]["sp"]
      #    end
      #  end
      #end
      #self.contents.font.size = 18 # 用語「HP/SP」の文字の大きさ 
      #self.contents.font.color = Color.new(255,255,255,224) 
      #draw_shade(6, 2, 196, 24, $data_system.words.sp) 
      #draw_shade(6, 2, 196, 26, parameter_name) 
      #self.contents.font.color = system_color # 用語「HP/SP」の文字の色 
      #self.contents.draw_text(6, 2, 196, 24, $data_system.words.sp)   
      #self.contents.draw_text(6, 2, 196, 26, parameter_name)
      #################################  
    end
  end
end


class Sprite
  #--------------------------------------------------------------------------
  # ● 描绘 HP
  #     actor : 角色
  #     x     : 描画目标 X 坐标
  #     y     : 描画目标 Y 坐标
  #     width : 描画目标的宽
  #--------------------------------------------------------------------------
  def draw_shade(x,y,w,h,text,align = 0,bias = 1)    
    self.bitmap.draw_shade(x,y,w,h,text,align,bias)
  end
end

class Bitmap
  #--------------------------------------------------------------------------
  # ● 描绘 HP
  #     actor : 角色
  #     x     : 描画目标 X 坐标
  #     y     : 描画目标 Y 坐标
  #     width : 描画目标的宽
  #--------------------------------------------------------------------------
  def draw_shade(x,y,w,h,text,align = 0,bias = 1)    
    self.draw_text(x+bias, y, w, h, text, align)
    self.draw_text(x, y+bias, w, h, text, align)
    self.draw_text(x+bias, y+bias, w, h, text, align)
    self.draw_text(x-bias, y, w, h, text, align)
    self.draw_text(x, y-bias, w, h, text, align)
    self.draw_text(x-bias, y-bias, w, h, text, align)
    self.draw_text(x-bias, y+bias, w, h, text, align)
    self.draw_text(x+bias, y-bias, w, h, text, align)
  end
end