#==============================================================================
# 以物易物（全局变量货币版）
# 改造自：以物易物 2011 01 21 zunk
# 使用全局变量作为货币，兼容词缀装备
#==============================================================================

# 使用方法：
# $scene = Scene_Barter.new(商店编号, 全局变量ID, 买卖状况)
#
# 其中：
#   商店编号：与真实商店共用
#   全局变量ID：用作货币的全局变量编号（如 1 表示 $game_variables[1]）
#   买卖状况：0=可买卖，1=只买，2=只卖
#
# 例：
#   $scene = Scene_Barter.new(5, 10, 2)
#   打开第5号商店，使用 $game_variables[10] 作为货币，只允许卖东西
#==============================================================================

#==============================================================================
# ■ 汇率配置
#==============================================================================
module BarterConfig
  # ★ 1单位货币 = 200G 的购买力 ★
  # 物品价格 ÷ 200 = 需要的货币数量
  EXCHANGE_RATE = 200
  
  # 卖出价格倍率（0.5 = 半价卖出）
  SELL_RATE = 0.5
end

class Scene_Barter
  def initialize(shop_number, var_id, sell_flag = 0)
    @shop_now = shop_number
    @var_id = var_id         # 全局变量ID
    @sell_flag = sell_flag
  end

  # ★ 获取购买价格（向上取整）★
  def get_price(item)
    return 0 if item.nil?
    return (item.price.to_f / BarterConfig::EXCHANGE_RATE).ceil
  end
  
  # ★ 获取卖出价格（向上取整）★
  def get_sell_price(item)
    return 0 if item.nil?
    return (item.price.to_f * BarterConfig::SELL_RATE / BarterConfig::EXCHANGE_RATE).ceil
  end

  def main
    @bg_sprite = BG_Sprite.new([""])
    @diamond_sprite = BG_Sprite.new([""])
    @diamond_sprite.x = 368
    @diamond_sprite.y = 44
    @diamond_sprite.z = 9999

    @help_window = Window_Help.new

    @command_window = Window_ShopCommand.new
    case @sell_flag
    when 1
      @command_window.disable_item(1)
      @command_window.refresh
    when 2
      @command_window.disable_item(0)
      @command_window.refresh
    end

    # ★ 货币窗口：显示全局变量值 ★
    @gold_window = Window_VarGold.new(@var_id)
    @gold_window.x = 480
    @gold_window.y = 64
    @gold_window.width = 160

    @dummy_window = Window_Base.new(0, 128, 640, 352)

    # ★ 购买窗口：传入变量ID和汇率 ★
    @buy_window = Window_BarterBuy_Var.new($game_system.goods[@shop_now], @var_id)
    @buy_window.active = false
    @buy_window.visible = false
    @buy_window.help_window = @help_window

    # ★ 卖出窗口：传入变量ID ★
    @sell_window = Window_BarterSell_Var.new(@var_id)
    @sell_window.active = false
    @sell_window.visible = false
    @sell_window.help_window = @help_window

    # ★ 数量输入窗口：传入变量ID ★
    @number_window = Window_BarterNumber_Var.new(@var_id)
    @number_window.active = false
    @number_window.visible = false

    @status_window = Window_ShopStatus.new
    @status_window.visible = false

    Graphics.transition
    loop do
      Graphics.update
      Input.update
      Screen.check_input
      update
      if $scene != self
        break
      end
    end
    Graphics.freeze

    @help_window.dispose
    @command_window.dispose
    @gold_window.dispose
    @dummy_window.dispose
    @buy_window.dispose
    @sell_window.dispose
    @number_window.dispose
    @status_window.dispose
    @bg_sprite.dispose
    @diamond_sprite.dispose
  end

  def update
    @help_window.update
    @command_window.update
    @gold_window.update
    @dummy_window.update
    @buy_window.update
    @sell_window.update
    @number_window.update
    @status_window.update
    @bg_sprite.update

    if @command_window.active
      update_command
      return
    end
    if @buy_window.active
      update_buy
      return
    end
    if @sell_window.active
      update_sell
      return
    end
    if @number_window.active
      update_number
      return
    end
  end

  def update_command
    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      $scene = Scene_Map.new
      return
    end

    if Input.trigger?(Input::C)
      case @command_window.index
      when 0  # 购买
        if @sell_flag == 2
          $game_system.se_play($data_system.buzzer_se)
          return
        end
        $game_system.se_play($data_system.decision_se)
        @command_window.active = false
        @dummy_window.visible = false
        @buy_window.active = true
        @buy_window.visible = true
        @buy_window.refresh
        @status_window.visible = true
      when 1  # 卖出
        if @sell_flag == 1
          $game_system.se_play($data_system.buzzer_se)
          return
        end
        $game_system.se_play($data_system.decision_se)
        @command_window.active = false
        @dummy_window.visible = false
        @sell_window.active = true
        @sell_window.visible = true
        @sell_window.refresh
      when 2  # 取消
        $game_system.se_play($data_system.decision_se)
        $scene = Scene_Map.new
      end
      return
    end
  end

  def update_buy
    @status_window.item = @buy_window.item

    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      @command_window.active = true
      @dummy_window.visible = true
      @buy_window.active = false
      @buy_window.visible = false
      @status_window.visible = false
      @status_window.item = nil
      @help_window.set_text("")
      return
    end

    if Input.trigger?(Input::C)
      @item = @buy_window.item
      
      # ★ 获取换算后的价格 ★
      price = get_price(@item)

      # ★ 检查货币是否足够（全局变量值）★
      if @item == nil or price > $game_variables[@var_id]
        $game_system.se_play($data_system.buzzer_se)
        return
      end

      case @item
      when RPG::Item
        number = $game_party.item_number(@item.id)
      when RPG::Weapon
        number = $game_party.weapon_number(@item.id)
      when RPG::Armor
        number = $game_party.armor_number(@item.id)
      end

      if number == 99
        $game_system.se_play($data_system.buzzer_se)
        return
      end

      $game_system.se_play($data_system.decision_se)

      # ★ 计算可购买数量（基于全局变量和换算后的价格）★
      max = price == 0 ? 99 : $game_variables[@var_id] / price
      max = [[max, 99 - number].min, @buy_window.item_number].min

      @buy_window.active = false
      @buy_window.visible = false
      @number_window.set(@item, max, price)
      @number_window.active = true
      @number_window.visible = true
    end
  end

  def update_sell
    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      @command_window.active = true
      @dummy_window.visible = true
      @sell_window.active = false
      @sell_window.visible = false
      @status_window.item = nil
      @help_window.set_text("")
      return
    end

    if Input.trigger?(Input::C)
      @item = @sell_window.item
      @status_window.item = @item

      # ★ 获取换算后的卖出价格 ★
      sell_price = get_sell_price(@item)

      # ★ 安全判断 options ★
      is_soldout = false
      if @item.respond_to?(:options)
        is_soldout = (sell_price == 0 or @item.options.include?("s"))
      else
        is_soldout = (sell_price == 0)
      end

      if @item == nil or is_soldout or $game_variables[@var_id] >= 99
        $game_system.se_play($data_system.buzzer_se)
        return
      end

      $game_system.se_play($data_system.decision_se)

      case @item
      when RPG::Item
        number = $game_party.item_number(@item.id)
      when RPG::Weapon
        number = $game_party.weapon_number(@item.id)
      when RPG::Armor
        number = $game_party.armor_number(@item.id)
      end

      # ★ 计算可卖出数量（受全局变量上限99限制）★
      if sell_price == 0
        max = number
      else
        max = (99 - $game_variables[@var_id]) / sell_price
        max = [max, number].min
      end
      max = 1 if max < 1

      @sell_window.active = false
      @sell_window.visible = false
      @number_window.set(@item, max, sell_price)
      @number_window.active = true
      @number_window.visible = true
      @status_window.visible = true
    end
  end

  def update_number
    if Input.trigger?(Input::B)
      $game_system.se_play($data_system.cancel_se)
      @number_window.active = false
      @number_window.visible = false

      case @command_window.index
      when 0
        @buy_window.active = true
        @buy_window.visible = true
      when 1
        @sell_window.active = true
        @sell_window.visible = true
        @status_window.visible = false
      end
      return
    end

    if Input.trigger?(Input::C)
      $game_system.se_play($data_system.shop_se)
      @number_window.active = false
      @number_window.visible = false

      case @command_window.index
      when 0  # 购买
        temp = 0

        # ★ 获取换算后的价格 ★
        price = get_price(@item)

        # ★ 扣除全局变量 ★
        $game_variables[@var_id] -= @number_window.number * price

        case @item
        when RPG::Item
          $game_party.gain_item(@item.id, @number_window.number)
        when RPG::Weapon
          $game_party.gain_weapon(@item.id, @number_window.number)
          temp = 1
        when RPG::Armor
          $game_party.gain_armor(@item.id, @number_window.number)
          temp = 2
        end

        goods_del(temp, @item.id, @number_window.number)

        @buy_window = Window_BarterBuy_Var.new($game_system.goods[@shop_now], @var_id)
        @buy_window.help_window = @help_window
        @gold_window.refresh
        @buy_window.refresh
        @status_window.refresh

        @buy_window.active = true
        @buy_window.visible = true

      when 1  # 卖出
        # ★ 获取换算后的卖出价格 ★
        sell_price = get_sell_price(@item)

        # ★ 增加全局变量 ★
        $game_variables[@var_id] += @number_window.number * sell_price

        case @item
        when RPG::Item
          $game_party.lose_item(@item.id, @number_window.number)
        when RPG::Weapon
          $game_party.lose_weapon(@item.id, @number_window.number)
          temp = 1
        when RPG::Armor
          $game_party.lose_armor(@item.id, @number_window.number)
          temp = 2
        end

        goods_del(temp, @item.id, -@number_window.number)

        @buy_window = Window_BarterBuy_Var.new($game_system.goods[@shop_now], @var_id)
        @buy_window.active = false
        @buy_window.visible = false
        @buy_window.help_window = @help_window
        @gold_window.refresh
        @sell_window.refresh
        @status_window.refresh

        @sell_window.active = true
        @sell_window.visible = true
        @status_window.visible = false
      end
      return
    end
  end

  def goods_del(kind, id, delnumber)
    dl = delnumber
    for dt in $game_system.goods[@shop_now]
      if (dt[0] == kind) and (dt[1] == id)
        dt[2] -= dl
        dt[2] = [dt[2], 99].min
        if dt[2] == 0
          $game_system.goods[@shop_now].delete(dt)
        end
        return
      end
    end
    $game_system.goods[@shop_now].push([kind, id, -delnumber])
  end
