module HITS_INFO
      def make_hits_info
      @hits = 0
      @jumps = 0
      @red = 0
      @moves = 0
      if $data_animations[self.animation2_id] != nil
        for animation in $data_animations[self.animation2_id].timings
          color = animation.flash_color
          # アニメーション?フラッシュの強さが0の場合
          if color.alpha <= 100 and color.green == 100
            if color.green > 0
              @hits += 1
              @red += color.red
            end
            if color.blue > 0
              @jumps += 1
            end
            if color.alpha > 0
              @moves += color.alpha
            end
          end
        end
        # 連撃性がない場合単発攻撃
        if @hits == 0
          @hits = 1
          @red = 20
        end
      else
        # アニメーションが存在しない場合
        @hits = 1
        @red = 20
      end
    end
    def hits
      if @hits.nil?
        make_hits_info
      end
      return @hits
    end
    def jumps
      if @jumps.nil?
        make_hits_info
      end
      return @jumps
    end
    def red
      if @red.nil?
        make_hits_info
      end
      return @red
    end
    def moves
      if @moves.nil?
        make_hits_info
      end
      return @moves
    end
end

module RPG
  class Skill
    include HITS_INFO
  end
end

module RPG
  class Weapon
    include HITS_INFO
  end
end

module RPG
  class Enemy
    include HITS_INFO
  end
end

module RPG
  class Item
    include HITS_INFO
  end
end

class Game_Enemy < Game_Battler
  include HITS_INFO
end

module RPG
  class Actor
    def hits
      weapon = $data_weapons[@weapon_id]
      return weapon != nil ? weapon.hits : 0
    end
    def jumps
      weapon = $data_weapons[@weapon_id]
      return weapon != nil ? weapon.jumps : 0
    end
    def red
      weapon = $data_weapons[@weapon_id]
      return weapon != nil ? weapon.red : 0
    end
  end
end