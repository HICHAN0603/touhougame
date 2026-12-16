#================================================================
# 本脚本来自www.66RPG.com，使用和转载请保留此信息
#===================================================================
#——————————————————————————————————————
#魔物图鉴+介绍
#
#战斗终了时自动添加敌人进入图鉴(class Scene_Battle start_phase5 追加。

#目前与各种战斗系统没有发现冲突)
#★★★★★★ 修改说明：只有"加入图鉴"属性为A的敌人才会加入图鉴 ★★★★★★
#使用方法：$scene = Scene_MonsterBook.new
#数据库中属性里面那些种族特效的位置，建议把默认的“对 不死”之类改成“不死”，
#不然显示会很奇怪
#由于雷达图的设计问题，只支持8项属性
#默认种族特效处理属性中编号9到编号16，
#如果你做了修改请自行改动380行左右的for i in 9..16这一句代码
#显示各种信息位于630行左右，想不显示的话只要删除相应语句
CHARA_INFO=[]#怪物的介绍，对应怪物id,空格为换行，

#同时也会自动换行，没有写介绍的怪物会自动显示“无详细信息”
CHARA_INFO[334] = "只会喵喵叫的猫形怪，勇者收养三年后，终于知道它其实是魔王的间谍，勇者惊问为何骗自己到现在，它答“喵喵喵喵喵喵喵喵喵喵喵喵喵喵喵喵喵喵喵喵喵喵。”"
CHARA_INFO[335] = "尾针带剧毒，猎户举弩蹲了七天终于等到它回巢，瞄准时阴蜂说你保险没开，猎户低头检查，阴蜂趁机飞走，猎户追了二里地才想起来自己的弩根本没保险。" 
CHARA_INFO[336] = "浑身烂木头的千年树妖，樵夫抡斧要砍时它突然咳嗽一声说你看我身上这些蘑菇，樵夫凑近一看全是普通野菇，树精补充道：“你忍心让六十朵蘑菇成为孤儿吗？”"
CHARA_INFO[337] = "背上驮着城堡的巨型蜗牛，国王派骑士去讨伐，骑士走了三年终于追上它，拔剑时蜗牛回头说：“你来晚了，城堡上个月就搬走了，我现在是空壳出租。”"
CHARA_INFO[338] = "专吃活人，今天抓住一个骑士正要咬，骑士喊自己三个月没洗澡了，蚁虫闻了闻把他放下了，骑士刚松口气，蚁虫又说骗你的我吃素，吃掉了他身上长的蘑菇。"
CHARA_INFO[340] = "普通的士兵每天都在努力干活，但是自己一直都是普通的士兵，于是他终于选择摆烂了，也终于被优化了。"
CHARA_INFO[341] = "高级的士兵比起普通的士兵也许是混的工龄更久吧，但是下一次就见这位士兵时也许就是普通的士兵了。"
CHARA_INFO[342] = "狞笑的恶魔一直在笑，虽然它并不知道自己为什么要笑。在它参加同事葬礼时它也只能保持狞笑，虽然这个时候它为这个天天偷它饭后甜点的同事的死而感到高兴。"
CHARA_INFO[343] = "一次圣诞节时，南瓜公爵被抬到市场上出售，由于它公爵的高贵而古老的额血统，它成功走进了过期打折区。"
CHARA_INFO[344] = "勤劳的女仆一直在勤劳的工作，但是她的薪资只比精明的女仆高绩效的部分，于是她逐渐变成了精明的女仆。"
CHARA_INFO[345] = "精明的女仆一直在偷懒不工作，但是她的薪资只比勤劳的女仆少绩效的部分，最后她被咲夜发现摸鱼并不给劳动补偿开除。"
CHARA_INFO[346] = "如果一本书的每一个字都被逐渐修改过，最后这本书还是这本书吗？不过这个问题对拥有智慧的书来说显然太无聊了……"
CHARA_INFO[348] = "战斗前会像活人一样热身掰手腕压腿，结果每次都会把自己的大腿骨压脱臼，所以要花十分钟把它装回去…………"
CHARA_INFO[346] = "如果一本书的每一个字都被逐渐修改过，最后这本书还是这本书吗？不过这个问题对拥有智慧的书来说显然太无聊了……"
CHARA_INFO[349] = "饿死的缚灵，每天坚持在粮仓里做仰卧起坐，幻想能靠运动忘掉饥饿感，结果瘦得更快了，做完一套发现自己已经透明了一半。"
CHARA_INFO[350] = "邪道的女巫被魔法协会除名后改行当了炼金术讲师，第一堂课教学生如何用青蛙腿熬制飞行药水，但是她自己再也下不来了。"
CHARA_INFO[352] = "传统的僵尸穿着清朝官服一蹦一跳地追人，跳了三天三夜终于追上了，它表示自己比起思考先迈左脚还是右脚，更愿意坐轮椅。"
CHARA_INFO[353] = "喋血的屠夫，围裙上永远沾着洗不掉的血渍，但没人知道他其实晕血，每次砍完猎物都会转过头去干呕十分钟。"
CHARA_INFO[354] = "飘荡的幽灵，每天晚上都在古堡里拖着锁链走来走去，走了三百年才想起来自己其实可以飞，锁链也只是摆设，从此改行做了深夜蹦迪领舞，"
CHARA_INFO[355] = "追命的狂魂，传说被它盯上的人活不过三天，事实上它追了七个目标，前六个都是自己跑得太急摔下悬崖的，第七个终于被追上了，它喘着粗气说只是想吃一口热饭。"
CHARA_INFO[357] = "独角的兜虫头顶的角比身体还长，每次打架前都要先量一下对方的头围确认自己的角能不能顶进去，量完发现对方头太大，默默退回去说“今天状态不好，改日再战”，后来成了森林里著名的鸽王。"
CHARA_INFO[358] = "守矢的风魔身上缠着数不清的注连绳，据说能呼风唤雨，实际上每次施法前都要先确认风向，有次算错了顺逆风，一口风把自己吹到了隔壁山头，三天后才走回来。"
CHARA_INFO[359] = "醍醐的蝴蝶翅膀上的花纹据说能让人产生幻觉，但它本人对此一无所知，每天只是勤勤恳恳地在花丛里采蜜，采了三十年才发现自己原来是靠吓人吃饭的，从此再也不采蜜了，专心做了一朵移动的路标。"
CHARA_INFO[360] = "砍杀的人狼满月之夜会变身为狼人手持巨斧追杀猎物，但它变身之后视力会急剧下降，看不清五米以外的东西，每次追人都是靠听声辩位，也许杀伤力其实不如路边的野狗。"
CHARA_INFO[361] = "狂吠的狼妖在满月的叫声能震碎玻璃，但它自己不知道这件事，每次半夜嚎叫都会把全村人的窗户震碎，于是它强行改变了自己的生物钟，从此早起早睡做了一头乖狼。”"
CHARA_INFO[362] = "自然的精灵据说能听懂所有花草树木的语言，但是由于啥都能听见太吵了于是扎聋自己的耳朵，自刎归天。"
CHARA_INFO[363] = "毒蟲的蠹虫浑身毒腺能毒倒一头大象，但它体型太小，每次咬人都要踮起脚尖努力够到对方的脚踝，够不到的时候就坐在原地生闷气，等对方自己踩上来。"
CHARA_INFO[364] = "山中的翼龙翅膀展开能遮住半边天，但它有严重的恐高症，每次起飞前都要做半小时心理建设，飞上去以后闭着眼睛乱撞，最后表示自己下次会坐电梯上去。"
CHARA_INFO[365] = "五毒的蜘蛛网上花纹据说能咒杀猎物，但它织一张网要花三天，织完以后等猎物等了五天都没等到，最后自己饿得受不了把网吃了重新织了一张，从此过上了自产自销的循环生活。"
CHARA_INFO[366] = "竹叶的毒蛇通体翠绿趴在竹子上完全看不出来，但它每次咬人前都会忍不住先吐一下信子提醒对方“我要来了”，猎物跑了以后它趴在原地反省，然后下一次继续吐信子，至今没咬到过任何人。"
CHARA_INFO[368] = "机械的海盗的右臂是铁钩、左腿是木桩，肚子里还装着一台不知道从哪拆来的蒸汽机，每天走路都咔咔响。有次出海遇到暴风雨，他站在船头大喊“全速前进”，结果蒸汽机炸了，把他炸到了桅杆上，配上一头黑秀发有点像拖把。"
CHARA_INFO[369] = "方术的海盗不拿刀不拿枪，拿了根木棍当魔法杖出海。他拦住商船后都会因为自身的气质被认成是乞丐讨饭。"
CHARA_INFO[370] = "浪人的海盗说是海盗其实没有船，独自扛着一把太刀沿着海岸线徒步走。遇到海船就跳上去打劫，但是他打人都是用脚踹，因为刀是塑料做的。"
CHARA_INFO[372] = "鳞甲的鬼鱼的浑身上下披着比铁还硬的鳞片，刀枪不入水火不侵。有次被渔夫捞上来以后在甲板上蹦了一整夜，渔夫拿菜刀砍了它三十七刀，刀口全卷了，最后渔夫叹了口气把它扔回海里，但是他出水即死。"
CHARA_INFO[373] = "食梦的小兽体毛蓬松像一团移动的棉花糖，每天深夜钻进人类的卧室偷吃梦境。它最喜欢的口味是噩梦，嘎嘣脆，但有个问题——它每次吃饱以后会忍不住在枕头上睡一觉，第二天早上被主人发现，主人以为它是抱枕，把它塞进被子里抱了一整天。"
CHARA_INFO[374] = "春残的水仙听名字是一朵快要凋谢的花，但其实它是水中的仙女。每天在海中用声音诱惑过往的船只，但是完全没有效果。据当事人说完全没听到有人唱歌的声音，因为她发出的声波是超声波。"
CHARA_INFO[375] = "残无的海兽体型像一座小岛，每年春天都会浮出海面晒太阳。有艘船在它背上扎营做饭住了半个月，临走时船长用石头在它背上刻了“到此一游”，海兽感觉到了痒，翻了个身，把船掀了，然后继续晒太阳。"
CHARA_INFO[376] = "水域的黏球通体半透明像一团果冻，在水里漂来漂去。它没有眼睛没有嘴巴，全靠感知水流来认路，结果有一天水流被一块石头改了方向，它在同一个漩涡里转了一百三十七圈才意识到自己根本没在前进。"
CHARA_INFO[378] = "和服的魔女穿着一件压箱底三百年的古着和服，腰带里塞着七十二张符咒。有次追猎物时跑太急，符咒撒了一地，她一张一张捡回来，捡到第七十二张时发现那张其实是三年前买的超市小票。"
CHARA_INFO[379] = "马戏的小丑脸上画着永远擦不掉的微笑彩妆，据说是因为当年颜料买错了型号。每次出场表演都会扔出十七个彩球，其中有六个是橘子，三个是土豆，八个是真正的彩球——连他自己都分不清，观众也分不清，但鼓掌鼓得很开心。"
CHARA_INFO[380] = "风骚的蛇女只是一名妖艳女子，蛇是她养的宠物。据说她的目光能让男人石化。她每次出门前都要花三个小时梳头化妆，结果今天刚出门就遇到一面大镜子，她对着镜子看了自己一眼，自己把自己石化了，三天后才解除。LOVE DIVE概念本身。"
CHARA_INFO[381] = "永远的双斧手里拎着两把比门板还宽的巨斧，据说每一把都有八十斤重。他每次战斗前都会先抡两圈热身，结果有次左手抡到一半手滑了，斧头飞出去切断了右边那棵树的树冠，树冠落下来砸烂了他带了三天的午饭，他蹲在原地沉默了一个下午。"
CHARA_INFO[382] = "须臾的单斧跟永远的双斧是表兄弟，但只拎一把斧头，理由是一把比较轻便跑得快。有次兄弟俩比赛砍树，永远的双斧砍了三十七棵，须臾的单斧砍了一棵——因为第一棵树倒下来的时候把他砸晕了，他醒过来以后说“你赢了，但是我躺得比你平”。"
CHARA_INFO[383] = "银色的意志貌似只是一只涂了银粉的史莱姆，并没有什么增加很多经验的设定。水域的粘球是它的未曾谋面的兄弟，它们都是史莱姆。"
CHARA_INFO[385] = "地下的恶灵生前是个负债累累的矿工，死后也不肯离开矿洞，每天晚上都拎着一盏已经烧了二百年的煤油灯在巷道里巡逻。有次盗墓贼闯进来挖矿，恶灵飘过去照了一下他的脸，盗墓贼吓得扔下镐子就跑，恶灵捡起镐子想了想，替他挖完了剩下的矿，然后把矿石寄到了他家的地址。"
CHARA_INFO[386] = "黑金的云蛛通体漆黑，背上缀着金色纹路，能在空中织出肉眼几乎看不见的丝线。有次一只飞蛾撞上了它的网，云蛛顺着丝爬过去，爬到一半发现那是另一只云蛛的网，两只蜘蛛隔空对视了三秒钟，各自默默收网改道，从此成了邻居，逢年过节还会互送虫子。"
CHARA_INFO[387] = "镰刀的牛头体型很小，但是手持一把比他身高还长的镰刀，据说一刀能砍断三棵大树。有次他挥镰刀劈向敌人，结果镰刀柄太长了卡在了身后那棵树的树杈里，他拔了二十分钟拔不出来，敌人等得不耐烦了主动走过来帮他拔了出来，牛头说了声谢谢，然后两人各走各的。"
CHARA_INFO[388] = "地底的土魔全身覆盖着厚厚的岩层，号称物理防御天下第一。今天被一个猎人用木棍敲了一下脑袋，岩层裂了一道缝，土魔大惊失色蹲在地上检查了半个时辰，发现裂缝只有头发丝那么细，它松了一口气说“吓死我了，我还以为要重修了”，然后默默掏出一罐水泥把缝补上了。"
CHARA_INFO[389] = "恶魔的邪视的目光能让人陷入永恒的恐惧并发疯，所以它平时都闭着眼睛走路，撞了十七次墙以后终于学会了用耳朵导航。今天终于有人类闯入它的领地，它缓缓睁开眼睛准备投射恐惧，结果对方是个盲人，恶魔愣在原地，不知道该不该闭眼。"
CHARA_INFO[391] = "灵魂的收割身披破旧白袍，手持一把据说能斩断灵魂的巨型镰刀，它貌似是幻想管辖区的死神，不用每次收割灵魂前喊出那句“Votre âme, si'l vous plait”。"
CHARA_INFO[392] = "死亡的钢琴是会自己弹奏的旧钢琴，音色低沉哀婉，据说听过它演奏的人三天之内必死无疑。今天它弹了一首曲子，弹完等了三天，听众不仅没死，反而精神抖擞地写了首新歌，钢琴气不过自己拆了自己一根琴键，然后发现那根琴键是三年前从隔壁教堂偷的。"
CHARA_INFO[393] = "美杜的蛇人，满头活蛇代替头发，据说每一根蛇都有自己的名字和性格。每天早上她要花两个小时哄它们起床，有两条蛇今天闹脾气不愿意盘回头上，美杜的蛇人只好把它们围在脖子上当围巾出了门。"
CHARA_INFO[394] = "地狱的魔镜，据说是从地狱深处捞上来的，镜面永远蒙着一层黑雾，没人能看清楚里面到底照出了什么。里面会随机刷新出很多绿色的鸟，靠近一拳打碎就能继续美美搜宝了。"
CHARA_INFO[395] = "亡灵的骑士骑着一匹只剩骨架的战马在荒原上游荡，马蹄声喀喀喀响得比鼓点还有节奏。有次它路过一座村庄，村民以为是怪物来袭纷纷关门闭户，它敲了敲第一家的门说“不用怕，我就是问一下这附近哪有钉马蹄铁的铁匠”，村民从门缝里递出一捆铁丝说“你自己缠一下行不行”，亡灵骑手接过铁丝说“也行吧”，然后骑着马哐当哐当走了。"

