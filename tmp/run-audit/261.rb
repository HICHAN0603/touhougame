#==============================================================================
# ■ 弹幕系统    (移植自《永不复还(500F)》Scripts 第156段)
#------------------------------------------------------------------------------
# 　Sprite_Bullet = 地图上的实时弹幕精灵；new_bullet = 从对象池取槽位放一发弹；
# 　bullet_fllow = 算「子弹指向玩家」的角度；$movex/$movey = 三角函数查找表。
#
# 　占用的全局资源(TOUHOU 这边原先全部是空槽)：
# 　  $game_variables[250] 弹幕数组    [251] 数组指针    [252] 弹幕变量
# 　  $game_variables[253] 伤害系数    [277] 火花角度    [278] 玩家死亡标记
# 　  $game_switches[171] 弹幕更新开关              [174] 消弹开关
#
# 　用法：置 $game_switches[171]=true 开闸，然后调
# 　  new_bullet([bitmap, src_rect, x, y, z, zoom_x, zoom_y, angle, speed, kind, damage])
# 　  x/y 是「格子坐标*128」；kind: 1发弹特效 2神枪 3神枪2 4极限火花 5火花装饰。
#
# 　移植时的两处改动：
# 　  1. 源工程用 V19 记玩家死亡，TOUHOU 的 V19 已被「第三trois章B线进程」占用，
# 　     改到空槽 V278。
# 　  2. 删掉了源工程对地图 479 / 573 的边界特判(那是源工程自己的地图号)。
#==============================================================================
class Sprite_Bullet < Sprite
  attr_accessor   :time
  attr_accessor   :rx
  attr_accessor   :ry
  attr_accessor   :rangle
  attr_accessor   :kind
  attr_accessor   :speed
  attr_accessor   :damage
  attr_accessor   :dead
  #--------------------------------------------------------------------------
  # ● 初始化对象
  #--------------------------------------------------------------------------
  def initialize(viewport,id)
    super(viewport)
    @rx=0
    @ry=0
    @id=id
    @rangle=0
    @time=0
    @kind=0
    @speed=0
    @damage=0
    @dead=true
    @bit_id=0
    @var=0
  end
  def reset(bitmap,rect,x,y,z,zoom_x,zoom_y,angle,speed,kind,damage,var=0)
    @dead=false
    self.bitmap=bitmap
    case bitmap
    when RPG::Cache.picture("bullet1")
      @bit_id=1
    when RPG::Cache.picture("bullet2")
      @bit_id=2
    end
    self.src_rect=rect
    self.visible=true
    @rx=x
    @ry=y
    self.z=z
    while angle>360 do
      angle-=360
    end
    while angle<0 do
      angle+=360
    end
    @rangle=angle%360
    self.angle=360-@rangle
    @speed=speed
    @kind=kind
    self.opacity=255
    if @kind==1
      self.opacity=205
    end
    if @kind<=3 && @kind !=1
      self.zoom_x=zoom_x*1.2
      self.zoom_y=zoom_y*1.2
    end
    if @kind>=2
      self.blend_type=1
    else
      self.blend_type=0
    end
    @time=0
    @var=var
    @damage=damage
    self.ox=rect.width/2
    self.oy=rect.height/2
  end
  #--------------------------------------------------------------------------
  # ● 释放
  #--------------------------------------------------------------------------
  def dispose
    super
  end
  def screen_x
    return (@rx - $game_map.display_x + 3) / 4 +16
  end
  def screen_y
    y = (@ry - $game_map.display_y + 3) / 4 + 16
    return y
  end
  #--------------------------------------------------------------------------
  # ● 更新画面
  #--------------------------------------------------------------------------
  def update
    super
    @dead=true if $game_switches[174]
    if @dead
      self.zoom_x-=0.1
      self.zoom_y-=0.1
      if self.zoom_x<=0
        self.zoom_x=0
      end
      return
    end
    @time+=1

    
# ★ 渐渐转向：@var 是 [:turn, 目标角度, 每帧转多少]
if @var.is_a?(Array) && @var[0] == :turn
  target = @var[1]
  step = @var[2] || 1.0
  diff = (target - @rangle + 540) % 360 - 180   # 最短转向
  if diff.abs <= step
    @rangle = target % 360
  else
    @rangle = (@rangle + (diff > 0 ? step : -step)) % 360
  end
  @rangle = (@rangle + 360) % 360
  self.angle = 360 - @rangle