end

#==============================================================================
# ■ Window_VarGold - 显示全局变量货币窗口
#==============================================================================
class Window_VarGold < Window_Base
  def initialize(var_id)
    super(0, 0, 640, 64)
    self.contents = Bitmap.new(width - 32, height - 32)
    @var_id = var_id
    @name = "魔晶石"  # 可自定义名称
    refresh
  end

  def refresh
    self.contents.clear
    self.contents.font.color = normal_color
    self.contents.draw_text(4, 0, 120, 32, $game_variables[@var_id].to_s, 2)
    self.contents.font.color = system_color
    self.contents.draw_text(124, 0, 120, 32, @name, 2)
  end
end

#==============================================================================
# ■ Window_BarterBuy_Var - 购买窗口
#==============================================================================
class Window_BarterBuy_Var < Window_Selectable
  attr_accessor :shop_goods

  def initialize(shop_goods, var_id)
    super(0, 128, 368, 352)
    @shop_goods = shop_goods
    @var_id = var_id
    refresh
    self.index = 0
  end

  def item
    return @data[self.index]
  end

  def item_number
    return @data_number[self.index]
  end

  # ★ 获取换算后的购买价格 ★
  def get_price(item)
    return 0 if item.nil?
    return (item.price.to_f / BarterConfig::EXCHANGE_RATE).ceil
  end

  def refresh
    if self.contents != nil
      self.contents.dispose
      self.contents = nil
    end
    @data = []
    @data_number = []

    for goods_item in @shop_goods
      case goods_item[0]
      when 0
        item = $data_items[goods_item[1]]
      when 1
        item = $data_weapons[goods_item[1]]
      when 2
        item = $data_armors[goods_item[1]]
      end

      # ★ 安全判断 options ★
      if item != nil and goods_item[2] > 0
        is_banned = false
        if item.respond_to?(:options)
          is_banned = true if item.options.include?("b")
        end
        if not is_banned
          @data.push(item)
          @data_number.push(goods_item[2])
        end
      end
    end

    @item_max = @data.size
    if @item_max > 0
      self.contents = Bitmap.new(width - 32, row_max * 32)
      for i in 0...@item_max
        draw_item(i)
      end
    end
  end

  def draw_item(index)
    item = @data[index]

    case item
    when RPG::Item
      number = $game_party.item_number(item.id)
    when RPG::Weapon
      number = $game_party.weapon_number(item.id)
    when RPG::Armor
      number = $game_party.armor_number(item.id)
    end

    # ★ 获取换算后的价格 ★
    price = get_price(item)

    # ★ 使用全局变量值判断 ★
    if price <= $game_variables[@var_id] and number < 99
      self.contents.font.color = normal_color
    else
      self.contents.font.color = disabled_color
    end

    x = 4
    y = index * 32
    rect = Rect.new(x, y, self.width - 32, 32)
    self.contents.fill_rect(rect, Color.new(0, 0, 0, 0))
    bitmap = RPG::Cache.icon(item.icon_name)
    opacity = self.contents.font.color == normal_color ? 255 : 128
    self.contents.blt(x, y + 4, bitmap, Rect.new(0, 0, 24, 24), opacity)
    self.contents.draw_text(x + 28, y, 212, 32, item.name, 0)
    self.contents.draw_text(x + 240, y, 88, 32, "剩     ", 2)
    self.contents.draw_text(x + 240, y, 88, 32, @data_number[index].to_s, 2)
    # ★ 显示换算后的价格 ★
    self.contents.draw_text(x + 180, y, 88, 32, price.to_s, 2)
  end

  def update_help
    @help_window.set_text(self.item == nil ? "" : self.item.description)
  end