#没有信息测试,4号怪物
#=============
#雷达图相关处理部分
#=============
class Bitmap
def draw_line(start_x, start_y, end_x, end_y, start_color, width = 1, end_color = start_color)
distance = (start_x - end_x).abs + (start_y - end_y).abs
if end_color == start_color
for i in 1..distance
x = (start_x + 1.0 * (end_x - start_x) * i / distance).to_i
y = (start_y + 1.0 * (end_y - start_y) * i / distance).to_i
if width == 1
self.set_pixel(x, y, start_color)
else
self.fill_rect(x, y, width, width, start_color)
end
end
else
for i in 1..distance
x = (start_x + 1.0 * (end_x - start_x) * i / distance).to_i
y = (start_y + 1.0 * (end_y - start_y) * i / distance).to_i
r = start_color.red * (distance-i)/distance + end_color.red * i/distance
g = start_color.green * (distance-i)/distance + end_color.green * i/distance
b = start_color.blue * (distance-i)/distance + end_color.blue * i/distance
a = start_color.alpha * (distance-i)/distance + end_color.alpha * i/distance
if width == 1
self.set_pixel(x, y, Color.new(r, g, b, a))
else
self.fill_rect(x, y, width, width, Color.new(r, g, b, a))
end
end
end
end
end 
#=============
# Graphic_Def_Elem
#=============
class Window_Base
FONT_SIZE = 18
WORD_ELEMENT_GUARD = "属性有效度"
NUMBER_OF_ELEMENTS = 8
ELEMENT_ORDER = [9, 10, 11, 12, 13, 14, 15, 8]
GRAPH_SCALINE_COLOR = Color.new(255, 255, 255, 128)
GRAPH_SCALINE_COLOR_SHADOW = Color.new( 0, 0, 0, 192)
GRAPH_LINE_COLOR = Color.new(255, 255, 64, 255)
GRAPH_LINE_COLOR_MINUS = Color.new( 64, 255, 255, 255)
GRAPH_LINE_COLOR_PLUS = Color.new(255, 64, 64, 255)
end