end
    
  # ★ 变速
if @var == :accel && @speed < 12.0
  @speed += 0.2
elsif @var == :decel && @speed > 0.5
  @speed -= 0.03
elsif @var == :wave
  @speed = 3.0 + Math.sin(@time / 10.0) * 2.0
end

    @rx+=$movex[(@rangle*10).to_i]*@speed*4
    @ry+=$movey[(@rangle*10).to_i]*@speed*4
    $game_variables[250][@id][2]=@rx
    $game_variables[250][@id][3]=@ry
    
    case @kind
    when 1 #发弹效果
      if self.zoom_x>1.0 && self.opacity>=10
        self.zoom_x-=0.1;self.zoom_y-=0.1;self.opacity-=10
      end
      if @time>=24
        @dead=true
        self.zoom_x=0
      end
    when 2 #神枪
      if @time<=60
        px=$game_player.real_x
        py=$game_player.real_y-24
        self.angle=360-bullet_fllow(@rx,@ry,px,py)
      elsif @time<=100
        @rx+=$movex[((540-self.angle)%360*10).to_i]*3
        @ry+=$movey[((540-self.angle)%360*10).to_i]*3
      elsif @time<=140
        for i in 0...3
          @rx+=$movex[((360-self.angle)%360*10).to_i]*60
          @ry+=$movey[((360-self.angle)%360*10).to_i]*60
          xx=(self.x-$game_player.screen_x).abs-3
          yy=(self.y-$game_player.screen_y+22).abs-3
          if xx*xx+yy*yy<=400
            @time=300
            $game_player.animation_id=331
            if @damage*(1+$game_variables[253])>=$game_actors[1].hp
              $game_variables[278]=1
              $game_actors[1].hp-=@damage*(1+$game_variables[253])
              $game_temp.common_event_id =12#生命小于0
            else
              $game_actors[1].hp-=@damage*(1+$game_variables[253])
              Audio.se_play("Audio/SE/se_pldead00",80)
            end
            break
          end
        end
      elsif @time<=310
        self.opacity-=25
        if self.opacity<=10
          @dead=true
          self.visible=false
        end
      end
    when 3 #神枪2
      if @time<=20
        px=$game_player.real_x
        py=$game_player.real_y-24
      elsif @time<=40
        @rx+=$movex[((540-self.angle)%360*10).to_i]*3
        @ry+=$movey[((540-self.angle)%360*10).to_i]*3
      elsif @time<=60
        for i in 0...3
          @rx+=$movex[((360-self.angle)%360*10).to_i]*60
          @ry+=$movey[((360-self.angle)%360*10).to_i]*60
          xx=(self.x-$game_player.screen_x).abs-3
          yy=(self.y-$game_player.screen_y+22).abs-3
          if xx*xx+yy*yy<=400
            @time=300
            $game_player.animation_id=331
            if @damage*(1+$game_variables[253])>=$game_actors[1].hp
              $game_variables[278]=1
              $game_actors[1].hp-=@damage*(1+$game_variables[253])
              $game_temp.common_event_id =12#生命小于0
            else
              $game_actors[1].hp-=@damage*(1+$game_variables[253])
              Audio.se_play("se_pldead00",80)
            end
            break
          end
        end
      elsif @time<=310
        self.opacity-=25
        if self.opacity<=10
          @dead=true
          self.visible=false
        end
      end
    when 4 #极限火花
      if @time==1
        @var=[@rx,@ry]
        self.oy=40
        px=$game_player.real_x
        py=$game_player.real_y-24
        @rangle=bullet_fllow(@rx,@ry,px,py)
        self.angle=180-@rangle
        @rangle=@rangle%360
        self.zoom_x=0.02
        self.zoom_y=2.0
      end
      @rx=@var[0]+rand(4)-2
      @ry=@var[1]+rand(4)-2
      if @time==40
        Audio.se_play("Audio/SE/charge",100)
      end
      if @time>50 && @time<=80
        self.zoom_x+=0.03
      end 
      if @time>=50 && @time%16==0 && @time<300
        new_bullet([RPG::Cache.picture("laser"),Rect.new(512,0,256,192),@rx,@ry,10,self.zoom_x*0.27,1,180-self.angle,0,5,0,[@rx,@ry,@id]])
      end
      if @time>=50 && @time%10==0 && @time<=300
        Audio.se_play("Audio/SE/spark1",60)
      end
      if @time>=70 && @time<280 && @time%10==0
        a=rand(30)/10.0
        b=rand(3600)/10.0
        c=rand(2)*32
        Audio.se_play("Audio/SE/se_tan01",90)
        for i in 0...15
          new_bullet([RPG::Cache.picture("bullet2"),Rect.new(96+c,0,32,32),@rx,@ry,8,1,1,i*24+b,2.5+a,0,150000])
        end
      end
      if @time>=120 && @time<=300
        px=$game_player.real_x
        py=$game_player.real_y-24
        a=(180+bullet_fllow(@var[0],@var[1],px,py))%360
        if (a-@rangle).abs>0.5
          if @rangle<a
            a1=a-@rangle
            a2=@rangle+360-a
            if a1<a2
              @rangle-=0.5
            else
              @rangle+=0.5
            end
          else
            a1=@rangle-a
            a2=a+360-@rangle
            if a1>a2
              @rangle-=0.5
            else
              @rangle+=0.5
            end
          end
          @rangle=(@rangle+360)%360
          self.angle=180-@rangle
        else
          @rangle=a
        end
      end
      if @time>=300
        self.zoom_x-=0.03
        if self.zoom_x<=0
          self.zoom_x=0
          @dead=true
        end
      end
      $game_variables[277]=@rangle
    when 5 #极限火花装饰
      @rangle=$game_variables[277]
      self.angle=180-@rangle
      @rx=@var[0]+(20+@time*60) * Math.cos((@rangle-90)/57.3)
      @ry=@var[1]+(20+@time*60) * Math.sin((@rangle-90)/57.3)
      self.zoom_y=0 if @time<3
      if @time>2 && @time<=15
        self.zoom_y=1
        self.zoom_x+=0.04
      end
      if @time%1==0
        xx=(self.x-$game_player.screen_x).abs/self.zoom_x
        yy=(self.y-$game_player.screen_y+22).abs/self.zoom_x
        if xx*xx+yy*yy<=13000
          damage=1000000
          if damage*(1+$game_variables[253])>=$game_actors[1].hp
            $game_variables[278]=1
            $game_actors[1].hp-=damage*(1+$game_variables[253])
            $game_temp.common_event_id =12#生命小于0
          else
            $game_actors[1].hp-=damage*(1+$game_variables[253])
          end
        end
      end
    end
