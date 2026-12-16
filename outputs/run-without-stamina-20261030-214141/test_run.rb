require 'ostruct'
require 'digest'
require 'zlib'

def assert(value, message)
  raise message unless value
  $checks += 1
end
$checks = 0

# Stand-ins for RGSS native objects allow read-only Marshal validation.
class MarshalNative
  def self._load(data)
    allocate
  end
end
class Module
  def const_missing(name)
    const_set(name, Class.new(MarshalNative))
  end
end
class Game_Player
  attr_accessor :test_event_start
  def initialize
    @character_name = 'chara_marisa'
    @move_speed = 4
    @move_route_forcing = false
  end
  def update
    @test_first_step_speed = @move_speed
    $game_system.map_interpreter.running = true if @test_event_start
  end
  def moving?
    Input.dir4 != 0
  end
end
module Input
  SHIFT = 16
  class << self
    attr_accessor :held, :dir4
    def press?(key)
      held
    end
  end
end
packed_scripts = Marshal.load(File.binread('Data/Scripts.rxdata'))
installed_run = Zlib::Inflate.inflate(packed_scripts[258][2])
assert(installed_run == File.binread('Scripts/Map_Run.rb'), 'Installed run source matches')
eval(installed_run.force_encoding('UTF-8'), TOPLEVEL_BINDING, 'Data/Scripts.rxdata:258')

class TestInterpreter
  attr_accessor :running
  def running?
    @running
  end
end
def reset_world
  $game_system = OpenStruct.new(:map_interpreter => TestInterpreter.new)
  $game_temp = OpenStruct.new(:message_window_showing => false)
  $game_switches = []
  Input.held = false
  Input.dir4 = 2
end
def speed(player)
  player.instance_variable_get(:@move_speed)
end
def graphic(player)
  player.instance_variable_get(:@character_name)
end
reset_world
p = Game_Player.new
p.update
assert(speed(p) == 4 && !p.is_running, 'Walk without Shift')
Input.held = true
p.update
assert(speed(p) == 5 && p.is_running, 'Hold Shift to run')
assert(p.instance_variable_get(:@test_first_step_speed) == 5, 'First step runs immediately')
assert(graphic(p) == 'chara_marisa_run', 'Run graphic')
1000.times { p.update }
assert(p.is_running && p.stamina == 100, 'Unlimited running without consumption')
Input.held = false
p.update
assert(speed(p) == 4 && graphic(p) == 'chara_marisa', 'Release restores walking')
p.instance_variable_set(:@stamina, 0)
p.instance_variable_set(:@recover_delay_count, 120)
Input.held = true
p.update
assert(p.is_running, 'Exhausted legacy save can run immediately')
p.consume_stamina(1000)
assert(p.is_running, 'Legacy consume API cannot stop running')
Input.dir4 = 0
p.update
assert(!p.is_running && graphic(p) == 'chara_marisa', 'Idle uses walking graphic')
Input.dir4 = 2
p.update
assert(p.is_running, 'Held Shift resumes after idle')
$game_system.map_interpreter.running = true
p.update
assert(!p.is_running && speed(p) == 4, 'Event stops running')
p.instance_variable_set(:@move_speed, 3)
p.update
assert(speed(p) == 3, 'Event speed stays under event control')
$game_system.map_interpreter.running = false
p.update
assert(p.is_running, 'Held Shift resumes after event')
p.instance_variable_set(:@move_route_forcing, true)
p.instance_variable_set(:@move_speed, 2)
p.update
assert(!p.is_running && speed(p) == 2, 'Forced route speed preserved')
p.instance_variable_set(:@move_route_forcing, false)
$game_temp.message_window_showing = true
p.update
assert(!p.is_running, 'Dialogue blocks running')
$game_temp.message_window_showing = false
$game_switches[171] = true
p.update
assert(!p.is_running, 'Bullet mode run exclusion preserved')
$game_switches[171] = false
p.test_event_start = true
p.update
assert(!p.is_running, 'Event starting during update stops running same frame')
reset_world
p = Game_Player.allocate
p.instance_variable_set(:@character_name, 'chara_marisa')
p.update
assert(speed(p) == 4 && p.stamina == 100, 'Pre-stamina save initializes missing fields')
Input.held = true
p.update
assert(p.is_running, 'Pre-stamina save runs')

files = Dir['Save/*.rxdata'].sort
hashes = files.map { |f| Digest::SHA256.file(f).hexdigest }
files.each do |file|
  objects = []
  File.open(file, 'rb') do |io|
    until io.eof?
      position = io.pos
      begin
        objects << Marshal.load(io)
      rescue ArgumentError => error
        raise unless error.message =~ /undefined class\/module ([\w:]+)/
        $1.split('::').reject(&:empty?).inject(Object) { |owner, name| owner.const_get(name) }
        io.pos = position
        retry
      end
    end
  end
  player = objects.find { |o| o.is_a?(Game_Player) }
  assert(!player.nil?, "Player present in #{file}")
  reset_world
  # Exercise the original serialized player without invoking constructors.
  player.instance_variable_set(:@move_route_forcing, false)
  player.instance_variable_set(:@event_run_lock, false)
  player.update
  assert(!player.is_running && speed(player) == 4, "Legacy release: #{file}")
  Input.held = true
  player.update
  assert(player.is_running && speed(player) == 5, "Legacy run: #{file}")
end
assert(hashes == files.map { |f| Digest::SHA256.file(f).hexdigest }, 'Save files unchanged')
scene = Zlib::Inflate.inflate(packed_scripts[78][2]).force_encoding('UTF-8')
assert(scene.b == File.binread('Scripts/Scene_Map.rb'), 'Installed map source matches')
assert(!scene.include?('Sprite_Stamina.new') && !scene.include?('@stamina_sprite.update'), 'No stamina HUD creation/update')
packed_scripts.each_with_index do |row, index|
  code = Zlib::Inflate.inflate(row[2])
  assert(!code.include?('Sprite_Stamina.new') && !code.include?('@stamina -=') && !code.include?('return @stamina > 0'), "No remaining stamina logic in slot #{index}")
end
RubyVM::InstructionSequence.compile(scene)
puts "PASS: #{$checks} checks; #{files.size} existing saves read and exercised; save hashes unchanged."
