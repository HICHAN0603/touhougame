#力量和魔力的转换 2010 11 07

EXCHANGE_INT_STR_STATE = 55 # 力量和魔力转换状态编号，持有此状态时角色的基础力量和基础魔力会互换

ADD_INT_STR_STATE = 15100 # 魔力增加力量状态编号，持有此状态时角色的魔力会加上力量

ADD_INT_STR_STATE2 = 1520000

ADD_STR_INT_STATE2=  153000000

class Game_Battler

  #--------------------------------------------------------------------------
  # ● 腕力の取得
  #--------------------------------------------------------------------------
  alias exchange_str_zunk20101107 :str
  def str
    if self.state?(EXCHANGE_INT_STR_STATE)
      value = exchange_int_zunk20101107
    else
      value = exchange_str_zunk20101107
    end
    if self.state?(ADD_INT_STR_STATE)
      value += exchange_int_zunk20101107
    end
    if self.state?(ADD_INT_STR_STATE2)
      value += exchange_int_zunk20101107
    end
    return value
  end

  #--------------------------------------------------------------------------
  # ● 魔力の取得
  #--------------------------------------------------------------------------
  alias exchange_int_zunk20101107 :int
  def int
    if self.state?(EXCHANGE_INT_STR_STATE)
      value = exchange_str_zunk20101107
    else
      value = exchange_int_zunk20101107
    end
      if self.state?(ADD_STR_INT_STATE2)
      value += exchange_str_zunk20101107
    end
    return value
  end  
end