# ★ 开花：支持 [:bloom, 层数, 延迟帧, 每层弹数, 花瓣加速, 花瓣转向目标, 花瓣每帧转]
if @var == :bloom
  # 原版：20 帧后炸 8 发
  if @time == 20
    for j in 0...8
      new_bullet([self.bitmap, self.src_rect, @rx, @ry, 200,
                  1.0, 1.0, j * 45, 4.0, 0, @damage])
    end
    @dead = true
    self.visible = false
  end
elsif @var.is_a?(Array) && @var[0] == :bloom
  if @time == @var[2]
    layer = @var[1]
    count = @var[3] || 6
    accel = @var[4] || 0              # ← 第 5 个：花瓣加速度，0 = 不加速
    turn_target = @var[5]             # ← 第 6 个：花瓣转向目标，nil = 不转向
    turn_step = @var[6] || 2.0        # ← 第 7 个：花瓣每帧转多少
    
    for j in 0...count
      angle_step = 360.0 / count
      
      # 决定花瓣的 @var
      petal_var = nil
      if turn_target != nil
        petal_var = [:turn, turn_target, turn_step]
      elsif accel > 0
        petal_var = :accel
      end
      
      if layer > 0
        new_bullet([self.bitmap, self.src_rect, @rx, @ry, 200,
                    1.0, 1.0, j * angle_step, 3.0, 0, @damage,
                    [:bloom, layer - 1, 20, count, accel, turn_target, turn_step]])
      else
        new_bullet([self.bitmap, self.src_rect, @rx, @ry, 200,
                    1.0, 1.0, j * angle_step, 4.0, 0, @damage,
                    petal_var])
      end
    end
    @dead = true
    self.visible = false
  end
