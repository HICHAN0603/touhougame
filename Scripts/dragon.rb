#==============================================================================
# dragon - 蓝格怪衣的龙飙
#------------------------------------------------------------------------------
# 放在 Main 前。公共事件50调用 dragon_start，再在 dragon_ready? 分支中
# 调用 dragon_damage。经验初始化、经验增长都放在公共事件50中修改。
# 装备293每逢全局第7、14、21……回合，在装备者行动结束后加入事件队列。
# 变量14是全队共享经验。伤害上限为经验乘2，最高9999。
# 293使用数据库既有的饰品栏类型，各职业的可装备列表由数据库配置。
#
# 操作：左右选敌，确定进入数字窗口。由个位开始逐位按确定，取消可放弃。
# 伤害复用本工程 Interpreter#command_338（事件“伤害处理”）。
# 龙飙只刷新画面和自身窗口，不调用 Scene_Battle#update，因此暂停AT、
# 咏唱、强制行动、追击和原菜单输入。不会改动角色原本的行动。
# 位图通过RPG::Cache共享，窗口释放时只释放自身contents。
#==============================================================================
module Dragon
  ARMOR_ID = 293
  COMMON_EVENT_ID = 50
  EXPERIENCE_VARIABLE = 14
  TURN_INTERVAL = 7
  FIRST_TURN = 7
  DAMAGE_MULTIPLIER = 2
  MAX_DAMAGE = 9999
  ROLL_FRAMES = 4
  INPUT_FRAME_RATE = 60
  LEVER_PICTURE = "Dragon/lever"
  NUMBER_PICTURE = "Dragon/numbers"
  WINDOWSKIN = "Dragon_Wish"
  ROLL_SOUND = "Audio/SE/Dragon_Number"
  HIT_SOUND = "Audio/SE/Dragon_Hit"

  def self.equipped?(actor)
    return false unless actor.is_a?(Game_Actor)
    return [actor.armor1_id, actor.armor2_id, actor.armor3_id,
            actor.armor4_id].include?(ARMOR_ID)
  end

  def self.available?(actor)
    return false unless $scene.is_a?(Scene_Battle) && $game_temp.in_battle
    return false unless $game_party.actors.include?(actor)
    return false unless actor.exist? && actor.movable?
    return false unless equipped?(actor)
    return false if $game_temp.battle_abort || $game_temp.gameover
    return $game_troop.enemies.any? { |enemy| enemy.exist? }
  end

  def self.sound(path)
    # 本工程 Audio.se_play 已统一处理设置菜单中的音效音量。
    Audio.se_play(path, 100, 100)
  end

  # 每一位的上限都要扣掉已经锁定的低位，避免组合值超过总上限。
  class Digits
    attr_reader :limit, :places, :stage, :value, :current
    def initialize(experience)
      @limit = [[experience.to_i * DAMAGE_MULTIPLIER, 0].max, MAX_DAMAGE].min
      @places = @limit.to_s.size
      @stage = 0
      @value = 0
      @current = 0
    end

    def maximum
      return 0 if complete?
      return [9, (@limit - @value) / (10 ** @stage)].min
    end

    def advance
      return if complete?
      @current = (@current + 1) % (maximum + 1)
    end

    def confirm
      return if complete?
      @value += @current * (10 ** @stage)
      @current = 0
      @stage += 1
    end

    def complete?
      return @stage >= @places
    end

    def digit(place)
      return @current if place == @stage && !complete?
      return @value / (10 ** place) % 10
    end
  end

  class Session
    def initialize(scene, actor)
      @scene = scene
      @actor = actor
    end

    def run
      return nil unless Dragon.available?(@actor)
      @help = Window_Help.new
      @help.z = 20000
      @info = Window_Base.new(80, 300, 480, 96)
      @info.contents = Bitmap.new(448, 64)
      @info.z = 20000
      @info.contents.font.size = 20
      @arrow = Arrow_Enemy.new(@scene.spriteset.viewport1)
      @arrow.z = 19000
      draw_info("左右选择目标，确定开始龙飙", "取消键可以放弃本次触发")
      loop do
        return nil unless valid?
        frame
        @arrow.update
        target = @arrow.enemy
        @help.set_text(@actor.name + " · 龙飙  /  " + target.name)
        if Input.trigger?(Input::B)
          $game_system.se_play($data_system.cancel_se)
          return nil
        end
        if Input.trigger?(Input::C)
          $game_system.se_play($data_system.decision_se)
          break
        end
      end
      @target = @arrow.enemy
      @arrow.dispose
      @arrow = nil
      digits = Digits.new($game_variables[EXPERIENCE_VARIABLE])
      @number = Window_Dragon.new(digits)
      draw_info("按确定逐位锁定数字，从个位开始",
                "本次伤害上限 " + digits.limit.to_s + "，取消键放弃")
      elapsed = 0
      loop do
        return nil unless valid? && @target.exist?
        frame
        elapsed += 1
        if elapsed >= ROLL_FRAMES
          elapsed = 0
          digits.advance
          Dragon.sound(ROLL_SOUND)
        end
        @number.update
        if Input.trigger?(Input::B)
          $game_system.se_play($data_system.cancel_se)
          return nil
        end
        if Input.trigger?(Input::C)
          digits.confirm
          @number.confirm_flash
          $game_system.se_play($data_system.decision_se)
        end
        @number.refresh
        break if digits.complete?
      end
      return {:actor => @actor, :target => @target, :damage => digits.value}
    ensure
      [@arrow, @number, @help, @info].each do |object|
        object.dispose if object && !object.disposed?
      end
    end

    def valid?
      return $scene.equal?(@scene) && Dragon.available?(@actor)
    end

    def frame
      Graphics.update
      Input.update
      $game_screen.update
      @scene.spriteset.update
      @help.update
      @info.update
    end

    def draw_info(first, second)
      @info.contents.clear
      @info.contents.draw_text(0, 0, 448, 32, first, 1)
      @info.contents.draw_text(0, 32, 448, 32, second, 1)
    end
  end

  def self.play(actor)
    return nil unless available?(actor)
    old_rate = Graphics.frame_rate
    Graphics.frame_rate = INPUT_FRAME_RATE
    begin
      return Session.new($scene, actor).run
    ensure
      Graphics.frame_rate = old_rate
      # 不把小游戏最后一次确定输入带入随后恢复的战斗菜单。
      Input.update
      Graphics.frame_reset
    end
  end
