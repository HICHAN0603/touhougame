#==============================================================================
# ■ 文件夹分帧待机/受击动作系统（状态冻结版）
#------------------------------------------------------------------------------
#  【素材规格】
#  Graphics/Battlers/actor_角色ID/待机_1.png
#  Graphics/Battlers/actor_角色ID/待机_2.png
#  Graphics/Battlers/actor_角色ID/待机_3.png
#  ...
#  Graphics/Battlers/actor_角色ID/受击_1.png
#  Graphics/Battlers/actor_角色ID/受击_2.png
#  ...
#  
#  敌人：Graphics/Battlers/enemy_敌人ID/待机_1.png
#  
#  【状态冻结规则】
#  当 battler.movable? == false 时，动画冻结在当前帧
#  状态解除后，从待机第一帧重新开始播放
#  受击动画优先级高于冻结
#==============================================================================

module FrameAnimConfig
  # 切换速度（每N帧切换1帧）
  IDLE_FRAME_INTERVAL = 2
  HIT_FRAME_INTERVAL  = 3
  HIT_DURATION = 10
  USE_HIT_GRAPHIC = true
  DEBUG_MODE = false
end

class Sprite_Battler
  
  alias_method :initialize_frame_anim, :initialize
  def initialize(viewport, battler = nil, ko_flag = false, slave_flag = false, battler_set = nil)
    initialize_frame_anim(viewport, battler, ko_flag, slave_flag, battler_set)
    
    if ko_flag || slave_flag
      @disable_frame_anim = true
      return
    end
    
    @disable_frame_anim = false
    @frame_timer = 0
    @frame_index = 0
    @frame_count = 0
    @frame_anim_hue = nil        # 分帧缓存所用的战斗图色相
    @is_hit_state = false
    @hit_timer = 0
    @hit_playing = false
    
    # ★ 帧图片缓存 ★
    @idle_frames = []
    @hit_frames = []
    @current_frame_bitmap = nil
    
    @has_idle_graphic = false
    @has_hit_graphic = false
    @use_default_graphic = false
    @idle_loaded = false
    @hit_loaded = false
    
    # ★★★ 状态冻结相关 ★★★
    @frozen_by_state = false      # 是否因状态而冻结
    @prev_movable = true          # 上一帧是否可行动
  end
  
  #--------------------------------------------------------------------------
  # ● ★ 获取角色ID ★
  #--------------------------------------------------------------------------
  def get_battler_id
    if @battler.is_a?(Game_Actor)
      return @battler.id
    elsif @battler.is_a?(Game_Enemy)
      return @battler.instance_variable_get(:@enemy_id)
    end
    return nil
  end
  
  #--------------------------------------------------------------------------
  # ● ★ 获取文件夹名（actor_1 / enemy_1） ★
  #--------------------------------------------------------------------------
  def get_folder_name
    id = get_battler_id
    return nil if id.nil?
    
    if @battler.is_a?(Game_Actor)
      return "actor_#{id}"
    elsif @battler.is_a?(Game_Enemy)
      return "enemy_#{id}"
    end
    return nil
  end
  
  #--------------------------------------------------------------------------
  # ● ★ 获取角色基础名称（用于降级） ★
  #--------------------------------------------------------------------------
  def get_battler_base_name
    if @battler.is_a?(Game_Actor)
      return @battler.name
    elsif @battler.is_a?(Game_Enemy)
      return @battler.battler_name
    end
    return ""
  end
  
  #--------------------------------------------------------------------------
  # ● ★ 判断是否纵版 ★
  #--------------------------------------------------------------------------
  def is_vertical_battle?
    return $纵版战斗 == true rescue false
  end
  
  #--------------------------------------------------------------------------
  # ● ★ 调试输出 ★
  #--------------------------------------------------------------------------
  def debug_log(msg)
    if FrameAnimConfig::DEBUG_MODE
      p "[FrameAnim] #{msg}"
    end
  end
  
  #--------------------------------------------------------------------------
  # ● ★ 加载文件夹中的帧图片 ★
  #--------------------------------------------------------------------------
  def load_frames_from_folder(folder_name, prefix)
    frames = []
    i = 1
    
    loop do
      filename = "Graphics/Battlers/#{folder_name}/#{prefix}_#{i}.png"
      
      begin
        # 沿用数据库战斗图色相；缓存按文件名和色相分别保存，避免互相染色。
        bitmap = RPG::Cache.battler("#{folder_name}/#{prefix}_#{i}",
                                   @battler.battler_hue)
        if bitmap && !bitmap.disposed?
          frames.push(bitmap)
          debug_log("✅ 加载: #{prefix}_#{i}.png")
          i += 1
        else
          break
        end
      rescue
        # 文件不存在，停止加载
        break
      end
    end
    
    return frames
  end
  
  #--------------------------------------------------------------------------
  # ● 色相改变时刷新分帧，不打断待机、受击和状态冻结的播放进度
  #--------------------------------------------------------------------------
  def frame_anim_sync_hue
    hue = @battler.battler_hue
    return if @frame_anim_hue == hue
    @frame_anim_hue = hue

    # 首次加载仍由原流程负责，只重新取得已经加载过的两套动作。
    reload_idle = @idle_loaded
    reload_hit = @hit_loaded
    return unless reload_idle || reload_hit

    frame_index = @frame_index
    frame_timer = @frame_timer
    @idle_frames = []
    @hit_frames = []
    @current_frame_bitmap = nil
    @idle_loaded = false
    @hit_loaded = false
    @has_idle_graphic = false
    @has_hit_graphic = false
    load_idle_frames if reload_idle
    load_hit_frames if reload_hit
    @frame_index = frame_index
    @frame_timer = frame_timer
    apply_current_frame
    # 这些图片属于 RPG::Cache；只释放引用，不 dispose 共享位图。
  end

  #--------------------------------------------------------------------------
  # ● ★ 加载待机帧 ★
  #--------------------------------------------------------------------------
  def load_idle_frames
    folder = get_folder_name
    return if folder.nil?
    
    return if @idle_loaded
    
    @idle_loaded = true
    @idle_frames = []
    @has_idle_graphic = false
    @use_default_graphic = false
    
    @idle_frames = load_frames_from_folder(folder, "待机")
    
    if @idle_frames.empty?
      debug_log("❌ 没有找到待机帧，使用默认战斗图")
      @has_idle_graphic = false
      @use_default_graphic = true
      @battler_name = nil
      return
    end
    
    @has_idle_graphic = true
    @use_default_graphic = false
    @frame_count = @idle_frames.size
    debug_log("✅ 待机帧加载成功! 文件夹: #{folder}, 帧数: #{@frame_count}")
    
    @frame_index = 0
    @frame_timer = 0
    apply_current_frame
  end
  
  #--------------------------------------------------------------------------
  # ● ★ 加载受击帧 ★
  #--------------------------------------------------------------------------
  def load_hit_frames
    return unless FrameAnimConfig::USE_HIT_GRAPHIC
    return if @hit_loaded
    
    folder = get_folder_name
    return if folder.nil?
    
    @hit_loaded = true
    @hit_frames = []
    @has_hit_graphic = false
    
    @hit_frames = load_frames_from_folder(folder, "受击")
    
    if @hit_frames.empty?
      debug_log("❌ 没有找到受击帧，使用闪白代替")
      @has_hit_graphic = false
      return
    end
    
    @has_hit_graphic = true
    @hit_frame_count = @hit_frames.size
    debug_log("✅ 受击帧加载成功! 文件夹: #{folder}, 帧数: #{@hit_frame_count}")
  end
  
  #--------------------------------------------------------------------------
  # ● ★ 应用当前帧 ★
  #--------------------------------------------------------------------------
  def apply_current_frame
    return if @disable_frame_anim
    
    if @use_default_graphic || !@has_idle_graphic
      return
    end
    
    # 决定使用哪套帧
    if @is_hit_state && @has_hit_graphic && FrameAnimConfig::USE_HIT_GRAPHIC
      frames = @hit_frames
      max_frames = @hit_frames.size
    else
      frames = @idle_frames
      max_frames = @idle_frames.size
    end
    
    return if frames.empty?
    max_frames = 1 if max_frames <= 0
    safe_index = @frame_index % max_frames
    
    new_frame = frames[safe_index]
    return if new_frame.nil? || new_frame.disposed?
    
    @current_frame_bitmap = new_frame
    self.bitmap = @current_frame_bitmap
    
    self.ox = @current_frame_bitmap.width / 2
    self.oy = @current_frame_bitmap.height
    
    debug_log("应用帧 #{safe_index} (#{@current_frame_bitmap.width}x#{@current_frame_bitmap.height})")
  end
  
  #--------------------------------------------------------------------------
  # ● ★ 刷新为待机第一帧 ★
  #--------------------------------------------------------------------------
  def refresh_idle_frame
    return if @disable_frame_anim
    
    @is_hit_state = false
    @hit_playing = false
    @frame_index = 0
    @frame_timer = 0
    
    if @has_idle_graphic
      apply_current_frame
    else
      @battler_name = nil
      self.bitmap = nil
    end
  end
  
  #--------------------------------------------------------------------------
  # ● ★ 触发受击 ★
  #--------------------------------------------------------------------------
  def trigger_hit_action
    return if @disable_frame_anim
    return if @battler.nil?
    return if @battler.dead? || @battler.hidden
    return if @ko_flag
    return unless @has_idle_graphic
    
    if FrameAnimConfig::USE_HIT_GRAPHIC && !@hit_loaded
      load_hit_frames
    end
    
    @is_hit_state = true
    @hit_playing = true
    @hit_timer = FrameAnimConfig::HIT_DURATION
    @frame_index = 0
    @frame_timer = 0
    
    if @has_hit_graphic && FrameAnimConfig::USE_HIT_GRAPHIC
      apply_current_frame
    end
    
    @battler.white_flash = true
    $game_screen.start_shake(3, 3, 6) if $game_screen
    
    debug_log("������ 触发受击！")
  end
  
  #--------------------------------------------------------------------------
  # ● ★★★ 更新帧动画（状态冻结版） ★★★
  #--------------------------------------------------------------------------
  def update_frame
    return if @disable_frame_anim
    return if @battler.nil?

    # 冻结状态下也要同步色相；原有状态色调和闪白仍由原流程处理。
    frame_anim_sync_hue
    
    # ★★★ 第一优先级：死亡/隐藏 ★★★
    if @battler.dead? || @battler.hidden
      if @has_idle_graphic && @is_hit_state
        debug_log("������ 角色死亡，强制回到待机帧")
        refresh_idle_frame
      end
      @frozen_by_state = false
      @prev_movable = false
      return
    end
    
    return if @ko_flag
    
    # ★★★ 确保待机帧已加载 ★★★
    unless @idle_loaded
      load_idle_frames
      unless @has_idle_graphic
        return
      end
    end
    
    return unless @has_idle_graphic
    
    # ★★★ 第二优先级：受击动画（不受冻结影响） ★★★
    if @is_hit_state
      # 更新受击动画
      if @has_hit_graphic && FrameAnimConfig::USE_HIT_GRAPHIC
        max_frames = @hit_frames.size
        interval = FrameAnimConfig::HIT_FRAME_INTERVAL
      else
        max_frames = @idle_frames.size
        interval = 1
      end
      
      max_frames = 1 if max_frames <= 0
      
      @frame_timer += 1
      if @frame_timer >= interval
        @frame_timer = 0
        @frame_index = (@frame_index + 1) % max_frames
        apply_current_frame
      end
      
      @hit_timer -= 1
      if @hit_timer <= 0
        debug_log("受击结束")
        @is_hit_state = false
        @hit_playing = false
        # ★ 受击结束后，检查是否因状态冻结 ★
        if !@battler.movable?
          @frozen_by_state = true
          @frame_index = 0
          @frame_timer = 0
          debug_log("❄️ 受击结束，进入状态冻结")
        else
          refresh_idle_frame
        end
      end
      return
    end
    
    # ★★★ 第三优先级：状态冻结检测 ★★★
    if !@battler.movable?
      # 进入冻结状态
      if !@frozen_by_state
        @frozen_by_state = true
        # 保持当前帧不变（不刷新）
        debug_log("❄️ 状态冻结: 角色无法行动，保持当前帧")
      end
      # 冻结时不做任何帧切换
      return
    else
      # 从冻结状态恢复
      if @frozen_by_state
        @frozen_by_state = false
        @frame_index = 0
        @frame_timer = 0
        refresh_idle_frame
        debug_log("✅ 状态解除: 恢复行动，回到待机第一帧")
        return
      end
    end
    
    # ★★★ 正常待机动画 ★★★
    max_frames = @idle_frames.size
    max_frames = 1 if max_frames <= 0
    interval = FrameAnimConfig::IDLE_FRAME_INTERVAL
    
    @frame_timer += 1
    
    if @frame_timer >= interval
      @frame_timer = 0
      @frame_index = (@frame_index + 1) % max_frames
      apply_current_frame
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 每Hit触发
  #--------------------------------------------------------------------------
  alias_method :damage_frame_anim, :damage
  def damage(value, critical, type = 0)
    damage_frame_anim(value, critical, type)
    
    if value.is_a?(Numeric) && value > 0
      trigger_hit_action
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 主更新
  #--------------------------------------------------------------------------
  alias_method :update_frame_anim, :update
  def update
    if @ko_flag || @disable_frame_anim
      update_frame_anim
      return
    end
    
    update_frame_anim
    
    return if @battler.nil?
    
    if @battler.dead? || @battler.hidden
      return
    end
    
    update_frame
  end
  
  #--------------------------------------------------------------------------
  # ● 释放资源
  #--------------------------------------------------------------------------
  alias_method :dispose_frame_anim, :dispose
  def dispose
    @current_frame_bitmap = nil
    @idle_frames = []
    @hit_frames = []
    dispose_frame_anim
  end
