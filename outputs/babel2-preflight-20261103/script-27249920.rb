#在地图上显示变量组，并且实时更新变量。

#变量组可以随便更改，显示的位置也可以在游戏随便更改。整个白之绊，说实话有这么一个脚本就足够了——其它都可以画在图片上。

#用处：制做自制地图战斗(并行处理把角色生命带入变量)；自制商店(白之绊)；自制各类小游戏(比如接金币，带入得分)。
 
#使用方法
 #main前插入，然后打开26号、27号开关启动脚本。26号开关控制本脚本的开关；27号开关打开表示强行刷新。(开关编号也可以在脚本开头更改)

#脚本中：$var = [[1,0,0],[2,32,32],[3,64,32]]

#这句的意思是在(0,0)显示1号变量；(32,32)显示2号变量；(64,32)显示3号变量。依此类推，可以显示无数多的变量。

#如果需要更新显示的变量号，只要在游戏中放入$var = [[变量编号，x坐标，y坐标]，[变量编号，x坐标，y坐标]]等内容；然后再次打开27号开关即可。
#==========================================================================
# 本脚本来自www.66rpg.com，用于任何游戏请保留此信息。别以为加密就可以del哦
#==========================================================================

VAR_SWITCH =990         # 26号开关打开此脚本才工作，关闭则停止运算，并且透明
VAR_REFRESH_SWITCH = 991  # 27号开关控制强制刷新，使用时机：1、把窗口由透明变为不透明(包括第一次使用时)，2、游戏中用脚本更改了$var

$var = []
$var = [[1,0,0,1,true],[2,32,32,2,true],[3,128,32,3,false]] #所有需要显示在地图并且刷新的变量，可在游戏中用脚本更改。
                   #格式：[变量编号，x坐标，y坐标，字体编号,跳动开关]

#==============================================================================
# ■ Window_XY
#------------------------------------------------------------------------------
# 　显示坐标的窗口。
#==============================================================================
class Window_Var < Window_Base#注意前面那个window_xy是文件名
 #--------------------------------------------------------------------------
 # ● 初始化窗口
 #--------------------------------------------------------------------------
 def initialize
   super(-16, -16, 640+32, 480+32)#最后面那个数字是宽要显示多个需要改大,前面一个是长~
   self.contents = Bitmap.new(width - 32, height - 32)
   self.back_opacity = 255  # 这个是背景透明
   self.opacity = 255       # 这个是边框和背景都透明
   self.contents_opacity = 255       # 这个是内容透明
   self.visible = false
   if $game_temp.in_battle
     self.z=402
   else
     self.z=9999
   end   
   @var = $var
   @var_a = []
   for var_draw in $var
     @var_a[var_draw[0]] = $game_variables[var_draw[0]]
   end    
   refresh
 end

#--------------------------------------------------------------------------
# ● 刷新
#--------------------------------------------------------------------------
 def refresh
   if $game_temp.in_battle
     self.z=402
   else
     self.z=9999
   end
   if $game_switches[VAR_SWITCH]
     file = RPG::Cache.numeric("numS") ####
     sign = RPG::Cache.numeric("negative_sign") ####
     
     @var = $var         # 记录现在变量数组结构
     self.contents.clear # 清除以前的东西
     for var_draw in @var
       @var_a[var_draw[0]] =0 if @var_a[var_draw[0]] == nil ####
       
       if var_draw[4] == true #### 数字跳动
         if $game_variables[var_draw[0]] > @var_a[var_draw[0]]
           @var_a[var_draw[0]] += 1
         end
         if $game_variables[var_draw[0]] < @var_a[var_draw[0]]
           @var_a[var_draw[0]] -= 1
         end
       else
         @var_a[var_draw[0]] = $game_variables[var_draw[0]] # 记录现在的游戏变量
       end
       #self.contents.draw_text(var_draw[1],var_draw[2],640,32,@var_a[var_draw[0]].to_s)
       #############
        value = @var_a[var_draw[0]].to_i
        bias_x = var_draw[1]
        bias_y = var_draw[2]
        if var_draw[3] == nil
          element = 0 
        else
          element = var_draw[3] #字体颜色
          element = 4 if element > 4
          element = 0 if element < 0     
        end
        d_x = 0
        if value < 0 #如果小于0
              self.contents.blt(bias_x + d_x,bias_y+sign.rect.height / 5/2, sign, Rect.new(0, 
              element * sign.rect.height / 5,
              sign.rect.width, sign.rect.height / 5))
              d_x += (RPG::Sprite::WIDTH + 12)
              value = value.abs
        end         
        fig = value.size - 1
        valid_flag = false
         while fig >= 0 #绘制HP伤害
           if valid_flag == false && fig >= 1
             if((value / (10 ** fig)) != 0)               
              valid_flag = true            
             else
              fig -= 1
              next
             end
           end
            self.contents.blt(bias_x + d_x, bias_y, file, Rect.new((value / (10 ** fig)) *
              file.rect.width / 10, element * file.rect.height / 5,
              file.rect.width / 10, file.rect.height / 5))
            d_x += (RPG::Sprite::WIDTH + 12)
            value %= 10 ** fig      
            fig -= 1
         end
   
      #############
     end
   end
 end
#--------------------------------------------------------------------------
# ● 判断文字刷新。节约内存用
#--------------------------------------------------------------------------
 def judge
   for var_draw in $var
     if @var_a[var_draw[0]] != $game_variables[var_draw[0]] #如果现在记录的变量和游戏变量不同，刷新
       return true
     end
   end
   if $game_switches[VAR_REFRESH_SWITCH]  # 强制刷新的时候，刷新
     $game_switches[VAR_REFRESH_SWITCH] = false
     return true 
   end
   return false
 end
end

class Scene_Map
 attr_reader :var_window
 alias xy_66rpg_main main
 def main
   @var_window = Window_Var.new
   @var_window.opacity = 0
   xy_66rpg_main
   @var_window.dispose
 end
 #--------------------------------------------------------------------------
 # ● 刷新画面
 #--------------------------------------------------------------------------
 alias var_66rpg_update update
 def update
   var_66rpg_update
   if $game_switches[VAR_SWITCH]
     @var_window.visible = true      
     @var_window.refresh if @var_window.judge
   else
     @var_window.visible = false
   end
 end
end
#==========================================================================
# 本脚本来自www.66rpg.com，用于任何游戏请保留此信息。别以为加密就可以del哦
#==========================================================================


class Scene_Battle
 attr_reader :var_window
 alias xy_66rpg_main main
 def main
   @var_window = Window_Var.new
   @var_window.opacity = 0
   xy_66rpg_main
   @var_window.dispose
 end
 #--------------------------------------------------------------------------
 # ● 刷新画面
 #--------------------------------------------------------------------------
 alias var_66rpg_update update
 def update   
   var_66rpg_update
   if $game_switches[VAR_SWITCH]
     @var_window.visible = true      
     @var_window.refresh if @var_window.judge
   else
     @var_window.visible = false
   end   
 end
end