end

class Window_Dragon < Window_Base
  def initialize(digits)
    super(232, 100, 176, 112)
    self.contents = Bitmap.new(144, 80)
    self.windowskin = RPG::Cache.windowskin(Dragon::WINDOWSKIN)
    self.z = 20000
    @digits = digits
    @flash_frames = 0
    @lever = RPG::Cache.picture(Dragon::LEVER_PICTURE)
    @numbers = RPG::Cache.picture(Dragon::NUMBER_PICTURE)
    refresh
  end

  def confirm_flash
    @flash_frames = 6
  end

  def update
    super
    @flash_frames -= 1 if @flash_frames > 0
  end

  def refresh
    self.contents.clear
    width = @lever.width / 2
    source = Rect.new(@flash_frames > 0 ? width : 0, 0, width, @lever.height)
    self.contents.blt(0, 0, @lever, source)
    digit_width = @numbers.width / 10
    for place in 0...@digits.places
      x = 74 - place * 12
      source = Rect.new(@digits.digit(place) * digit_width, 0,
                        digit_width, @numbers.height)
      self.contents.blt(x, 38, @numbers, source)
    end
    unless @digits.complete?
      x = 74 - @digits.stage * 12
      self.contents.fill_rect(x, 56, digit_width, 2, Color.new(255, 220, 96))
    end
  end
end

class Interpreter
  # 由公共事件50调用。结果只保存在当前解释器，经验仍由事件指令操作。
  def dragon_start
    @dragon_result = nil
    @dragon_result = Dragon.play($触发公共事件的角色)
    return true
  end

  def dragon_ready?
    return false unless @dragon_result
    return false unless Dragon.available?(@dragon_result[:actor])
    return @dragon_result[:target].exist?
  end

  def dragon_damage
    return false unless dragon_ready?
    result = @dragon_result
    @dragon_result = nil
    index = $game_troop.enemies.index(result[:target])
    return false if index.nil?
    old_parameters = @parameters
    begin
      # 本工程“伤害处理”：0=敌人，目标索引，0=常量，伤害数值。
      @parameters = [0, index, 0, result[:damage]]
      command_338
      Dragon.sound(Dragon::HIT_SOUND)
      $game_screen.start_flash(Color.new(255, 255, 255, 255), 10)
    ensure
      @parameters = old_parameters
    end
    return true
  end
end

# 配置集中在本段，不改写原有公共事件触发段。
$装备触发公共事件[[false, Dragon::ARMOR_ID]] =
  [Dragon::COMMON_EVENT_ID, Dragon::TURN_INTERVAL, Dragon::FIRST_TURN]