end

#==============================================================================
# ■ 动态开关
#==============================================================================
$启用帧动画 = true

class Sprite_Battler
  alias_method :update_anim_enabled, :update
  def update
    unless $启用帧动画
      update_anim_enabled
      return
    end
    update_anim_enabled
  end
end

#==============================================================================
# RTAB hit knockback
# A positive HP hit moves actors left and enemies right. Each hit adds
# FIRST_HIT_PIXELS / hit_number**2; the target returns after the action ends.
#==============================================================================
module RTABHitKnockback
  FIRST_HIT_PIXELS = 20.0
  MAX_DISTANCE = 34.0
  RETURN_FACTOR = 0.72
end

class Sprite_Battler
  def rtab_kb_reset
    @rtab_kb_battler = @battler
    @rtab_kb_sources = {}
    @rtab_kb_hit_count = 0
    @rtab_kb_distance = 0.0
    @rtab_kb_applied_offset = 0
  end

  def rtab_kb_hit(source)
    return if @ko_flag || @slave_flag || @battler.nil?
    rtab_kb_reset if @rtab_kb_battler != @battler
    if @rtab_kb_sources.empty?
      @rtab_kb_hit_count = 0
    end
    @rtab_kb_sources[source] = true
    @rtab_kb_hit_count += 1
    addition = RTABHitKnockback::FIRST_HIT_PIXELS /
               (@rtab_kb_hit_count * @rtab_kb_hit_count)
    @rtab_kb_distance = [@rtab_kb_distance + addition,
                         RTABHitKnockback::MAX_DISTANCE].min
    rtab_kb_apply_visual
  end

  def rtab_kb_finish(source)
    return if @rtab_kb_sources.nil?
    @rtab_kb_sources.delete(source)
  end

  def rtab_kb_apply_visual
    direction = @battler.is_a?(Game_Actor) ? -1 : 1
    wanted_offset = (@rtab_kb_distance * direction).round
    delta = wanted_offset - @rtab_kb_applied_offset
    return if delta == 0
    self.x += delta
    if @state_sprites
      for sprite in @state_sprites
        sprite.x += delta unless sprite.nil? || sprite.disposed?
      end
    end
    if @sub_sprites
      for sprite in @sub_sprites
        next if sprite.nil? || sprite.disposed?
        sprite.x += delta
        if sprite.state_sprites
          for state_sprite in sprite.state_sprites
            state_sprite.x += delta unless state_sprite.nil? || state_sprite.disposed?
          end
        end
      end
    end
    @rtab_kb_applied_offset = wanted_offset
  end

  alias_method :rtab_kb_original_update, :update
  def update
    rtab_kb_original_update
    return if @ko_flag || @slave_flag
    if @battler.nil? || @rtab_kb_battler != @battler
      rtab_kb_reset
      return
    end
    @rtab_kb_applied_offset = 0
    if @rtab_kb_sources.empty? && @rtab_kb_distance > 0
      @rtab_kb_distance *= RTABHitKnockback::RETURN_FACTOR
      @rtab_kb_distance = 0.0 if @rtab_kb_distance < 0.5
    end
    rtab_kb_apply_visual
  end
