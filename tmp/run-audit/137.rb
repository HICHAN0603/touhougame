
#请放在技能持续伤害脚本之后

# 修改了Game_Party和选人界面脚本来适应本脚本 2010 09 12

class Game_Battler
  attr_reader :external_skills #会随天赋等外部情况习得或忘却的技能
  
  #--------------------------------------------------------------------------
  # ● オブジェクト初期化
  #--------------------------------------------------------------------------
  alias :skill_initialize_zunk_20100912 :initialize
  def initialize
    skill_initialize_zunk_20100912
    @external_skills = []
  end  
  
  #--------------------------------------------------------------------------
  # ● 重设附加技能
  #-------------------------------------------------------------------------- 
  def reset_external_skills
    @external_skills = [] if @external_skills.nil?
    e_skills = @external_skills.clone
    for skill_id in e_skills
      forget_external_skill(skill_id)
    end
    initial_external_skills
  end
  
  #--------------------------------------------------------------------------
  # ● 初始化附加技能
  #-------------------------------------------------------------------------- 
  def initial_external_skills
    
    ###############################################
  #  Talent.天赋技能习得管理(self)
    ###############################################
    ###梅莉EX
   # if self.weapon_id == 86
   #   self.learn_external_skill(90)
   # end
    ###霧島EX
    if self.weapon_id == 45
      self.learn_external_skill(44)
    end
  end 
  
  #--------------------------------------------------------------------------
  # ● 学习附加技能
  #-------------------------------------------------------------------------- 
  def learn_external_skill(skill_id)
    @external_skills = [] if @external_skills.nil?
    if skill_learn?(skill_id)
      return false
    else
      learn_skill(skill_id)
      @external_skills.push(skill_id) unless @external_skills.include?(skill_id)
      return true
    end
  end
  
  #--------------------------------------------------------------------------
  # ● 删除附加技能
  #-------------------------------------------------------------------------- 
  def forget_external_skill(skill_id)
    @external_skills = [] if @external_skills.nil?
    unless @external_skills.include?(skill_id)
      return false
    else
      forget_skill(skill_id)
      @external_skills.delete(skill_id)
      return true
    end
  end
  
end