#——————————————————————————————————————
module Enemy_Book_Config
 DROP_ITEM_NEED_ANALYZE = true #显示物品
 EVA_NAME = "回避修正"              #回避修正的名称（因为数据库中没有定义）
 SHOW_COMPLETE_TYPE = 3         #图鉴完成率表示方法
end

class Data_MonsterBook
 #--------------------------------------------------------------------------
 # ● 图鉴用ID設定
 #--------------------------------------------------------------------------
 def enemy_book_id_set
   data = [0]
   data[1] = 334
   data[2] = 231
   # ★★★ 查找 "加入图鉴" 属性 ★★★
   add_element = 0
   for i in 1...$data_system.elements.size
     if $data_system.elements[i] =~ /加入图鉴/
       add_element = i
       break
     end
   end
   
   for i in 1...$data_enemies.size
     enemy = $data_enemies[i]
     next if enemy.name == ""
     # ★★★ 只有"加入图鉴"属性为A的才加入 ★★★
     if enemy.element_ranks[add_element] == 1
       data.push(enemy.id)
     end
   end
   return data
 end
end

class Game_Temp
 attr_accessor :enemy_book_data
 alias temp_enemy_book_data_initialize initialize
 def initialize
   temp_enemy_book_data_initialize
   @enemy_book_data = Data_MonsterBook.new
 end
