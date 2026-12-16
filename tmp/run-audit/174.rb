#===============================================================================
#商店好感度脚本
#By :真·可乐      2018/11/4
#使用方法：
#在唤出商店命令前加上注释 ，内容为 favormax该商店的好感度上限 （详见范例工程事件）
#                                 没有注释或favormax后跟数字不大于0则默认不开启
#注意：每个商店的好感度是独立存储的，索引为事件所在地图ID和事件ID，更改该事件所在
#地图ID或事件ID将会导致原有好感度失效
#
#在事件里调用脚本：
#       get_favor           返回改事件的好感度值
#       get_favor(变量ID)   指定ID变量等于该事件的好感度值  
#       up_favor(某值)      升高该事件的好感度值，设定为负数就是降低了
#       clear_favor         清除该事件的好感度
#       set_favor(某值)     设定该事件的好感度为某值       
#===============================================================================

module Shopkeeper_Favor
  #50号开关控制商店好感度的开关，默认设置为50号，可自行修改下面的 ONID
  #商店好感度开启（关闭的话仅保留事件好感度，get_favor , up_favor可正常调用）
  ONID = 1000000
  #最低折扣（不建议设置到0.5以下，否则，一个物品买入价格比卖出价格还低可以刷金钱）
  MINMIN = 0.55
  #玩家售卖物品的价格不随好感度变化（true 开启 , false 关闭）
  SELLNOMIN = true
end



#在$game_system里储存好感度
class Game_System
  attr_reader         :favor
  alias initialize_zcl2018114 initialize
  def initialize
    initialize_zcl2018114
    @favor = {}
  end
  
  def favor
    @favor = {} if @favor.nil?
    return @favor
  end
  
  def get_favor(shopkeeper)
    return (set_favor(shopkeeper,0)) if favor[shopkeeper].nil?
    return favor[shopkeeper]
  end
  
  def set_favor(shopkeeper,value)
    @favor[shopkeeper] = value
  end
  
  def up_favor(shopkeeper,value)
    set_favor(shopkeeper,0) if @favor[shopkeeper].nil? 
    @favor[shopkeeper] += value
  end
  
  def clear_favor(shopkeeper)
    set_favor(shopkeeper,0) if @favor[shopkeeper].nil? 
     @favor[shopkeeper] = 0
   end
   
  
     
    
end




#在$game_temp里设定商人的标志（判断是那个商人）
class Game_Temp
  attr_accessor               :shopkeeper
  attr_accessor               :shopkeeper_favormax
end



#价格变更的实现
module RPG
  class Item
    def price
    
     return (@price *  minus).ceil
    end
   
    def get_favor_mo
      return $game_system.get_favor($game_temp.shopkeeper)
    end
    
   def minus
      max = $game_temp.shopkeeper_favormax
    return 1 unless $game_switches[Shopkeeper_Favor::ONID]
    return 1 if max <= 0
    return 1 if $scene.selling && $scene.is_a?(Scene_Shop) && Shopkeeper_Favor::SELLNOMIN
      favor = get_favor_mo
    return  [1-(favor.to_f/(max).to_f),Shopkeeper_Favor::MINMIN].max
   end
  end
  
   
   
  class Weapon
    def price
     return (@price *  minus).ceil
   end
    
   def minus
      max = $game_temp.shopkeeper_favormax
    return 1 unless $game_switches[Shopkeeper_Favor::ONID]
    return 1 if max <= 0
    return 1 if $scene.selling && $scene.is_a?(Scene_Shop) && Shopkeeper_Favor::SELLNOMIN
      favor = get_favor_mo
     
    return  [1-(favor.to_f/(max).to_f),Shopkeeper_Favor::MINMIN].max
   end
   
    def get_favor_mo
      return $game_system.get_favor($game_temp.shopkeeper)
    end
  end
  
  class Armor
    def price
    
     return (@price *  minus).ceil
   end
   
    def get_favor_mo
      return $game_system.get_favor($game_temp.shopkeeper)
    end
    
   def minus
      max = $game_temp.shopkeeper_favormax
    return 1 unless $game_switches[Shopkeeper_Favor::ONID]
    return 1 if max <= 0
    return 1 if $scene.selling && $scene.is_a?(Scene_Shop) && Shopkeeper_Favor::SELLNOMIN
      favor = get_favor_mo
     
    return  [1-(favor.to_f/(max).to_f),Shopkeeper_Favor::MINMIN].max
   end
  
  end
end


class Interpreter
  alias command_302_zcl2018114 command_302
  def command_302
    #向前检索注释，获取好感度上限
      com = @list[@index - 1]
    if com.code == 108
      /favormax(.*)/ =~ com.parameters[0]
    end
    #在唤出商店界面前标志是那个商人
    $game_temp.shopkeeper = [@map_id,@event_id]
    $game_temp.shopkeeper_favormax = !$1.nil? ? $1.to_i : 0
    command_302_zcl2018114
  end
  
  def get_favor
    return $game_system.get_favor([@map_id,@event_id])
  end
  
  def get_favor(vid)
   
   
    return ($game_variables[vid] = $game_system.get_favor([@map_id,@event_id]))
  end
  
  def up_favor(value)
    $game_system.up_favor([@map_id,@event_id],value)
  end
  
  def clear_favor
    $game_system.clear_favor([@map_id,@event_id])
  end
  
  def  set_favor(value)
    $game_system.set_favor([@map_id,@event_id],value)
  end
end



#修改商店的相关设定
class Scene_Shop
  attr_reader           :selling
  alias main_zcl_2018114 main
  
  def main
    @selling = false
    main_zcl_2018114
  end
  
  alias update_zcl_2018114 update
  def update
  @selling = @sell_window.active
  update_zcl_2018114
  end

  def deal_favor(gold)
     max = $game_temp.shopkeeper_favormax
    shopkeeper = $game_temp.shopkeeper
    value = [gold,max - $game_system.get_favor(shopkeeper)].min
    $game_system.up_favor(shopkeeper,value)
  end
  
  alias update_number_zcl2018114 update_number
  def update_number
    #存储玩家初始金钱
    gold = $game_party.gold
    update_number_zcl2018114
    #计算交易额金钱
    use = ($game_party.gold - gold).abs
    #根据交易额处理好感度
    deal_favor(use)
  end
end
