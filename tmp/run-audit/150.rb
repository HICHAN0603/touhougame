
# 人偶系统总括设定
# 将人偶所需设置统一在此

$DOLL_STATES=[241,242,243,244,245] #方便起见，人偶状态ids

#人偶状态设置，状态添加的时候会自动添加相应的战斗图
#战斗图名字要和人偶名一致(不包括附加选项文字)
#人偶状态超过MARIONETTE_COUNT4个后也会自动删除最早加入的
ALICE_ID = 28 # 爱丽丝的ID
MARIONETTE_COUNT = 3 #基础人偶数目
ALICE_EXTRA_MARIONETTE_VARIABLE = 999 #附加人形数目变量，可召唤人形数为MARIONETTE_COUNT+变量值

MARIONETTE_STATES = ["kamen-xi","kamen-nu","kamen-ai","kamen-jing","kamen-ju"]


#人偶技能设置，为每个人偶设置技能
#这些技能发动时会在人偶身上播放
#自动添加相应的“技能消耗状态”信息

$回归虚无技能列表=[]#858,942,943,944,945,946,947,948,949]#

MARIONETTE_SKILLS = {}

MARIONETTE_SKILLS["kamen-xi"] = [478] 
MARIONETTE_SKILLS["kamen-nu"] = [474] 
MARIONETTE_SKILLS["kamen-ai"] = [477] 
MARIONETTE_SKILLS["kamen-jing"] = [476] 
MARIONETTE_SKILLS["kamen-ju"] = [475]



$行动后执行公共事件列表["爱丽丝人偶发动"] = 
  { "行动ID"        =>-1,
    "开关ID"        =>0, 
    "是否为玩家角色"=>true,
    "角色ID"        =>ALICE_ID,
    "事件ID"        =>187# 201
  }

######################################################################
# 以下为自动设定请勿修改
######################################################################

#人偶状态设定
for msname in MARIONETTE_STATES

# 自动添加人偶状态获得代码
  code = "actor = self
  spr = $scene.get_battler_sprite(actor)
  cnt = spr.add_sub_sprite(\""+msname+"\",[\""+msname+"\",0])
  while cnt > MARIONETTE_COUNT + $game_variables[ALICE_EXTRA_MARIONETTE_VARIABLE]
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

  # 自动添加人偶状态消去代码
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



#人偶技能发动设定
for msname in MARIONETTE_SKILLS.keys
  
  set = MARIONETTE_SKILLS[msname]
  
  code = "actor = battler
  spr = $scene.get_battler_sprite(actor)
  spr.switch_main_to(\""+msname+"\")"       

  # 自动添加技能发动前设置
  for skill_id in set
    $技能触发公共事件[skill_id] = code
  end
end


#人偶技能收招设定
code = "actor = $触发公共事件的角色
unless actor.preserve_states
spr = $scene.get_battler_sprite(actor)
spr.switch_main_to(0)
end"    

$行动后执行公共事件列表["爱丽丝"] = 
{ "行动ID"        =>1,
  "开关ID"        =>0, 
  "是否为玩家角色"=>true,
  "角色ID"        =>ALICE_ID,
  "事件ID"        =>code
}

#技能发动前提设置
#在RTAB技能消耗物品和状态