end

class Game_Party
 #==============================================
 #--------------------------------------------------------------------------
  # ● 公開インスタンス変数
  #--------------------------------------------------------------------------
  attr_reader   :actors                   # アクター
  attr_reader   :gold                     # ゴールド
  attr_reader   :steps                    # 歩数
  attr_accessor :mission                  # 任务★★★★★★★★★★★★★
  attr_accessor   :pr                  # 当前章节数★★★★★★★★★★★★★
  attr_reader   :prname
  #--------------------------------------------------------------------------
  # ● オブジェクト初期化
  #--------------------------------------------------------------------------
  def initialize
    # アクターの配列を作成
    @actors = []
    # ゴールドと歩数を初期化
    @gold = 0
    @steps = 0
    # アイテム、武器、防具の所持数ハッシュを作成
    @items = {}
    @weapons = {}
    @armors = {}
  end
 #==============================================
 attr_accessor :enemy_info               # 出会った敵情報(図鑑用)
 
 #--------------------------------------------------------------------------
 # ● オブジェクト初期化
 #--------------------------------------------------------------------------
 alias book_info_initialize initialize
 def initialize
   book_info_initialize
   @enemy_info = {}
 end
 
 #--------------------------------------------------------------------------
 # ● エネミー情報の追加(図鑑用)
 #     type : 通常遭遇かアナライズか 0:通常 1:アナライズ -1:情報削除
 #     0:無遭遇 1:遭遇済 2:アナライズ済
 #--------------------------------------------------------------------------
 def add_enemy_info(enemy_id, type = 0)
   case type
   when 0
     if @enemy_info[enemy_id] == 2
       return false
     end
     @enemy_info[enemy_id] = 1
   when 1
     @enemy_info[enemy_id] = 2
   when -1
     @enemy_info[enemy_id] = 0
   end
 end
 #--------------------------------------------------------------------------
 # ● 魔物図鑑の最大登録数を取得
 #--------------------------------------------------------------------------
 def enemy_book_max
   return $game_temp.enemy_book_data.id_data.size - 1
 end
 #--------------------------------------------------------------------------
 # ● 魔物図鑑の現在登録数を取得
 #--------------------------------------------------------------------------
 def enemy_book_now
   now_enemy_info = @enemy_info.keys
   # ★★★ 查找 "加入图鉴" 属性 ★★★
   add_element = 0
   for i in 1...$data_system.elements.size
     if $data_system.elements[i] =~ /加入图鉴/
       add_element = i
       break
     end
   end
   
   new_enemy_info = []
   for i in now_enemy_info
     enemy = $data_enemies[i]
     next if enemy.name == ""
     # ★★★ 只有"加入图鉴"属性为A的才计算 ★★★
     if enemy.element_ranks[add_element] == 1
       new_enemy_info.push(enemy.id)
     end
   end
   return new_enemy_info.size
 end
 #--------------------------------------------------------------------------
 # ● 魔物図鑑の完成率を取得
 #--------------------------------------------------------------------------
 def enemy_book_complete_percentage
   e_max = enemy_book_max.to_f
   e_now = enemy_book_now.to_f
   comp = e_now / e_max * 100
   return comp.truncate
 end
end

class Interpreter
 def enemy_book_max
   return $game_party.enemy_book_max
 end
 def enemy_book_now
   return $game_party.enemy_book_now
 end
 def enemy_book_comp
   return $game_party.enemy_book_complete_percentage
 end
end

class Scene_Battle
 alias add_enemy_info_start_phase5 start_phase5
 def start_phase5
   for enemy in $game_troop.enemies
     # エネミーが隠れ状態でない場合
     unless enemy.hidden
       # 敵遭遇情報追加
       $game_party.add_enemy_info(enemy.id, 0)
     end
   end
   add_enemy_info_start_phase5
 end
end

