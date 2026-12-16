
actor = reset = interpreter = state = nil
eval(File.read('tmp/dragon-audit/test_dragon.rb'), binding, 'test_dragon.rb')
class MarshalNative
  def self._load(data); allocate; end
end
class Module
  def const_missing(name)
    const_set(name,Class.new(MarshalNative))
  end
end
class Color
  def self._load(data); new; end
end
module RPG
  class CommonEvent
    attr_reader :list
  end
  class EventCommand
    attr_reader :code, :indent, :parameters
  end
  class MoveRoute; end
  class MoveCommand; end
  class AudioFile; end
end
class Tone < MarshalNative; end
class Scene_Battle
  def status_window
    @status_window ||= Object.new.tap { |o| def o.refresh; end }
  end
end
class TestEnemy
  def hp=(value); @hp=[value,0].max; end
  attr_reader :damage, :damage_pop
  def reset_damage
    @damage={}; @damage_pop={}
  end
end
class Interpreter
  def operate_value(operation,operand_type,operand)
    value=operand_type==0 ? operand : $game_variables[operand]
    operation==0 ? value : -value
  end
  def iterate_battler(type,index)
    raise 'Wrong target type' unless type==0
    yield $game_troop.enemies[index]
  end
  def command_skip
    indent=@list[@index].indent
    @index+=1 while @index+1<@list.size && @list[@index+1].indent>indent
    true
  end
  def run_event(list)
    @list=list
    @index=0
    @branch={}
    while @index<@list.size
      cmd=@list[@index]
      @parameters=cmd.parameters
      case cmd.code
      when 111 then command_111
      when 122 then command_122
      when 355 then eval(@parameters[0])
      end
      @index+=1
    end
  end
end
load 'tmp/dragon-audit/native_event_methods.rb'
def $game_screen.update; end
$game_map=Object.new
def $game_map.need_refresh=(value); end
events=Marshal.load(File.binread('Data/CommonEvents.rxdata'))
before_checks=$checks
actor.armor4_id=293
actor.alive=true
$game_variables[14]=0
$触发公共事件的角色=actor
$game_troop.enemies.each(&:reset_damage)
reset.call({2=>[Input::B]})
interpreter.run_event(events[50].list)
check($game_variables[14]==50,'Event initializes experience to 50 on first trigger')
check($game_troop.enemies[1].hp>0,'Cancel leaves target alive')
hp=$game_troop.enemies[1].hp
reset.call({2=>[Input::C],8=>[Input::C],16=>[Input::C],24=>[Input::C]})
interpreter.run_event(events[50].list)
check($game_variables[14]==51,'Native event increases shared experience once')
check($game_troop.enemies[1].damage_pop['event']==true,'Actual event damage requests popup')
check($game_troop.enemies[1].hp==hp-$game_troop.enemies[1].damage['event'],'Actual command338 applies correct damage')
check([actor.at,actor.rt,actor.sp,actor.tp,actor.current_action]==state,'Event preserves resources and original action')
check(Graphics.frame_rate==120,'Event restores frame rate')
reset.call({2=>[Input::B]})
interpreter.run_event(events[50].list)
check($game_variables[14]==51,'Later cancellation does not reinitialize or add experience')
puts "PASS #{$checks-before_checks} actual public-event checks"