end

#==============================================================================
# ■ Window_BarterSell_Var - 卖出窗口
#==============================================================================
class Window_BarterSell_Var < Window_Selectable
  def initialize(var_id)
    super(0, 128, 640, 352)
    @var_id = var_id
    @column_max = 2
    refresh
    self.index = 0
  end

  def item
    return @data[self.index]
  end

  # ★ 获取换算后的卖出价格 ★
  def get_sell_price(item)
    return 0 if item.nil?
    return (item.price.to_f * BarterConfig::SELL_RATE / BarterConfig::EXCHANGE_RATE).ceil
  end

  def refresh
    if self.contents != nil
      self.contents.dispose
      self.contents = nil
    end
    @data = []

    for i in 1...$data_items.size
      if $game_party.item_number(i) >= 1
        @data.push($data_items[i])
      end
    end
    for i in 1...$data_weapons.size
      if $game_party.weapon_number(i) > 0
        @data.push($data_weapons[i])
      end
    end
    for i in 1...$data_armors.size
      if $game_party.armor_number(i) > 0
        # ★ 过滤词缀装备 ★
        if $game_system.respond_to?(:is_affix_armor?)
          next if $game_system.is_affix_armor?(i)
        end
        @data.push($data_armors[i])
      end
    end

    @item_max = @data.size
    if @item_max > 0
      self.contents = Bitmap.new(width - 32, row_max * 32)
      for i in 0...@item_max
        draw_item(i)
      end
    end
  end

  def draw_item(index)
    item = @data[index]
    return if item.nil?

    case item
    when RPG::Item
      number = $game_party.item_number(item.id)
    when RPG::Weapon
      number = $game_party.weapon_number(item.id)
    when RPG::Armor
      number = $game_party.armor_number(item.id)
    end

    # ★ 获取换算后的卖出价格 ★
    sell_price = get_sell_price(item)

    # ★ 安全判断 options ★
    can_sell = false
    if item.respond_to?(:options)
      can_sell = (sell_price > 0 and not item.options.include?("s") and $game_variables[@var_id] < 99)
    else
      can_sell = (sell_price > 0 and $game_variables[@var_id] < 99)
    end

    if can_sell
      self.contents.font.color = normal_color
    else
      self.contents.font.color = disabled_color
    end

    x = 4 + index % 2 * (288 + 32)
    y = index / 2 * 32
    rect = Rect.new(x, y, self.width / @column_max - 32, 32)
    self.contents.fill_rect(rect, Color.new(0, 0, 0, 0))
    bitmap = RPG::Cache.icon(item.icon_name)
    opacity = self.contents.font.color == normal_color ? 255 : 128
    self.contents.blt(x, y + 4, bitmap, Rect.new(0, 0, 24, 24), opacity)
    self.contents.draw_text(x + 28, y, 212, 32, item.name, 0)
    self.contents.draw_text(x + 220, y, 16, 32, ":", 1)
    self.contents.draw_text(x + 232, y, 48, 32, number.to_s, 2)
  end

  def update_help
    @help_window.set_text(self.item == nil ? "" : self.item.description)
  end