class Window_Base < Window
 #--------------------------------------------------------------------------
 # ● エネミーの戦闘後獲得アイテムの描画
 #--------------------------------------------------------------------------
 def draw_enemy_drop_item(enemy, x, y)
   self.contents.font.color = normal_color
   treasures = []
   if enemy.item_id > 0
     treasures.push($data_items[enemy.item_id])
   end
   if enemy.weapon_id > 0
     treasures.push($data_weapons[enemy.weapon_id])
   end
   if enemy.armor_id > 0
     treasures.push($data_armors[enemy.armor_id])
   end
   # 現状ではとりあえず1つのみ描画
   if treasures.size > 0
     item = treasures[0]
     bitmap = RPG::Cache.icon(item.icon_name)
     opacity = 255
     self.contents.blt(x, y + 4, bitmap, Rect.new(0, 0, 24, 24), opacity)
     name = treasures[0].name
   else
     self.contents.font.color = disabled_color
     name = "无"
   end
   self.contents.draw_text(x+28, y, 212, 32, name)
 end
 #--------------------------------------------------------------------------
 # ● エネミーの図鑑IDの描画
 #--------------------------------------------------------------------------
 def draw_enemy_book_id(enemy, x, y)
   self.contents.font.color = normal_color
   id = $game_temp.enemy_book_data.id_data.index(enemy.id)
   self.contents.draw_text(x, y, 32, 32, id.to_s)
 end
 #--------------------------------------------------------------------------
 # ● 敌人简介描绘
 #--------------------------------------------------------------------------
 def draw_enemy_other(enemy, x, y)
   if CHARA_INFO[enemy.id]==nil
    CHARA_INFO[enemy.id] = "没有相关资料" 
  end
   self.contents.font.size=16
   x+=self.contents.text_size("").width
   info = CHARA_INFO[enemy.id]
   s=info.scan(/./)
    #一行显示21个字
    for i in s
      sss = self.contents.text_size(i)
      
      if  i==" " 
        y+=16
        x=0
      elsif (x+sss.width)>(width - 32-260)
        y+=16
        x=0
        self.contents.draw_text(x, y, sss.width, sss.height, i)
        x+=sss.width
      else
      self.contents.draw_text(x, y, sss.width, sss.height, i)
      x+=sss.width
      end
    end
  end
   #--------------------------------------------------------------------------
 # ● 敌人特技描绘
 #--------------------------------------------------------------------------
 def draw_enemy_action(enemy, x, y)
   self.contents.font.size=16
   yy=y
   self.contents.font.color = system_color
   self.contents.draw_text(x, yy, 80, 18,"行动列表")
   self.contents.font.color = normal_color
   for action in enemy.actions
     yy+=18
     if action.kind==0
       case action.basic
        when 0
          ac="普通攻击"
        when 1
          ac="防御"
        when 2
          ac="逃跑"
        when 3
          ac="无"
        end
     self.contents.draw_text(x, yy, 160, 18, ac )
     end
     if action.kind==1
     self.contents.draw_text(x, yy, 160, 18, $data_skills[action.skill_id].name )
     end
   end
 end
 #雷达图描绘
  #===================================================================
  def draw_actor_element_radar_graph(actor, x, y)
    radius = 56
cx = x + radius + FONT_SIZE + 48
cy = y + radius + FONT_SIZE + 32
self.contents.font.color = system_color
self.contents.draw_text(x, y, 104, 32, WORD_ELEMENT_GUARD)
for loop_i in 0..NUMBER_OF_ELEMENTS
if loop_i == 0

else
@pre_x = @now_x
@pre_y = @now_y
@pre_ex = @now_ex
@pre_ey = @now_ey
@color1 = @color2
end
if loop_i == NUMBER_OF_ELEMENTS
eo = ELEMENT_ORDER[0]
else
eo = ELEMENT_ORDER[loop_i]
end
er = actor.element_rate(eo)
estr = $data_system.elements[eo]
@color2 = er < 0 ? GRAPH_LINE_COLOR_MINUS : er > 100 ? GRAPH_LINE_COLOR_PLUS : GRAPH_LINE_COLOR
if er <0 
  then xsh=true
else xsh=false
end
er = er.abs
th = Math::PI * (0.5 - 2.0 * loop_i / NUMBER_OF_ELEMENTS)
@now_x = cx + (radius * Math.cos(th)).floor
@now_y = cy - (radius * Math.sin(th)).floor
@now_wx = cx + ((radius+FONT_SIZE*2/2) * Math.cos(th)).floor - FONT_SIZE
@now_wy = cy - ((radius+FONT_SIZE*1/2) * Math.sin(th)).floor - FONT_SIZE/2
@now_vx = cx + ((radius+FONT_SIZE*6/2) * Math.cos(th)).floor - FONT_SIZE
@now_vy = cy - ((radius+FONT_SIZE*3/2) * Math.sin(th)).floor - FONT_SIZE/2
@now_ex = cx + (er*radius/100 * Math.cos(th)).floor
@now_ey = cy - (er*radius/100 * Math.sin(th)).floor
if loop_i == 0
@pre_x = @now_x
@pre_y = @now_y
@pre_ex = @now_ex
@pre_ey = @now_ey
@color1 = @color2
else

end
next if loop_i == 0
self.contents.draw_line(cx+1,cy+1, @now_x+1,@now_y+1, GRAPH_SCALINE_COLOR_SHADOW)
self.contents.draw_line(@pre_x+1,@pre_y+1, @now_x+1,@now_y+1, GRAPH_SCALINE_COLOR_SHADOW)
self.contents.draw_line(cx,cy, @now_x,@now_y, GRAPH_SCALINE_COLOR)
self.contents.draw_line(@pre_x,@pre_y, @now_x,@now_y, GRAPH_SCALINE_COLOR)
self.contents.draw_line(@pre_ex,@pre_ey, @now_ex,@now_ey, @color1, 2, @color2)
self.contents.font.size = FONT_SIZE
if xsh == true 
  then self.contents.font.color = Color.new(100,255,128,128)
  sdd="-"
else self.contents.font.color = system_color
  sdd=""
end
self.contents.draw_text(@now_wx,@now_wy, FONT_SIZE*2, FONT_SIZE, estr, 1)
self.contents.font.color = Color.new(255,255,255,128)
self.contents.draw_text(@now_vx,@now_vy, FONT_SIZE*2, FONT_SIZE, sdd+er.to_s + "%", 2)
end
end
#_----------------------------------------------
def draw_race(enemy,x,y)
      text="无"
      text2="无"
      for i in 9..16
        if enemy.element_rate(i) == 200
        text = $data_system.elements[i]
        end
        if enemy.element_rate(i) == 150
        text2 =$data_system.elements[i]
        end
      end
      self.contents.font.color = system_color
      self.contents.draw_text(x, y, 80, 32,"主要种族")
      self.contents.font.color = normal_color
      self.contents.draw_text(x+80, y, 76, 32,text,2)
      self.contents.font.color = system_color
      self.contents.draw_text(x+160, y, 80, 32,"次要种族")
      self.contents.font.color = normal_color
      self.contents.draw_text(x+80+160, y, 76, 32,text2,2)
