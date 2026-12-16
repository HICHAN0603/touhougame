# Map 469, event 18 runs this script. Bullets follow event 1.
# Each volley uses one origin and five straight shots.
emitter = $game_map.events[1]
if emitter && $game_switches[171] && !$game_switches[174]
  frame = Graphics.frame_count
  state = emitter.instance_eval { @meteor_wave_particle }
  if state.nil? || frame < state[0] || frame - state[0] > 12
    state = [frame - 1, 0, 11.25]
  end

  if frame != state[0]
    volley = state[1]
    angle = state[2]
    arm_count = 5
    arm_spacing = 360.0 / arm_count
    cycle_length = 120
    # A slow turn draws curves. Intermediate steps spread the shots.
    # Near 72 degrees, five evenly spaced directions line up again.
    blend = (1.0 - Math.cos(2.0 * Math::PI * volley / cycle_length)) / 2.0
    angle_step = 4.0 + (arm_spacing - 4.0) * blend
    origin_x = emitter.instance_eval { @real_x }
    origin_y = emitter.instance_eval { @real_y }
    origin_y -= 16
    bitmap = RPG::Cache.picture("bullet1")
    shape = Rect.new(48, 96, 16, 16)

    arm_count.times do |arm|
      direction = (angle + arm * arm_spacing) % 360.0
      new_bullet([bitmap, shape, origin_x, origin_y, 200,
                  0.8, 0.8, direction, 3.1, 0, 1])
    end
    Audio.se_play("Audio/SE/se_kira00", 65, 100) if volley % 12 == 0

    next_state = [frame, (volley + 1) % cycle_length, (angle + angle_step) % 360.0]
    emitter.instance_eval { @meteor_wave_particle = next_state }
  end
end