end
     # ★ 慢慢往回缩小
    if @var == :shrink && self.zoom_x > 1.0
      self.zoom_x -= 0.02
      self.zoom_y -= 0.02
      self.zoom_x = 1.0 if self.zoom_x < 1.0
      self.zoom_y = 1.0 if self.zoom_y < 1.0
    end
    
    self.x=screen_x
    self.y=screen_y
 #   self.z=2000
    if @bit_id==2 && self.src_rect.y==192 #大玉
      self.angle=(@time*8)%360
    end
    if @time<=10 && @kind !=1 && self.zoom_x>1
      self.zoom_x/=1.019
      self.zoom_y/=1.019
      if @time==10
        self.zoom_x=1
        self.zoom_y=1
      end
    end
    w=($game_map.width)*32
    h=$game_map.height*32
    if @kind==5
      h=28*32
    end
    if @rx/4>w+self.ox || @rx/4<0-self.ox || @ry/4>h+self.oy || @ry/4<0-self.oy
      @dead=true
      self.visible=false
    else
      judge if @damage>0
    end
    #  update_animation
  end
  def judge
    xx=(self.x-$game_player.screen_x).abs-3
    yy=(self.y-$game_player.screen_y-12).abs-3
    case @bit_id
    when 1
      case self.src_rect.y
      when 16,32,80,96,112,128,144,160,176
        make_damage if xx*xx+yy*yy<=3*3
      when 48,64,192
        make_damage if xx*xx+yy*yy<=5*5
      end
    when 2
      case self.src_rect.y
      when 0
        return if @kind==2
        make_damage if xx*xx+yy*yy<=10*10
      when 32
        make_damage if xx*xx+yy*yy<=12*12
      when 64,96,128
        make_damage if xx*xx+yy*yy<=7*7
      when 192
        make_damage if xx*xx+yy*yy<=15*15
      end
    end
    
  end
  def make_damage
    @dead=true
    self.visible=false
    $game_player.animation_id=331
    if @damage*(1+$game_variables[253])>=$game_actors[1].hp
      $game_variables[278]=1
      $game_actors[1].hp-=@damage*(1+$game_variables[253])
      $game_temp.common_event_id =12#生命小于0
    else
      $game_actors[1].hp-=@damage*(1+$game_variables[253])
      Audio.se_play("Audio/SE/se_pldead00",80)
    end
  end
end

def new_bullet(arr)
  for i in $game_variables[251]...1500
    if $game_variables[250][i]==nil
      $game_variables[250][i]=arr
      $game_variables[251]=i+1
      return i
    end
  end
  for i in 0...15000
    if $game_variables[250][i]==nil
      $game_variables[250][i]=arr
      $game_variables[251]=i+1
      return i
    end
  end
  #p "溢出"
  return
end

def bullet_fllow(x1,y1,x2,y2)
	  angle=0
    sw=false
    if y1.to_i == y2.to_i
      angle= x1>x2 ? 270 : 90
      sw=true
    end
    if x1.to_i == x2.to_i
      angle= y1>y2 ? 0 : 180
      sw=true
    end
    return angle if sw
    angle=(y1-y2)/(x1-x2)
    angle=90+Math.atan(angle)*57.3
    angle+=180 if x1>x2
    return angle
end
  
$movex=[]
$movey=[]
for i in 0..3600
	if i%900 !=0 
		xx=Math.tan((90-i/10.0)/57.3)
		$movex[i]=Math.sqrt(1.0/(1+xx*xx))
		$movey[i]=-$movex[i]*xx
		if i>1800 
      $movex[i]=-$movex[i];$movey[i]=-$movey[i]
    end
	end
	$movex[0]=0;$movex[900]=1;$movex[1800]=0;$movex[2700]=-1;$movex[3600]=0
	$movey[0]=-1;$movey[900]=0;$movey[1800]=1;$movey[2700]=0;$movey[3600]=-1
end