end
  
 #--------------------------------------------------------------------------
 # ● エネミーの名前の描画
 #     enemy : エネミー
 #     x     : 描画先 X 座標
 #     y     : 描画先 Y 座標
 #--------------------------------------------------------------------------
 def draw_enemy_name(enemy, x, y)
   self.contents.font.color = normal_color
   self.contents.draw_text(x, y, 152, 32, enemy.name)
 end
 #--------------------------------------------------------------------------
 # ● エネミーグラフィックの描画(アナライズ)
 #     enemy : エネミー
 #     x     : 描画先 X 座標
 #     y     : 描画先 Y 座標
 #--------------------------------------------------------------------------
 def draw_enemy_graphic(enemy, x, y, opacity = 255)

 end
 #--------------------------------------------------------------------------
 # ● エネミーの獲得EXPの描画
 #     enemy : エネミー
 #     x     : 描画先 X 座標
 #     y     : 描画先 Y 座標
 #--------------------------------------------------------------------------
 def draw_enemy_exp(enemy, x, y)
   self.contents.font.color = system_color
   self.contents.draw_text(x, y, 120, 32, "EXP")
   self.contents.font.color = normal_color
   self.contents.draw_text(x + 120, y, 36, 32, enemy.exp.to_s, 2)
 end
 #--------------------------------------------------------------------------
 # ● エネミーの獲得GOLDの描画
 #     enemy : エネミー
 #     x     : 描画先 X 座標
 #     y     : 描画先 Y 座標
 #--------------------------------------------------------------------------
 def draw_enemy_gold(enemy, x, y)
   self.contents.font.color = system_color
   self.contents.draw_text(x, y, 120, 32, "掉落金钱")
   self.contents.font.color = normal_color
   self.contents.draw_text(x + 120, y, 36, 32, enemy.gold.to_s, 2)
 end
end

class Game_Enemy_Book
  attr_reader   :id
  attr_reader   :name
  attr_reader   :battler_name
  attr_reader   :battler_hue
  attr_reader   :maxhp
  attr_reader   :maxsp
  attr_reader   :str
  attr_reader   :dex
  attr_reader   :agi
  attr_reader   :int
  attr_reader   :atk
  attr_reader   :pdef
  attr_reader   :mdef
  attr_reader   :eva
  attr_reader   :exp
  attr_reader   :gold
  attr_reader   :item_id
  attr_reader   :weapon_id
  attr_reader   :armor_id
  attr_reader   :actions
  attr_reader   :element_ranks
  
  # ★ 为了兼容 draw_actor_hp 和 draw_actor_sp ★
  attr_reader   :hp
  attr_reader   :sp
  
  def initialize(enemy_id)
    enemy = $data_enemies[enemy_id]
    @id = enemy.id
    @name = enemy.name
    @battler_name = enemy.battler_name
    @battler_hue = enemy.battler_hue
    @maxhp = enemy.maxhp
    @maxsp = enemy.maxsp
    @str = enemy.str
    @dex = enemy.dex
    @agi = enemy.agi
    @int = enemy.int
    @atk = enemy.atk
    @pdef = enemy.pdef
    @mdef = enemy.mdef
    @eva = enemy.eva
    @exp = enemy.exp
    @gold = enemy.gold
    @item_id = enemy.item_id
    @weapon_id = enemy.weapon_id
    @armor_id = enemy.armor_id
    @actions = enemy.actions
    @element_ranks = enemy.element_ranks
    
    # ★ 图鉴显示满血满SP ★
    @hp = @maxhp
    @sp = @maxsp
  end
  
def element_rate(element_id)
  rank = @element_ranks[element_id] || 2
  table = [0, 200, 150, 100, 50, 0, -100]
  return table[rank] || 100
end
end
class Data_MonsterBook
 attr_reader :id_data
 #--------------------------------------------------------------------------
 # ● オブジェクト初期化
 #--------------------------------------------------------------------------
 def initialize
   @id_data = enemy_book_id_set
 end
 #--------------------------------------------------------------------------
 # ● 図鑑用登録無視属性取得（已废弃）
 #--------------------------------------------------------------------------
 def no_add_element
   return 0
 end
 #--------------------------------------------------------------------------
 # ● 図鑑用敵ID設定
 #--------------------------------------------------------------------------
 def enemy_book_id_set
   data = [0]

   # ★★★ 查找 "加入图鉴" 属性 ★★★
   add_element = 0
   for i in 1...$data_system.elements.size
     if $data_system.elements[i] =~ /加入图鉴/
       add_element = i
       break
     end
   end
   
   for i in 1...$data_enemies.size
     enemy = $data_enemies[i]
     next if enemy.name == ""
     # ★★★ 只有"加入图鉴"属性为A的才加入 ★★★
     if enemy.element_ranks[add_element] == 1
       data.push(enemy.id)
     end
   end
   return data
 end
end


