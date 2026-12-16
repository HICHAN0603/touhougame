# 使魔系统总括设定
# 将使魔所需设置统一在此

#使魔状态设置，状态添加的时候会自动添加相应的战斗图
#战斗图名字要和使魔名一致(不包括附加选项文字)
#使魔状态超过DEMON_COUNT个后也会自动删除最早加入的
PATCHOULI_ID = 15 # 八云紫的ID
DEMON_COUNT = 1 #基础使魔数目
PATCHOULI_EXTRA_DEMON_VARIABLE = 999 #附加使魔数目变量，可召唤使魔数为DEMON_COUNT+变量值

DEMON_STATES = ["八云蓝"]


#使魔技能设置，为每个使魔设置技能
#这些技能发动时会在使魔身上播放
#自动添加相应的“技能消耗状态”信息

DEMON_SKILLS = {}

DEMON_SKILLS["八云蓝"] = [985,986,987,988,989,990]


$行动后执行公共事件列表["八云蓝技能发动"] = 
  { "行动ID"        =>-1,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>PATCHOULI_ID,
    "事件ID"        =>66
  }

######################################################################
# 以下为自动设定请勿修改
######################################################################

#使魔状态设定
for msname in DEMON_STATES

# 自动添加使魔状态获得代码
  code = "actor = self
  spr = $scene.get_battler_sprite(actor)
  cnt = spr.add_sub_sprite(\""+msname+"\",[\""+msname+"\",0])
  while cnt > DEMON_COUNT + $game_variables[PATCHOULI_EXTRA_DEMON_VARIABLE]
    name = spr.sub_sprites[0].slave_name
    for state in $data_states.reverse
      next if state.nil?
      if state.name == name
        actor.remove_state(state.id)
        cnt -= 1
        break
      end
    end
  end"       
  $状态触发公共事件[msname]= [code,true,true]

  # 自动添加使魔状态消去代码
  code = "actor = $触发公共事件的角色
  spr = $scene.get_battler_sprite(actor)
  spr.delete_sub_sprite(\""+msname+"\")
  $scene.status_refresh($触发公共事件的角色站位排序)"
  $状态结束时执行公共事件列表[msname] = 
  { "状态ID"        =>msname,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>0,
    "事件ID"        =>code,
    "只能在自然消除时触发" =>false,
    "即时执行" => true
  }  
end



#使魔技能发动设定
for msname in DEMON_SKILLS.keys
  
  set = DEMON_SKILLS[msname]
  
  code = "actor = battler
  spr = $scene.get_battler_sprite(actor)
  spr.switch_main_to(\""+msname+"\")"       

  # 自动添加技能发动前设置
  for skill_id in set
    $技能触发公共事件[skill_id] = code
  end
end


#使魔技能收招设定
code = "actor = $触发公共事件的角色
unless actor.preserve_states
spr = $scene.get_battler_sprite(actor)
spr.switch_main_to(0)
end"    

$行动后执行公共事件列表["帕秋莉"] = 
{ "行动ID"        =>1,
  "开关ID"        =>0, 
  "是否为玩家角色"=>true,
  "角色ID"        =>PATCHOULI_ID,
  "事件ID"        =>code
}

#技能发动前提设置
#在RTAB技能消耗物品和状态
