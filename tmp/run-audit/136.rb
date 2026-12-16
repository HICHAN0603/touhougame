## 技能附加选项定义说明
## 数据库中技能名称后加 "\" 即可以打开特殊选项 
## 每一个选项之间用空格分开，"\"后接选项代码和参数 
##  如： 灭罪极意伤 \u[50,1000,100]
##  注意介绍正文和选项之间必须有一个空格！

# 附加选项如下所示

## 技能威力增加选项[power (u)p]:
##  \u[技能升级等级,增加威力,增加耗魔]
#   在达到技能升级等级后增加本技能的基础威力和耗魔值
#   例：灭罪极意伤 \u[50,1000,100] #在使用者大于等于50级时增加灭罪极意伤的威力1000点，增加耗魔100点

# 若第一项为负数，表示当游戏流程变量大于一定值
# 例 ：灭罪极意伤 \u[-50,1000,100] #在游戏流程变量大于等于50时增加灭罪极意伤的威力1000点，增加耗魔100点

# 作为技能威力依据的变量编号
$游戏流程变量编号 = 50

module RPG
  class Skill
    def name
      if @new_name.nil?
        name_setting()
      end
      return @new_name
    end
    
    def name=(value)
      @new_name = nil
      @name = value
    end
    
    def options
      if @options.nil?
        name_setting()
      end
      return @options
    end
    
    def name_setting
      names = @name.split(/ +\\/)
      @new_name = names.shift
      if @new_name.nil?
        @new_name = ''
      end
      @options = {}
      while not names.empty?
        str = names.shift
        option = str.split(/[,\[\]]/)
        key = option.shift
        
        @options[key] = option
      end
    end
    
  end
end

## 技能威力增加相关：

module RPG
  class Skill
    attr_reader :last_sp_cost
    def power(user)
        unless self.options["u"].nil?
          if self.options["u"][0].to_i >= 0 and user.is_a?(Game_Actor)
            if user.level >= self.options["u"][0].to_i
              return (@power + self.options["u"][1].to_i)
            end
          else
            if $game_variables[$游戏流程变量编号] >= self.options["u"][0].to_i.abs
              return (@power + self.options["u"][1].to_i)
            end
          end
        end
      return @power
    end
    def sp_cost(user,record_as_last =true)
        sp_cost = @sp_cost
        unless self.options["u"].nil?
          if self.options["u"][0].to_i >= 0 and user.is_a?(Game_Actor)
            if user.level >= self.options["u"][0].to_i
              sp_cost = (sp_cost + self.options["u"][2].to_i)
            end
          else
            if $game_variables[$游戏流程变量编号] >= self.options["u"][0].to_i.abs
              sp_cost = (sp_cost + self.options["u"][2].to_i)
            end
          end
        end
        #################
        # SP消耗处理
        skill_id = self.id
        unless SPEND_ALL_SP_SKILL[skill_id].nil?
          new_sp_cost = (user.sp*SPEND_ALL_SP_SKILL[skill_id]).round
          if new_sp_cost > sp_cost
            sp_cost = new_sp_cost            
          end
          
        end
        if record_as_last
          @last_sp_cost = sp_cost
        end
        #################
        return sp_cost
    end
  end
end