class Window_MonsterBook < Window_Selectable
 attr_reader   :data
 #--------------------------------------------------------------------------
 # ● オブジェクト初期化
 #--------------------------------------------------------------------------
 def initialize(index=0)
   super(0, 64, 640, 416)
   self.opacity = 120
   #self.back_opacity = 120
   @column_max = 2
   @book_data = $game_temp.enemy_book_data
   @data = @book_data.id_data.dup
   @data.shift
   #@data.sort!
   @item_max = @data.size
   self.index = 0
   refresh if @item_max > 0
 end
 #--------------------------------------------------------------------------
 # ● 遭遇データを取得
 #--------------------------------------------------------------------------
 def data_set
   data = $game_party.enemy_info.keys
   data.sort!
   newdata = []
   for i in data
     next if $game_party.enemy_info[i] == 0
     # 図鑑登録無視を考慮
     if book_id(i) != nil
       newdata.push(i)
     end
   end
   return newdata
 end
 #--------------------------------------------------------------------------
 # ● 表示許可取得
 #--------------------------------------------------------------------------
 def show?(id)
   if $game_party.enemy_info[id] == 0 or $game_party.enemy_info[id] == nil
     return false
   else
     return true
   end
 end
 #--------------------------------------------------------------------------
 # ● 図鑑用ID取得
 #--------------------------------------------------------------------------
 def book_id(id)
   return @book_data.index(id)
 end
 #--------------------------------------------------------------------------
 # ● エネミー取得
 #--------------------------------------------------------------------------
 def item
   return @data[self.index]
 end
 #--------------------------------------------------------------------------
 # ● リフレッシュ
 #--------------------------------------------------------------------------
 def refresh
   if self.contents != nil
     self.contents.dispose
     self.contents = nil
   end
   self.contents = Bitmap.new(width - 32, row_max * 32)
   #項目数が 0 でなければビットマップを作成し、全項目を描画
   if @item_max > 0
     for i in 0...@item_max
      draw_item(i)
     end
   end
 end
 #--------------------------------------------------------------------------
 # ● 項目の描画
 #     index : 項目番号
 #--------------------------------------------------------------------------
 def draw_item(index)
   enemy = $data_enemies[@data[index]]
   return if enemy == nil
   x = 4 + index % 2 * (288 + 32)
   y = index / 2 * 32
   rect = Rect.new(x, y, self.width / @column_max - 32, 32)
   self.contents.fill_rect(rect, Color.new(0, 0, 0, 0))
   self.contents.font.color = normal_color
   draw_enemy_book_id(enemy, x, y)
   if show?(enemy.id)
     self.contents.draw_text(x + 28+16, y, 212, 32, enemy.name, 0)
   else
     self.contents.draw_text(x + 28+16, y, 212, 32, "－－－－－", 0)
     return
   end
   if analyze?(@data[index])
     self.contents.font.color = text_color(3)
     self.contents.draw_text(x + 256, y, 24, 32, "済", 2)
   end
 end
 #--------------------------------------------------------------------------
 # ● アナライズ済かどうか
 #--------------------------------------------------------------------------
 def analyze?(enemy_id)
   if $game_party.enemy_info[enemy_id] == 2
     return true
   else
     return false
   end
 end
end


class Window_MonsterBook_Info < Window_Base
 include Enemy_Book_Config
 #--------------------------------------------------------------------------
 # ● オブジェクト初期化
 #--------------------------------------------------------------------------
 def initialize
   super(0, 0+64, 640, 480-64)
   self.back_opacity=255
   self.opacity = 200
   self.contents = Bitmap.new(width - 32, height - 32)
    
   
def calc_enemy_evade(enemy)
  # 基础回避率（数据库值）
  base_eva = enemy.eva
  
  # 完全模拟战斗中的 eva(eva_f = 100) 方法
  # 1. 基础值 = 数据库值 / 2
  e = base_eva / 2.0
  
  # 2. 敌人的敏捷收益（agi_punish = 4）
  de = enemy.agi / 25.0 / 2.0
  
  # 3. 敌人不享受递减函数，直接相加
  e += de
  
  # 4. 限制在 0~93
  e = 0 if e < 0
  e = MAX_EVA_LEVEL if e > MAX_EVA_LEVEL
  
  return e
  
end
  
 end
 #--------------------------------------------------------------------------
 # ● リフレッシュ
 #--------------------------------------------------------------------------
def refresh(enemy_id)
  self.contents.clear
  self.contents.font.size = 22
  
  # ★ 释放旧精灵 ★
  if @gra
    @gra.dispose
    @gra = nil
  end
  
  enemy = Game_Enemy_Book.new(enemy_id)
  @gra = Sprite_Enemy_Graphic.new(nil, enemy)
  @gra.z = self.z + TouhouMenuLayers::BOOK_IMAGE_OFFSET
  
  draw_enemy_book_id(enemy, 4, 0)
  draw_enemy_name(enemy, 48, 0)
  draw_actor_hp(enemy, 288, 0)
  draw_actor_sp(enemy, 288+160, 0)
  self.contents.font.size=18
  draw_actor_parameter(enemy, 288    ,  25, 0)
  
 # self.contents.font.color = system_color
 # self.contents.draw_text(288+160, 25, 120, 32, EVA_NAME)
 # self.contents.font.color = normal_color
 # self.contents.draw_text(288+160 + 120, 25, 36, 32, enemy.eva.to_s, 2)
  
  
  
  
   # ========== 修改这里 ==========
  self.contents.font.color = system_color
  self.contents.draw_text(288+160, 25, 120, 32, EVA_NAME)
  self.contents.font.color = normal_color
  # 计算新的回避等级（模拟战斗中的 get_evade）
  # 注意：Game_Enemy_Book 没有 get_evade 方法，需要自己计算
  eva_level = calc_enemy_evade(enemy)
  #self.contents.draw_text(288+160 + 120, 25, 36, 32, eva_level.to_s, 2)
  self.contents.draw_text(288+160 + 120, 25, 36, 32, sprintf("%.2f", eva_level), 2)
  # ========== 修改结束 ==========
  
  draw_actor_parameter(enemy, 288    ,  50, 3)
  draw_actor_parameter(enemy, 288+160,  50, 4)
  draw_actor_parameter(enemy, 288    ,  75, 5)
  draw_actor_parameter(enemy, 288+160,  75, 6)
  draw_actor_parameter(enemy, 288    , 100, 1)
  draw_actor_parameter(enemy, 288+160, 100, 2)
  draw_enemy_exp(enemy, 288, 125)
  draw_enemy_gold(enemy, 288+160, 125)
  #draw_race(enemy, 288, 150)
  draw_enemy_other(enemy, 0, 280)
  draw_enemy_action(enemy,160, 30)
  draw_actor_element_radar_graph(enemy, 360, 180)
  
  if DROP_ITEM_NEED_ANALYZE == true
    self.contents.font.color = system_color
    self.contents.font.size = 16
    self.contents.draw_text(0, 235, 96, 32, "掉落物品")
    draw_enemy_drop_item(enemy, 128, 235)
    self.contents.font.color = normal_color
    self.contents.font.size = 18
  end
end
def cl
  if @gra
    @gra.dispose
    @gra = nil
  end
end
 #--------------------------------------------------------------------------
 # ● アナライズ済かどうか
 #--------------------------------------------------------------------------
 def analyze?(enemy_id)
   if $game_party.enemy_info[enemy_id] == 2
     return true
   else
     return false
   end
 end
