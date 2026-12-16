require 'ostruct'
require 'digest'
require 'zlib'

def check(value, message)
  raise message unless value
  $checks += 1
end
$checks = 0
class Rect
  def initialize(*args); end
end
class Color
  def initialize(*args); end
end
class Bitmap
  attr_reader :width, :height
  def initialize(width=144, height=80)
    @width, @height = width, height
  end
  def clear; end
  def blt(*args); end
  def fill_rect(*args); end
  def draw_text(*args); end
  def font; @font ||= OpenStruct.new; end
end
class Window_Base
  attr_accessor :contents, :windowskin, :z
  def initialize(*args); @disposed=false; end
  def disposed?; @disposed; end
  def dispose; @disposed=true; end
  def update; end
end
class Window_Help < Window_Base
  def set_text(*args); end
end
module RPG
  module Cache
    def self.picture(name)
      name.include?('lever') ? Bitmap.new(288,80) : Bitmap.new(120,16)
    end
    def self.windowskin(name); Bitmap.new(192,128); end
  end
end
module Audio
  def self.se_play(*args); end
end
module Graphics
  class << self
    attr_accessor :frame_rate, :frames
    def update; self.frames += 1; end
    def frame_reset; end
  end
end
module Input
  C=1; B=2; LEFT=3; RIGHT=4
  class << self
    attr_accessor :schedule, :frame
    def update; self.frame += 1; end
    def trigger?(key); (schedule[frame] || []).include?(key); end
  end
end
class Scene_Battle
  attr_reader :spriteset, :calls
  def initialize
    @calls=0
    @spriteset=OpenStruct.new(:viewport1=>nil)
    def @spriteset.update; end
  end
  def update
    @calls+=1
    raise 'Battle update must stay suspended'
  end
end
class Game_Actor
  attr_accessor :armor1_id, :armor2_id, :armor3_id, :armor4_id, :name, :alive,
                :at, :rt, :sp, :tp, :current_action
  def initialize
    @armor1_id=@armor2_id=@armor3_id=0
    @armor4_id=293
    @name='测试角色'
    @alive=true
    @at=123; @rt=456; @sp=789; @tp=12; @current_action=Object.new
  end
  def exist?; alive; end
  def movable?; alive; end
end
class TestEnemy
  attr_accessor :hp, :name
  def initialize(name,hp); @name=name; @hp=hp; end
  def exist?; hp>0; end
end
class Arrow_Enemy
  attr_accessor :z
  def initialize(viewport); @disposed=false; end
  def enemy; $game_troop.enemies.find(&:exist?); end
  def disposed?; @disposed; end
  def dispose; @disposed=true; end
  def update; end
end
class Interpreter
  attr_reader :seen_parameters
  def command_338
    @seen_parameters=@parameters.dup
    target=$game_troop.enemies[@parameters[1]]
    target.hp=[target.hp-@parameters[3],0].max
    true
  end
end
$装备触发公共事件={}
load 'Scripts/dragon.rb'
check($装备触发公共事件[[false,293]]==[50,7,7], 'Equipment trigger mapping')

# Enumerate every possible stopped combination, including former boundary bugs.
[0,1,5,50,120,500,501,1000,5000].each do |experience|
  model=Dragon::Digits.new(experience)
  values=[]
  visit=lambda do |digits|
    if digits.complete?
      values << digits.value
      next
    end
    (digits.maximum+1).times do |step|
      copy=Marshal.load(Marshal.dump(digits))
      step.times { copy.advance }
      copy.confirm
      visit.call(copy)
    end
  end
  visit.call(model)
  check(values.sort==(0..model.limit).to_a, "Digit range at experience #{experience}")
end

actor=Game_Actor.new
$game_party=OpenStruct.new(:actors=>[actor])
$game_troop=OpenStruct.new(:enemies=>[TestEnemy.new('已死亡',0),TestEnemy.new('目标',10000)])
$game_temp=OpenStruct.new(:in_battle=>true,:gameover=>false,:battle_abort=>false)
$game_system=OpenStruct.new(:decision_se=>nil,:cancel_se=>nil)
$data_system=OpenStruct.new(:decision_se=>nil,:cancel_se=>nil)
def $game_system.se_play(*args); end
$game_screen=Object.new
def $game_screen.update; end
def $game_screen.start_flash(*args); end
$game_variables=Hash.new(0)
$game_variables[14]=50
$触发公共事件的角色=actor

reset=lambda do |schedule|
  $scene=Scene_Battle.new
  Graphics.frame_rate=120
  Graphics.frames=0
  Input.frame=0
  Input.schedule=schedule
end
state=[actor.at,actor.rt,actor.sp,actor.tp,actor.current_action]
reset.call({2=>[Input::C],8=>[Input::C],16=>[Input::C],24=>[Input::C]})
interpreter=Interpreter.new
sentinel=[1,2,3]
interpreter.instance_variable_set(:@parameters,sentinel)
interpreter.dragon_start
check(interpreter.dragon_ready?, 'Completed operation has result')
result=interpreter.instance_variable_get(:@dragon_result)
check(result[:damage].between?(0,100), 'Damage respects cap')
check(result[:target].equal?($game_troop.enemies[1]), 'Dead targets skipped')
check([actor.at,actor.rt,actor.sp,actor.tp,actor.current_action]==state,'Resources and pending action preserved')
check($scene.calls==0,'No battle advancement during minigame')
check(Graphics.frame_rate==120,'Original frame rate restored')
check($game_variables[14]==50,'Experience remains event controlled')
hp=$game_troop.enemies[1].hp
check(interpreter.dragon_damage,'Damage event succeeds')
check(interpreter.seen_parameters==[0,1,0,result[:damage]],'Uses native event damage parameters')
check($game_troop.enemies[1].hp==hp-result[:damage],'Damage applied once')
check(interpreter.instance_variable_get(:@parameters).equal?(sentinel),'Interpreter parameters restored')
check(!interpreter.dragon_ready?&&!interpreter.dragon_damage,'Result cannot be reused')

reset.call({2=>[Input::B]})
interpreter.dragon_start
check(!interpreter.dragon_ready?,'Cancel target selection')
check(Graphics.frame_rate==120,'Restore frame rate after cancel')
reset.call({2=>[Input::C],5=>[Input::B]})
interpreter.dragon_start
check(!interpreter.dragon_ready?,'Cancel digit selection')
actor.alive=false
reset.call({})
check(Dragon.play(actor).nil?,'Dead wearer skipped')
check(Graphics.frames==0,'Invalid wearer opens no UI')
actor.alive=true
actor.armor4_id=0
check(Dragon.play(actor).nil?,'Unequipped wearer skipped')
actor.armor4_id=293

# A failing window/update still releases the modal frame-rate change.
reset.call({2=>[Input::C]})
def $game_screen.update; raise 'simulated render failure'; end
begin
  Dragon.play(actor)
  raise 'Expected failure'
rescue RuntimeError => error
  raise unless error.message=='simulated render failure'
end
check(Graphics.frame_rate==120,'Restore frame rate after exception')
puts "PASS #{$checks} checks"

