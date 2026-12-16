#==============================================================================
# RTAB观光游第五站，特技学习（官方特效，0.16b 更新为完全汉化版）
#
# 解说+汉化 by SixRice
#==============================================================================
# Skill_learning Ver 1.00
# 配布元・サポートURL
# http://members.jcom.home.ne.jp/cogwheel/

class Scene_Battle
#------------------------------------------------------------------------------
# ● 特技学习(战斗中被特定招式攻击,可习得该招式)
#------------------------------------------------------------------------------
  def skill_learning(actor, class_id, skill_id)
    effect = false
case actor.class_id
#考虑到可能会存在同名职业，将默认的根据name判断改成id判断则不会重复了（0.16b）      
    when 14 #8号职业
      case $data_skills[skill_id].id
      when 1700 #10号特技
        effect = learn_skill(actor, skill_id)
      when 1300 #13号特技
        effect = learn_skill(actor, skill_id)
      #以上为举例说明，有需要请自行设定,职业,可习得特技  
      end
   
    
    when 100 #1号职业
      case $data_skills[skill_id].id
      when 60 #60号特技
        #这里举个例子,可以设置一定几率      
        effect = learn_skill(actor, skill_id) if rand(100) < 20
      end
      
end    
    if effect
      actor.damage[[actor, skill_id]] = "Learning!"
      actor.damage_pop[[actor, skill_id]] = true
    end
  end
  def learn_skill(actor, skill_id)
    unless actor.skill_learn?(skill_id)
      actor.learn_skill(skill_id)
      return true
    end
    return false
  end
end