end


class Scene_MonsterBook
 include Enemy_Book_Config
 #--------------------------------------------------------------------------
 # ● メイン処理
 #--------------------------------------------------------------------------
 def main
   $game_temp.enemy_book_data = Data_MonsterBook.new
   # ウィンドウを作成
   @title_window = Window_Base.new(0, 0, 640, 64)
   @title_window.contents = Bitmap.new(640 - 32, 64 - 32)
   @title_window.contents.draw_text(4, 0, 320, 32, "魔物图鉴", 0)
   if SHOW_COMPLETE_TYPE != 0
     case SHOW_COMPLETE_TYPE
     when 1
       e_now = $game_party.enemy_book_now
       e_max = $game_party.enemy_book_max
       text = e_now.to_s + "/" + e_max.to_s
     when 2
       comp = $game_party.enemy_book_complete_percentage
       text = comp.to_s + "%"
     when 3
       e_now = $game_party.enemy_book_now
       e_max = $game_party.enemy_book_max
       comp = $game_party.enemy_book_complete_percentage
       text = e_now.to_s + "/" + e_max.to_s + "　" + comp.to_s + "%"
     end
     if text != nil
       @title_window.contents.draw_text(320, 0, 288, 32,  text, 2)
     end
   end
   @main_window = Window_MonsterBook.new
   TouhouMenuLayers.set_windows([@title_window, @main_window])
   @main_window.active = true
   # インフォウィンドウを作成 (不可視・非アクティブに設定)
   @info_window = Window_MonsterBook_Info.new
   @info_window.z = TouhouMenuLayers::BOOK_DETAIL
   @info_window.visible = false
   @info_window.active = false
   @visible_index = 0
   # トランジション実行
   Graphics.transition
   # メインループ
   loop do
     # ゲーム画面を更新
     Graphics.update
     # 入力情報を更新
     Input.update
     # フレーム更新
     update
     # 画面が切り替わったらループを中断
     if $scene != self
       break
     end
   end
   # トランジション準備
   Graphics.freeze
   # ウィンドウを解放
   @main_window.dispose
   @info_window.dispose
   @title_window.dispose
 end
 #--------------------------------------------------------------------------
 # ● フレーム更新
 #--------------------------------------------------------------------------
 def update
   # ウィンドウを更新
   @main_window.update
   @info_window.update
#   gra.update
   if @info_window.active
     update_info
     return
   end
   # メインウィンドウがアクティブの場合: update_target を呼ぶ
   if @main_window.active
     update_main
     return
   end
 end
 #--------------------------------------------------------------------------
 # ● フレーム更新 (メインウィンドウがアクティブの場合)
 #--------------------------------------------------------------------------
 def update_main
   # B ボタンが押された場合
   if Input.trigger?(Input::B)
     # キャンセル SE を演奏
     $game_system.se_play($data_system.cancel_se)
     $scene = Scene_Menu.new(7)
     return
   end
   # C ボタンが押された場合
   if Input.trigger?(Input::C)
     if @main_window.item == nil or @main_window.show?(@main_window.item) == false
       # ブザー SE を演奏
       $game_system.se_play($data_system.buzzer_se)
       return
     end
     # 決定 SE を演奏
     $game_system.se_play($data_system.decision_se)
     @main_window.active = false
     @info_window.active = true
     @info_window.visible = true
     @visible_index = @main_window.index
     @info_window.refresh(@main_window.item)
     return
   end
 end
 #--------------------------------------------------------------------------
 # ● フレーム更新 (インフォウィンドウがアクティブの場合)
 #--------------------------------------------------------------------------
 def update_info
   # B ボタンが押された場合
   if Input.trigger?(Input::B)
     # キャンセル SE を演奏
     $game_system.se_play($data_system.cancel_se)
     @main_window.active = true
     @info_window.active = false
     @info_window.visible = false
     @info_window.cl
     return
   end
   # C ボタンが押された場合
   if Input.trigger?(Input::C)
     # 決定 SE を演奏
     #$game_system.se_play($data_system.decision_se)
     return
   end
   if Input.trigger?(Input::L)
     # 決定 SE を演奏
     $game_system.se_play($data_system.decision_se)
     loop_end = false
     while loop_end == false
       if @visible_index != 0
         @visible_index -= 1
       else
         @visible_index = @main_window.data.size - 1
       end
       loop_end = true if @main_window.show?(@main_window.data[@visible_index])
     end
     id = @main_window.data[@visible_index]
     @info_window.refresh(id)
     return
   end
   if Input.trigger?(Input::R)
     # 決定 SE を演奏
     $game_system.se_play($data_system.decision_se)
     loop_end = false
     while loop_end == false
       if @visible_index != @main_window.data.size - 1
         @visible_index += 1
       else
         @visible_index = 0
       end
       loop_end = true if @main_window.show?(@main_window.data[@visible_index])
     end
     id = @main_window.data[@visible_index]
     @info_window.refresh(id)
     return
   end
 end
end
#==================================================================
# 本脚本来自www.66RPG.com，使用和转载请保留此信息
#==================================================================
class Sprite_Enemy_Graphic< Sprite
  attr_accessor :enemy
  #--------------------------------------------------------------------------
  # ● オブジェクト初期化
  #--------------------------------------------------------------------------
  def initialize(viewport,enemy)
    super(viewport)
    if @enemy != enemy
      self.bitmap = RPG::Cache.battler(enemy.battler_name, enemy.battler_hue)
      cw = self.bitmap.width
      ch = self.bitmap.height
    if cw>ch
     self.zoom_x=200.0/cw
     self.zoom_y=200.0/cw
   else
     self.zoom_x=200.0/ch
     self.zoom_y=200.0/ch     
   end
     self.x=10
     self.y=110
      @enemy=enemy
    end
  end
  #--------------------------------------------------------------------------
  # ● 解放
  #--------------------------------------------------------------------------
  def dispose
    if self.bitmap != nil
      self.bitmap.dispose
    end
    super
  end
  #--------------------------------------------------------------------------
  # ● フレーム更新
  #--------------------------------------------------------------------------
  def refresh(enemy)
  end
end
 