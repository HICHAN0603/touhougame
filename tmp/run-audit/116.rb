#▽△▽ XRXS.付加属性名称判定 ▽△▽  built 091221
# by 桜雅 在土

#==============================================================================
# --- XRXS. 付加属性名称判定モジュール ---
#==============================================================================
module XRXS
  #--------------------------------------------------------------------------
  # ○ 配列が指定名の属性を持つか判定
  #--------------------------------------------------------------------------
  def XRXS.element_check(set, element_name)
    returnar = [false, 0, 0, []] # 存在したか?, 固定値の合計、%値の合計
    return returnar if !set.is_a?(Array) or set.size == 0 or element_name == ""
    for i in set
      if $data_system.elements[i] =~ /^#{element_name}([+-]?[0-9\.]+)?(%)?/
        returnar[0] = true
        if $2 == nil
          returnar[1] += $1.to_f
          returnar[3].push($1.to_i)
        else
          returnar[2] += $1.to_f
        end
      end
    end
    return returnar
  end
  #--------------------------------------------------------------------------
  # ○ 配列が指定名の属性を持つか判定
  #--------------------------------------------------------------------------
  def XRXS.element_check2(set, element_name, breaker)
    returnar = [] # 存在したか?, 固定値の合計、%値の合計
    return returnar if !set.is_a?(Array) or set.size == 0 or element_name == "" or breaker == "" 
    for i in set
      if $data_system.elements[i] =~ /^#{element_name}([+-]?[0-9\.]+)?#{breaker}([+-]?[0-9\.]+)?/
        next if $1.nil? or $2.nil?
        returnar.push([$1,$2])
      end
    end
    return returnar
  end
  def XRXS.element_include?(set, element_name)
    return element_check(set, element_name)[0]
  end
  def XRXS.element_amount(set, element_name)
    return element_check(set, element_name)[1]
  end
  def XRXS.element_percent(set, element_name)
    return element_check(set, element_name)[2]
  end
  def XRXS.element_numbers(set, element_name)
    return element_check(set, element_name)[3]
  end
end