#==============================================================================
# XuanYuan_BattleTransition -- RGSS1 / Ruby 1.8
# Place immediately above Main. Map capture -> bloom/streak -> left-to-right wipe.
# Uses the project's existing Fux2 window handle and screenshot.dll on RGSS1.
#==============================================================================
module XuanYuanBattleTransition
  ENABLED = true
  DURATION = 1.2             # Seconds; independent of RTAB battle speed.
  BLOOM_PORTION = 0.62
  STRIP_HEIGHT = 4           # 120 rows at 640x480, three sprites per row.
  STREAK_DISTANCE = 38.0
  EDGE_ROUGHNESS = 38.0

  def self.clear
    @snapshot.dispose if @snapshot && !@snapshot.disposed?
    @snapshot = nil
  end

  def self.capture
    clear
    return unless ENABLED
    if Graphics.respond_to?(:snap_to_bitmap)
      @snapshot = Graphics.snap_to_bitmap
    else
      # Use a process-specific temporary name; never touch save-slot screenshots.
      pid = Win32API.new('kernel32', 'GetCurrentProcessId', '', 'l').call
      name = '__xy_transition_' + pid.to_s
      path = 'Save/' + name + '.bmp'
      begin
        # The engine-owned handle also works when another game window is open.
        hwnd = Fux2::Win32Tools.window_hwnd
        rect = [0, 0, 0, 0].pack('l4')
        Win32API.new('user32', 'GetClientRect', 'lp', 'l').call(hwnd, rect)
        bounds = rect.unpack('l4')
        width, height = bounds[2], bounds[3]
        raise 'Game client is not available' if width <= 0 || height <= 0
        shot = Win32API.new('screenshot', 'Screenshot', 'llllpll', '')
        shot.call(0, 0, width, height, path, hwnd, 0)
        @snapshot = Bitmap.new(path)
        # F5 doubles this project's window; normalize back to game coordinates.
        if @snapshot.width != Graphics.width || @snapshot.height != Graphics.height
          scaled = Bitmap.new(Graphics.width, Graphics.height)
          scaled.stretch_blt(scaled.rect, @snapshot, @snapshot.rect)
          @snapshot.dispose
          @snapshot = scaled
        end
      ensure
        File.delete(path) if FileTest.exist?(path)
      end
    end
  rescue StandardError => error
    clear
    log_error(error)
  end

  def self.log_error(error)
    begin
      File.open('Save/BattleTransition.log', 'a') do |file|
        file.puts(Time.now.to_s + ': ' + error.class.to_s + ': ' + error.message)
      end
    rescue StandardError
      # A read-only save directory must not prevent entering battle.
    end
  end

  def self.play
    unless ENABLED && @snapshot
      clear
      Graphics.transition([(Graphics.frame_rate * DURATION).round, 1].max)
      return
    end
    effect = nil
    begin
      effect = Effect.new(@snapshot)
      # The first displayed frame still covers the entire prepared battle scene.
      Graphics.transition(0)
      started = Time.now
      loop do
        # Wall-clock progress keeps slow frames / accelerated RTAB near one second.
        progress = [[(Time.now - started) / DURATION, 0.0].max, 1.0].min
        effect.update(progress)
        Graphics.update
        Input.update
        break if progress >= 1.0
      end
    ensure
      effect.dispose if effect
      clear
    end
  end

  class Effect
    def initialize(bitmap)
      @sprites = []
      @rows = []
      @width = bitmap.width
      @height = bitmap.height
      begin
        @viewport = Viewport.new(0, 0, @width, @height)
        @viewport.z = 10000000
        y = 0
        while y < @height
          height = [STRIP_HEIGHT, @height - y].min
          index = y / STRIP_HEIGHT
          # Fixed deterministic irregularity; no interference with game RNG.
          noise = ((index * 73 + 19) % 101) / 100.0
          edge = (noise - 0.5) * EDGE_ROUGHNESS + Math.sin(index * 1.7) * 9
          layers = []
          3.times do |layer|
            sprite = Sprite.new(@viewport)
            @sprites << sprite
            sprite.bitmap = bitmap
            sprite.y = y
            sprite.z = layer
            sprite.src_rect.set(0, y, @width, height)
            sprite.blend_type = layer == 0 ? 0 : 1
            sprite.opacity = layer == 0 ? 255 : 0
            layers << sprite
          end
          @rows << [y, height, noise, edge, layers]
          y += height
        end
      rescue Exception
        dispose
        raise
      end
    end

    def update(progress)
      bloom = [progress / BLOOM_PORTION, 1.0].min
      # Rapid exposure increase followed by a short bright hold.
      exposure = Math.sin([bloom * 1.6, 1.0].min * Math::PI / 2)
      wipe = [(progress - BLOOM_PORTION) / (1.0 - BLOOM_PORTION), 0.0].max
      @rows.each do |row|
        y, height, noise, edge, layers = row
        cut = wipe > 0 ? ((@width + 2 * EDGE_ROUGHNESS) * wipe - EDGE_ROUGHNESS + edge).to_i : 0
        cut = [[cut, 0].max, @width].min
        cut = @width if progress >= 1.0
        layers.each_with_index do |sprite, layer|
          if layer == 0
            offset = 0
            zoom = 1.0
            sprite.tone.set(72 * exposure, 72 * exposure, 82 * exposure, 0)
          else
            direction = layer == 1 ? -1 : 1
            offset = direction * STREAK_DISTANCE * exposure * (0.35 + noise)
            zoom = 1.0 + layer * 0.065 * exposure
            sprite.opacity = (exposure * (layer == 1 ? 155 : 100)).to_i
          end
          sprite.zoom_x = zoom
          left = [((cut - offset) / zoom).ceil, 0].max
          left = [left, @width].min
          sprite.src_rect.set(left, y, @width - left, height)
          sprite.x = offset + left * zoom
          sprite.visible = cut < @width && left < @width
        end
      end
    end

    def dispose
      @sprites.each { |sprite| sprite.dispose unless sprite.disposed? }
      @sprites.clear
      @viewport.dispose if @viewport
      @viewport = nil
    end
  end
end
