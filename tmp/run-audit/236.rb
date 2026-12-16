# 相关脚本：★人物状态装备 ; ★ライン描画 ; |-显示自己血条 ； ★手动加点 ; |-RTAB-技能详细

# Zunk 2010 09 30 
EVA_NAME = "回避等级"
class Window_Base < Window
  STATUS_LIST = ["atk","pdef","mdef","str","dex","agi","int","eva"]
  #--------------------------------------------------------------------------
  # ● 描绘能力值
  #     actor : 角色
  #     x     : 描画目标 X 坐标
  #     y     : 描画目标 Y 坐标
  #     type  : 能力值种类 (0～6)
  #--------------------------------------------------------------------------
  def draw_actor_parameter(actor, x, y, type)
    if actor.is_a?(Game_Actor)
      plus_val = 0 ########
    else
      plus_val = nil ######
    end
    case type
    when 0
      parameter_name = $data_system.words.atk
      parameter_value = actor.atk
      #plus_val = actor.atk - actor.base_atk unless plus_val.nil?
    when 1
      parameter_name = $data_system.words.pdef
      parameter_value = actor.pdef
      #plus_val = actor.pdef - actor.base_pdef unless plus_val.nil?
    when 2
      parameter_name = $data_system.words.mdef
      parameter_value = actor.mdef
      #plus_val = actor.mdef - actor.base_mdef unless plus_val.nil?
    when 3
      parameter_name = $data_system.words.str
      parameter_value = actor.str
      #plus_val = actor.str - actor.base_str - actor.str_plus unless plus_val.nil?
      #plus_val = actor.str - actor.inherent_str unless plus_val.nil?
    when 4
      parameter_name = $data_system.words.dex
      parameter_value = actor.dex
      #plus_val = actor.dex - actor.base_dex - actor.dex_plus unless plus_val.nil?
      #plus_val = actor.dex - actor.inherent_dex unless plus_val.nil?
    when 5
      parameter_name = $data_system.words.agi
      parameter_value = actor.agi
      #plus_val = actor.agi - actor.base_agi - actor.agi_plus unless plus_val.nil?
      #plus_val = actor.agi - actor.inherent_agi unless plus_val.nil?
    when 6
      parameter_name = $data_system.words.int
      parameter_value = actor.int
      #plus_val = actor.int - actor.base_int - actor.int_plus unless plus_val.nil?
      #plus_val = actor.int - actor.inherent_int unless plus_val.nil?
   ###############################################################
    when 7
      parameter_name = EVA_NAME
      parameter_value = actor.eva
      #plus_val = actor.inherent_eva - actor.base_eva unless plus_val.nil?
    end
    #################################
    #词汇库设置
    if actor.is_a?(Game_Actor)
      unless STATUS_VOCABULARY[actor.class_id].nil?
        unless STATUS_VOCABULARY[actor.class_id][STATUS_LIST[type]].nil?
          parameter_name = STATUS_VOCABULARY[actor.class_id][STATUS_LIST[type]]
        end
      end
    end
    #################################
    self.contents.font.color = system_color
    self.contents.draw_text(x, y, 120, 24, parameter_name)
    self.contents.font.color = normal_color
    unless plus_val.nil?
      plus_val = plus_val.round
      if plus_val > 0
        #self.contents.font.bold = true
        self.contents.font.color = buff_color
      elsif plus_val < 0
        #self.contents.font.italic = true
        self.contents.font.color = debuff_color
      end
    end
    self.contents.draw_text(x + 120, y, 36, 24, parameter_value.to_s, 2)
    #unless plus_val.nil?
    #  self.contents.font.bold = false
    #  self.contents.font.italic = false
    #end
  end
  
  #--------------------------------------------------------------------------
  # ● 描绘 HP
  #     actor : 角色
  #     x     : 描画目标 X 坐标
  #     y     : 描画目标 Y 坐标
  #     width : 描画目标的宽
  #--------------------------------------------------------------------------
  def draw_actor_hp(actor, x, y, width = 144,shading = false)
    # 描绘字符串 "HP"
    self.contents.font.color = system_color
    #################################
    #词汇库设置
    
    parameter_name = $data_system.words.hp
    if actor.is_a?(Game_Actor)
      unless STATUS_VOCABULARY[actor.class_id].nil?
        unless STATUS_VOCABULARY[actor.class_id]["hp"].nil?
          parameter_name = STATUS_VOCABULARY[actor.class_id]["hp"]
        end
      end
    end
    #self.contents.draw_text(x, y, 48, 32, $data_system.words.hp)
    self.contents.draw_text(x, y, 48, 32, parameter_name)
    #################################   
    # 计算描绘 MaxHP 所需的空间 
    if width - 32 >= 108
      hp_x = x + width - 108
      flag = true
    elsif width - 32 >= 48
      hp_x = x + width - 48
      flag = false
    end
    #actor_hp = actor.hp
    #actor_maxhp = actor.maxhp
    actor_hp = actor.hp.to_s
    actor_maxhp = actor.maxhp.to_s