#==============================================================================
# ■ Spriteset_Map（弹幕接入点）
#------------------------------------------------------------------------------
# ★ 2026-09-11 修正：这三处钩子原本挂在段32「·Spriteset_Map」上，但那个类在本
#   工程里被反复重新打开 —— 段175 灯光、段210/211/212 双远景、段215 黑块。
#   其中**段212「★双远景功能_Map」把 initialize / dispose / update 三个方法全部
#   完整重写了一遍，一处 alias 都没留**，于是段32 里挂的钩子一次都没有跑到过。
#
#   后果：$game_variables[250] 一直停在初值 Fixnum 0，new_bullet 里的
#   $game_variables[250][i] 变成了 Ruby 1.8 的 0[i]（返回整数的二进制位，
#   永远不是 nil），两轮找空位的循环全部落空 → 每次都 p "溢出" 并返回 nil，
#   屏幕上一颗子弹都不会出现。
#
#   所以钩子必须挂在**全工程最后一个重新打开 Spriteset_Map 的地方**，也就是本段
#   （索引 241，在所有 Spriteset_Map 相关段 32/175/210/211/212/215 之后、Main 之前）。
#   三处一律用 alias 链，段212 的远景、段215 的黑块、段175 的灯光都不受影响。
#==============================================================================
class Spriteset_Map
  #--------------------------------------------------------------------------
  # ● 初始化对像（接入弹幕）
  #--------------------------------------------------------------------------
  alias danmaku_initialize initialize
  def initialize
    # 先把池和 @bullet 备好：段212 的 initialize 会在它自己末尾调一次 update，
    # 而 update 名字现在解析到的是下面这个（本段重定义过的）版本。
    @bullet = []
    # 池必须是数组。这里用 is_a?(Array) 而不是原来的 == 0 —— 不管它停在初值 0
    # 还是被别的什么东西占过，都拉回成正牌数组，否则 new_bullet 会一路打印 "溢出"。
    $game_variables[250] = [] unless $game_variables[250].is_a?(Array)
    danmaku_initialize
    # 弹幕：按全局池恢复已有子弹（要放在 danmaku_initialize 之后，@viewport2 才在）
    for i in 0...$game_variables[250].size
      if $game_variables[250][i] == nil
        @bullet.push(nil)
      else
        @bullet.push(Sprite_Bullet.new(@viewport2, i))
        @bullet[i].reset(*$game_variables[250][i])
      end
    end
  end
  #--------------------------------------------------------------------------
  # ● 释放（释放弹幕）
  #--------------------------------------------------------------------------
  alias danmaku_dispose dispose
  def dispose
    # 释放弹幕 —— 要赶在 danmaku_dispose 把 @viewport2 关掉之前
    if @bullet != nil
      if $game_variables[250].is_a?(Array)
        for i in 0...$game_variables[250].size
          @bullet[i].dispose if @bullet[i] != nil
        end
      end
    end
    @bullet = []
    danmaku_dispose
  end
  #--------------------------------------------------------------------------
  # ● 刷新画面（刷新弹幕）
  #--------------------------------------------------------------------------
  alias danmaku_update update
  def update
    danmaku_update
    return if @bullet == nil
    return unless $game_variables[250].is_a?(Array)
    # 池被清过（V250 变短）时，把 @bullet 尾部残留的旧精灵裁掉。
    # 少了这一步，清池后新发的子弹会撞上残留的旧精灵：既不会被 reset，
    # 还会被旧精灵身上的 @dead 连累，一出生就被当成"已死"回收掉。
    while @bullet.size > $game_variables[250].size
      s = @bullet.pop
      s.dispose if s != nil && !s.disposed?
    end
    # 刷新弹幕（$game_switches[171] 为总闸）
    if $game_switches[171]
      for j in 0...$game_variables[250].size
        i = $game_variables[250].size - 1 - j
        if $game_variables[250][i] != nil
          if @bullet[i] == nil
            @bullet[i] = Sprite_Bullet.new(@viewport2, i)
            @bullet[i].reset(*$game_variables[250][i])
          end
          @bullet[i].update
          if @bullet[i].dead && @bullet[i].zoom_x == 0
            @bullet[i].dispose
            @bullet[i] = nil
            $game_variables[250][i] = nil
            # ★ 指针回退：池指针 $game_variables[251] 原来只增不减 —— 回收了
            #   空位也不拨回去，于是它一路涨到 1500 就永远停在那一段，数组再也
            #   缩不回来。同时只有一百来发在飞，这里却每帧要空扫 1500 次。
            #   回收时把指针拨回较小的下标，池就会贴着真实用量走。
            if i < $game_variables[251]
              $game_variables[251] = i
            end
          end
        end
      end
    end
  end
end