end

#==============================================================================
# ■ Window_BarterNumber_Var - 数量输入窗口
#==============================================================================
class Window_BarterNumber_Var < Window_Base
  def initialize(var_id)
    super(0, 128, 368, 352)
    self.contents = Bitmap.new(width - 32, height - 32)
    @var_id = var_id
    @item = nil
    @max = 1
    @price = 0
    @number = 1
  end

  def set(item, max, price)
    @item = item
    @max = max
    @price = price
    @number = 1
    refresh
  end

  def number
    return @number
  end

  def refresh
    self.contents.clear
    draw_item_name(@item, 4, 96)
    self.contents.font.color = normal_color
    self.contents.draw_text(272, 96, 32, 32, "×")
    self.contents.draw_text(308, 96, 24, 32, @number.to_s, 2)
    self.cursor_rect.set(304, 96, 32, 32)

    domination = "魔晶石"
    cx = contents.text_size(domination).width
    total_price = @price * @number
    self.contents.font.color = normal_color
    self.contents.draw_text(4, 160, 328 - cx - 2, 32, total_price.to_s, 2)
    self.contents.font.color = system_color
    self.contents.draw_text(332 - cx, 160, cx, 32, domination, 2)
  end

  def update
    super
    if self.active
      if Input.repeat?(Input::RIGHT) and @number < @max
        $game_system.se_play($data_system.cursor_se)
        @number += 1
        refresh
      end
      if Input.repeat?(Input::LEFT) and @number > 1
        $game_system.se_play($data_system.cursor_se)
        @number -= 1
        refresh
      end
      if Input.repeat?(Input::UP) and @number < @max
        $game_system.se_play($data_system.cursor_se)
        @number = [@number + 10, @max].min
        refresh
      end
      if Input.repeat?(Input::DOWN) and @number > 1
        $game_system.se_play($data_system.cursor_se)
        @number = [@number - 10, 1].max
        refresh
      end
    end
  end
end