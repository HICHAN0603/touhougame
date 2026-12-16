# encoding: UTF-8
#==============================================================================
# ■ 开放宇宙：直接修正运行中的技能数据库字段
# 统一镭射：银河5、非定向光线7、地球光13、大十字17，兼容同名强化版本。
# 点亮11号：原始mdef_f减20（最低0），原始hit加10（最高100）。
# 每次都按本轮加载的原始数据库赋值，禁止重复累加；不改写磁盘Skills.rxdata，
# 避免一个存档的天赋污染其他存档或重新开始的游戏。
#==============================================================================
module Talent
  module_function

  def 同步镭射数据库(actor=nil)
    return unless $data_skills && $game_actors
    actor = $game_actors[1] if actor.nil?
    return unless actor.is_a?(Game_Actor) && actor.id == 1
    # 重新载入数据库后，重新记录这批技能的原始数值。
    unless @marisa_laser_database.equal?($data_skills)
      @marisa_laser_database = $data_skills
      @marisa_laser_originals = {}
    end
    learned = 天赋已学习?(actor,11)
    $data_skills.each do |skill|
      next unless 魔理沙镭射技能?(skill)
      original = @marisa_laser_originals[skill.id]
      if original.nil? || !original[0].equal?(skill)
        original = [skill,skill.mdef_f,skill.hit]
        @marisa_laser_originals[skill.id] = original
      end
      skill.mdef_f = learned ? [original[1]-20,0].max : original[1]
      skill.hit = learned ? [original[2]+10,100].min : original[2]
    end
  end
end

class Game_Actor
  # 学习、撤销和原有角色刷新均经过此入口，保证字段与当前学习记录同步。
  alias marisa_laser_database_initial_skills initial_external_skills
  def initial_external_skills
    marisa_laser_database_initial_skills
    Talent.同步镭射数据库(self) if self.id == 1
  end
end

class Scene_Load
  alias marisa_laser_database_read_save read_save_data
  def read_save_data(file)
    result = marisa_laser_database_read_save(file)
    Talent.同步镭射数据库
    return result
  end
end

class Scene_Title
  alias marisa_laser_database_new_game command_new_game
  def command_new_game
    result = marisa_laser_database_new_game
    Talent.同步镭射数据库
    return result
  end
end
