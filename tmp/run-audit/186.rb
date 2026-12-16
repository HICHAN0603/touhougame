=begin
A變數 = 隨機數0~1
條件分岐 腳本 $game_party.all_dead? == true #這個是用來判斷角色是否死亡
是的場合 
#死了當然就沒有辦法行動啦
除此之外的場合
條件分岐 當A變數=1
腳本
actor_id = $触发公共事件的角色站位排序-1
actor = $game_party.actors[actor_id]
actor.force_action(1,0,57,0,1)
=end