end

class Scene_Battle
  def rtab_kb_sprite(target)
    for sprite in @spriteset.actor_sprites + @spriteset.enemy_sprites
      return sprite if sprite.battler == target
    end
    return nil
  end

  alias_method :rtab_kb_original_step5, :update_phase4_step5
  def update_phase4_step5(battler)
    hp_before = {}
    for target in battler.target
      hp_before[target] = target.hp unless target.nil?
    end
    rtab_kb_original_step5(battler)
    for target in hp_before.keys
      damage = target.damage[battler]
      next unless target.hp < hp_before[target]
      next unless target.damage_pop[battler]
      next unless damage.is_a?(Numeric) && damage > 0
      sprite = rtab_kb_sprite(target)
      sprite.rtab_kb_hit(battler) unless sprite.nil?
    end
  end

  alias_method :rtab_kb_original_step6, :update_phase4_step6
  def update_phase4_step6(battler)
    rtab_kb_original_step6(battler)
    for sprite in @spriteset.actor_sprites + @spriteset.enemy_sprites
      sprite.rtab_kb_finish(battler)
    end
  end
end

#==============================================================================
# RTAB damage popups: lock each hit to its spawn point.
# The number still rises and fades, but does not follow battler knockback.
#==============================================================================
class Sprite_Battler
  alias_method :rtab_kb_fixed_original_damage, :damage
  def damage(value, critical, type = 0)
    old_count = @_damage.nil? ? 0 : @_damage.size
    rtab_kb_fixed_original_damage(value, critical, type)
    return if @_damage.nil?
    for index in old_count...@_damage.size
      entry = @_damage[index]
      next if entry.nil? || entry[0].nil?
      entry[3] = 0
      entry[5] = entry[0].x - (@rtab_kb_applied_offset || 0)
      entry[6] = entry[0].y
    end
  end

  alias_method :rtab_kb_fixed_original_update, :update
  def update
    old_offset = @rtab_kb_applied_offset || 0
    rtab_kb_fixed_original_update
    return if @ko_flag || @slave_flag

    if @_damage
      for entry in @_damage
        next if entry.nil?
        number_sprite = entry[0]
        next if number_sprite.nil? || number_sprite.disposed?
        if entry[5].nil?
          entry[5] = number_sprite.x - old_offset
          entry[6] = number_sprite.y - entry[2] / 10
        end
        number_sprite.x = entry[5]
        number_sprite.y = entry[6] + entry[2] / 10
      end
    end

    total_sprite = @_total_damage_sprite
    if old_offset != 0 && total_sprite && !total_sprite.disposed? &&
       total_sprite.bitmap && !total_sprite.bitmap.disposed?
      half_width = total_sprite.bitmap.width / 2
      base_x = self.x - (@rtab_kb_applied_offset || 0)
      total_sprite.x = [[base_x, half_width - 14].max, 640 - half_width].min
    end
  end
end