#    p actor_maxhp
    # 描绘 HP
    if shading == true
      self.contents.font.color = Color.new(255,255,255,255)
      draw_shade(hp_x, y, 48, 32, actor_hp, 2)
    end
    self.contents.font.color = actor.hp == 0 ? knockout_color :
      actor.hp <= actor.maxhp / 4 ? crisis_color : normal_color
    self.contents.draw_text(hp_x, y, 48, 32, actor_hp, 2)
    # 描绘 MaxHP
    if flag
      if shading == true
        self.contents.font.color = Color.new(255,255,255,255)
        draw_shade(hp_x + 48, y, 12, 32, "/", 1)
        draw_shade(hp_x + 60, y, 48, 32, actor_maxhp )
      end
      self.contents.font.color = normal_color
      self.contents.draw_text(hp_x + 48, y, 12, 32, "/", 1)
      self.contents.draw_text(hp_x + 60, y, 48, 32, actor_maxhp )
    end
  end  
  #--------------------------------------------------------------------------
  # ● 描绘 SP
  #     actor : 角色
  #     x     : 描画目标 X 坐标
  #     y     : 描画目标 Y 坐标
  #     width : 描画目标的宽
  #--------------------------------------------------------------------------
  def draw_actor_sp(actor, x, y, width = 144,shading = false)
    # 描绘字符串 "SP" 
    self.contents.font.color = system_color
    #################################
    #词汇库设置
    parameter_name = $data_system.words.sp
      if actor.is_a?(Game_Actor)
      unless STATUS_VOCABULARY[actor.class_id].nil?
        unless STATUS_VOCABULARY[actor.class_id]["sp"].nil?
          parameter_name = STATUS_VOCABULARY[actor.class_id]["sp"]
        end
      end
    end
    #self.contents.draw_text(x, y, 48, 32, $data_system.words.sp)
    self.contents.draw_text(x, y, 48, 32, parameter_name)
    #################################       
    # 计算描绘 MaxSP 所需的空间
    if width - 32 >= 108
      sp_x = x + width - 108
      flag = true
    elsif width - 32 >= 48
      sp_x = x + width - 48
      flag = false
    end
    
    # 描绘 SP
    if shading == true
      self.contents.font.color = Color.new(255,255,255,255)
      draw_shade(sp_x, y, 48, 32, actor.sp.to_s, 2)
    end
    self.contents.font.color = actor.sp == 0 ? knockout_color :
      actor.sp <= actor.maxsp / 4 ? crisis_color : normal_color
    self.contents.draw_text(sp_x, y, 48, 32, actor.sp.to_s, 2)
    # 描绘 MaxSP
    if flag
      if shading == true
        self.contents.font.color = Color.new(255,255,255,255)
        draw_shade(sp_x + 48, y, 12, 32, "/", 1)
        draw_shade(sp_x + 60, y, 48, 32, actor.maxsp.to_s)
      end
      self.contents.font.color = normal_color
      self.contents.draw_text(sp_x + 48, y, 12, 32, "/", 1)
      self.contents.draw_text(sp_x + 60, y, 48, 32, actor.maxsp.to_s)
    end
  end  
end