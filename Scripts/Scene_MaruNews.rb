#==============================================================================
# 文文新闻阅读器 / RPG Maker XP / RGSS1（Ruby 1.8）
# 事件脚本：MaruNews(1)、MaruNews(2)……；合上后继续原事件。
# PgUp 上一页；PgDn 下一页；最后一页再按 PgDn 合上；X 随时合上。
# 每篇报道独立起页，首页预留照片，长正文自动续页；每次从头阅读。
#==============================================================================
module MaruNewsReader
  #--------------------------------------------------------------------------
  # 一、可编辑设置。坐标均以 640×480 画面左上角为原点。
  #--------------------------------------------------------------------------
  BACKGROUND_NAME = "文文新闻"       # Graphics/Windowskins 下，不写扩展名
  TITLE_FONT_NAMES = ["华文中宋", "宋体", "SimSun"]
  BODY_FONT_NAMES = ["宋体", "SimSun", "Arial"]
  TITLE_FONT_SIZE = 32
  MIN_TITLE_SIZE = 18               # 标题过长时逐级缩小，防止超出黑框
  BODY_FONT_SIZE = 22
  LINE_HEIGHT = 26
  PARAGRAPH_GAP = 6                 # 空行的间隔，不占完整一行
  FOOTER_FONT_SIZE = 15

  TITLE_RECT = [40, 42, 492, 44]    # 顶部黑框内的白色标题
  BODY_RECT = [40, 112, 492, 318]   # 正文边界，底部留页码
  FOOTER_RECT = [40, 434, 492, 18]

  PHOTO_RECT = [224, 112, 308, 186] # 按参考图放在正文右上方
  PHOTO_GAP = 10                   # 文字与照片之间的距离
  PHOTO_ALLOW_UPSCALE = true       # true：小图也按比例放大；不会拉伸变形
  SHOW_EMPTY_PHOTO_FRAME = false   # 无图时保持空白；调排版可暂改成 true

  OPEN_SE = "047-Book02"
  TURN_SE = "046-Book01"
  CLOSE_SE = "047-Book02"
  SE_VOLUME = 80
  SE_PITCH = 100
  OPEN_TRANSITION_FRAMES = 12
  PAGE_TRANSITION_FRAMES = 6
  CLOSE_TRANSITION_FRAMES = 10
  # 空字符串使用原生淡入；也可填写 Graphics/Transitions 内素材名。
  TRANSITION_NAME = ""

  #--------------------------------------------------------------------------
  # 二、新闻资料区。每期一个编号，每篇一个资料块。
  # :title 标题；:column 栏目；:photo 图片名；:reserve_photo 是否预留照片。
  # 图片放 Graphics/Pictures，例：:photo => "MaruNews/港口照片"。
  # :photo 为 nil 仍留版位；不想留位，将该篇 :reserve_photo 改成 false。
  # :body 的正文写在 NEWS_TEXT 与下方 NEWS_TEXT 之间，保留普通换行。
  # 第三号由第二章结局开关决定版本。
  #--------------------------------------------------------------------------
  NEWS = {
    # 第一号：事件中输入 MaruNews(1)
    1 => {
      :name => "文々。新闻 第一号",
      :articles => [
        # 报道 1 · 雅罗快讯
        {
          :title => "通缉风波未平，魔法使再现红魔馆",
          :column => "雅罗快讯",
          :photo => nil,             # 填图片名，例如 "MaruNews/港口照片"
          :reserve_photo => true,    # 首页留照片区；false 可取消
          :body => <<'NEWS_TEXT'
近日在雅罗引起骚动的魔法使雾雨魔理沙，又被目击出现在红魔馆附近。

此前，她因一份通缉令遭士兵追捕。究竟涉及何种罪名，相关人员未向本报作出明确说明。如今目击者称，看守并未立即采取行动。

一位沿街摊主提出了非常实际的问题：“那张画像到底还贴不贴？我后面还有一张招工的。”

本报曾尝试向红魔馆求证。接待人员十分礼貌地表示，目前没有可以提供的消息，并十分礼貌地关上了门。

看来，能否进门与是否得到答案，是两回事。本报将继续追踪。
NEWS_TEXT
        },
        # 报道 2 · 海路见闻
        {
          :title => "前往白玉楼，船票之外还须准备什么？",
          :column => "海路见闻",
          :photo => nil,             # 填图片名，例如 "MaruNews/港口照片"
          :reserve_photo => true,    # 首页留照片区；false 可取消
          :body => <<'NEWS_TEXT'
不周之海连接着生者与冥界，也让不少第一次远行的旅客头疼。

“有人以为到了对岸，举着红魔的旗子就有人来接。”一名老船员告诉本报，“我只负责把船开过去，不负责替他解释那面旗子。”

红魔与白玉楼之间的关系，使航行多了一层微妙的顾虑。对于只想做生意的船主，客人背后的国家有时比客人的行李还沉。

船员提醒，穿越结界时不要擅自离开甲板，也不要把远处的幽灵当作引航员。

本报记者曾询问何种准备最重要。对方想了想，回答：“先想清楚，你是去拜访，还是去吵架。”
NEWS_TEXT
        },
        # 报道 3 · 饮食小报
        {
          :title => "白玉楼厨房告急？新鲜食材需求不断",
          :column => "饮食小报",
          :photo => nil,             # 填图片名，例如 "MaruNews/港口照片"
          :reserve_photo => true,    # 首页留照片区；false 可取消
          :body => <<'NEWS_TEXT'
近来，一些往返冥界的商人提起，白玉楼对新鲜食材的需求似乎又增加了。

一名供货商表示，送得多并不一定意味着做得好；一道菜会不会被留下，要看主人当时的心情。记者追问是否有稳定受欢迎的菜式，对方沉默片刻，表示下次再来时也许就换了。

关于当地是否准备举行宴会，本报尚未取得答复。

倒是一位厨师托商人带来口信：若有人知道少见食材的去处，请告知白玉楼；只听说过名字，却让人去海上碰运气的情报，就不必再送来了。

本报祝各位厨师平安。
NEWS_TEXT
        },
        # 报道 4 · 广告与编后记
        {
          :title => "香霖堂启事：本店仍在营业",
          :column => "广告与编后记",
          :photo => nil,             # 填图片名，例如 "MaruNews/港口照片"
          :reserve_photo => true,    # 首页留照片区；false 可取消
          :body => <<'NEWS_TEXT'
【商店启事】
香霖堂收购、出售各类道具，欢迎到店咨询。
借走的书请归还。翻阅前请先问价。店内座位供商谈交易使用，恕不提供无限续坐服务。

店主特别要求本报保留最后一句，理由是：“有些人不写清楚就当没看见，写清楚了也可能当没看见。”

【射命丸文·编后记】
啊呀呀呀，新一期终于送到各位手上了！
为取得消息，本报记者走访了码头、街道和一扇不愿打开的门。采访对象均保持了相当鲜明的个人态度。

欢迎来信，也欢迎提供独家消息。若您只打算寄来“这也算新闻？”，请至少说明您知道什么更有趣的事。
NEWS_TEXT
        },
      ]
    },

    2 => {
      :name => "文々。新闻 第二号",
      :articles => [
        {
          :title => "板门哨岗爆炸，诹访宣布进入战争状态",
          :column => "山中急报",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
日前，位于诹访、神奈两地交界处的板门哨岗发生爆炸。诹访方面随后宣布进入战争状态，除持有特别通行许可的人员以外，两地间的往来已一律停止。

据诹访方面公布的消息，此次袭击系潜入境内的神奈间谍所为，目前已有一名嫌疑人落网。有关此人的姓名、潜入的时间以及使用何种手段将炸弹带入哨岗等问题，负责接待的人员以仍有同伙在逃的可能为由，谢绝了记者的采访。

今晨，本报记者赶到板门时，通往哨岗的道路已被封锁。聚集在路口的除各报社的记者外，还有不少每天往返于两地之间的居民。

“我就住在那儿。看得见吗？二楼晾着一条红被单的那家。刚才我太太还趴在窗口问我今天中午回不回去吃饭呢。”

应这位先生的请求，记者代为转达了他暂时无法回家吃饭的消息。至于他太太随后托记者带回来的两件换洗衣物，经交涉，守卫同意由本人前来领取。

准备于近日前往神奈的读者，请在动身前再向当地售票处确认一次。
NEWS_TEXT
        },
        {
          :title => "母女遇害案公布嫌犯，家属与教徒仍求解释",
          :column => "雅罗续报",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
在红魔真丽斯母女遇害案发生后，一度聚集在街头的教徒们经八幡大法师出面劝说，已陆续散去。日前，雅罗警方终于公布了本案嫌疑人的姓名。

据悉，嫌疑人犍陀多在逃避追捕的途中坠入地下。警方根据当时的情况，判断其已无生还的可能。

在场的记者当即询问，是否可以理解为已经找到了犍陀多的遗体。负责说明此事的人员将手中的文件从头到尾翻阅了一遍，随后又将有关坠落经过的部分念了一次。

消息传出以后，前来献花的市民渐渐多了起来。母女二人生前居住的地方，门前的台阶上已摆不下更多的花束了。

“前几天一直有人来问我，认不认识这个人，有没有见过那个人。我还以为等他们找着了，多少也会有人过来，跟我们讲讲那天究竟出了什么事。”

一位自称与死者相识多年的妇人说，她也是今天早上才从卖报的孩子那里听说了此事。

对于教徒们此前提出的有关真丽斯居民人身安全的几项要求，至本报付印时，尚未得到进一步的答复。
NEWS_TEXT
        },
        {
          :title => "骚灵乐团滞留诹访，首场门票身价倍增",
          :column => "文艺消息",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
本报上期介绍的普莉兹姆利巴乐团世界巡演，才到第一站便遇上了相当大的麻烦。

受板门事件影响，已经抵达诹访的三姐妹目前仍住在下榻的旅馆内。原定于近日举行的首场公演将延期举办，具体日期未定。至于下一站的演出能否如期举行，恰巧得看她们什么时候能从第一站出来。

昨日，售票处门前排起了两条长龙。一边是特地从外地赶来要求退票的歌迷，另一边则是得知诹访场很有可能成为本次世界巡演的唯一一场，赶来收购门票的票贩子。前排座位的开价一度达到原价的四倍。

“我排了两个钟头，她说延期的票不能退，得等宣布取消才行。出来以后碰见个人，问我肯不肯加两倍卖给他。早知道我在里面排什么队啊？”

对于近来歌迷间颇为关心的战争问题，记者分别询问了三姐妹的看法。

露娜萨　有一位住在神奈的女孩子，每次演出都坐在最前面。昨天她托人给我送了束花，说这次她来不了了。老实说，要我对着那个空位子拉上两个钟头的小提琴，我也不大愿意呢。

梅露兰　那就到板门去演奏好了嘛。只要他们肯稍微安静一会儿，我的小号在那边也听得见的呀。

莉莉卡　昨天她在窗口试了一下。后来有个当兵的跑上来，问是谁在吹集合号。

梅露兰小姐的发言随即被部分“草根没有派对”的歌迷以“出道多年，终于承认演奏无需购票也能听”为题广为转载。作为回敬，骚灵乐团的歌迷再次公布了对方上张专辑附赠的全部四十八种随机小卡。

昨夜，FB公司紧急发表声明，称旗下艺人从未有过赴前线慰问任何一方军队的计划，并将对恶意剪辑采访内容的行为追究法律责任。

声明末尾附有退票事宜的咨询地址。记者依照地址前往，恰好又回到了那两条队伍的末尾。
NEWS_TEXT
        },
        {
          :title => "西部住宅区的猫究竟归谁管？",
          :column => "雅罗街谈",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
近来，每逢傍晚，雅罗西部住宅区一带的猫便会陆续穿过小巷，聚集在一处空地上。起初附近居民还以为有人在这里喂猫，后来才发现，每天准时出现在猫群中央的那个女孩子，两手一直都是空的。

“她站在木箱子上面讲，下面一排一排地坐着听。散会以后，有几只还得留下来。我们家那只昨天一直到半夜才回来，今天早上饭也没吃就又去了。”

据这位居民介绍，以往一听到开罐头的声音便会从三条街以外赶回来的爱猫，如今已很有些不把主人放在眼里了。

记者设法接近了这名自称橙的少女。据本人说，她打算挑选几只有出息的猫做自己的式神，往后再由它们去管其余的猫。

那么，昨天特地留下来的几只，想必就是其中最有出息的了吧？

“昨天？昨天我都说了好几遍可以回去了，那几个家伙偏偏趴在我的尾巴上面睡着了，怎么叫都叫不醒啊！”

看来，要让这里的猫听从自己的吩咐，少女和附近的居民们还有许多心得可以交流。
NEWS_TEXT
        },
      ]
    },
    3 => {
      :name => "文々。新闻 第三号",
      :articles => [
        {
          :title => "诹访、神奈停止进军！本报记者亲历停战一夜",
          :column => "本报特讯",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
昨夜，诹访、神奈双方先后下达了停止进军的命令。至今日清晨，此前由诹访市内出发的几支队伍均已返回原驻地。原定于今晨接替前方警戒工作的人员，也已接到不必前往集合地点的通知。

本报记者赶回市内时，恰好遇上了其中最后一队。沿途不时有人从楼上探出头来询问前方的情形。由于天色尚暗，队伍中一度有半数以上的白狼天狗被人错认成了自家的儿子。

至于引起此次骚动的板门哨岗爆炸一事，据双方有关人士透露，初步查明系临时雇用的外勤人员在交接工作时发生误会，致使事态扩大。先前有关神奈派遣间谍蓄意制造此次事件的说法，亦有重新调查的必要。

遗憾的是，记者向两地分别索取上述人员的名册时，双方均表示，外聘人员照例不列入正式名册之内。

想必各位读者最感兴趣的，还是昨晚双方均已整装待发，眼看一场大战便要爆发，究竟是什么人冒着生命危险，赶在最后一刻阻止了这场战争吧？

说来惭愧，正是为各位撰写这篇报道的射命丸文。个中详情见下版。

【照片说明】从现场逃走的两名可疑女子。
NEWS_TEXT
        },
        {
          :title => "本报记者奔走前线，停战喜讯传遍诹访",
          :column => "前线特写",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
昨晚，本报记者不顾沿途守卫的一再阻拦，赶赴现场，亲眼见证了双方停止进军的那一刻。倘若记者晚到一步，各位今天恐怕就看不到这篇现场报道了。

当记者将这一消息带回市内时，最先接受采访的是一位在街口卖宵夜的老太太。

“唉呀，你回来得正好。替我瞧一眼那边打头的那个，是不是我家那小子？”

由于当时本报记者正忙于拯救更多家庭，一时未能答复她的问题。待到天亮再去拜访，老太太的儿子已经坐在店里吃上了早饭。

“昨天她一路喊着不用打啦不用打啦，从我们头顶上飞过去。我妈听见了就把火生起来了，等我进门正好能吃。这个倒真得谢谢她。”

随着两地间的交通逐步恢复，因封锁而滞留在外的旅客也开始陆续返家。昨日还在售票处等候办理退票手续的歌迷中，已有不少人前往车站迎接亲友。

普莉兹姆利巴乐团方面传来消息，诹访场仍将照常举办，已购门票一律有效。长女露娜萨小姐还特地托本报给一位神奈的歌迷捎句话。

“花已经收到了。座位我会替你留着的，来的时候可别再花钱买一张啦。”
NEWS_TEXT
        },
        {
          :title => "一瓶水卖到十二倍的价钱，贵在何处？",
          :column => "商情调查",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
随着两地贸易的恢复，久违的河童牌天然矿泉水于今晨再度出现在诹访的商店里。虽说售价足以买下十二瓶同样分量的普通饮用水，第一批到货的二十箱却在上午便销售一空。

瓶身的标签上印着一幅妖怪之山的风景画。白雪覆盖的山顶下，一道清泉穿过杳无人烟的森林，汇入山脚下的深潭。旁边还特地注明，本品自涌出地面起，直至装瓶为止，从未接触过外界的空气。

承蒙厂方好意，记者有幸参观了从取水到装瓶的全部过程。美中不足的是，站在图中所画的深潭旁，无论朝哪个方向拍照，总有一两幢厂房要跑到照片里来。

“您手上那张画啊？那是建厂以前请人来画的。这里原来风景可好了。”

据负责接待的河童介绍，倘若想拍到当年的景色，倒是可以登上附近一座小山。记者依言前往，果然在山顶找到了一处景致极佳的泉眼。附近居民正提着大大小小的容器来此取水。

记者也灌了一瓶，带回厂里请他们尝尝与贵公司的产品有何分别。

“您从上头打的？那得煮开了喝呀。我们卖的那个煮过了。”
NEWS_TEXT
        },
        {
          :title => "红魔馆诚聘住家女仆",
          :column => "人事广告",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
位于雅罗的红魔馆现因馆内业务需要，长期招募住家女仆若干名。欢迎活泼开朗、喜爱集体生活的妖精前来应聘。

本馆备有舒适的多人寝室，免费供应一日三餐及下午茶。春夏、秋冬制服各两套，另有宴会用礼服及外出采购时所需的便装。试用期间与正式录用后待遇相同。

日常工作包括庭院清扫、客房整理、餐桌布置及来客接待。初次离家工作的各位也不必担心，女仆长将亲自示范。若第二天仍有记不清楚的地方，可与当日新来的女仆一同再听一遍。

【应聘办法】
请于白天前往红魔馆正门，向门卫说明来意。识字者请携带本人简历一份，不识字者由接待人员代填。

【致曾在本馆工作过的各位】
近日有数名应聘者经查已在本馆任职多年。如仅仅是因为外出以后忘记了自己的寝室在几楼，请直接前往女仆长室询问，无须重新办理入职手续。

另，凡能提供上述人员外出采购时所携款项及购物清单下落者，本馆将另行致谢。

红魔馆女仆长　十六夜咲夜
NEWS_TEXT
        },
      ]
    },
    :third_war => {
      :name => "文々。新闻 第三号",
      :articles => [
        {
          :title => "板门战事持续，双方均称已取得重大进展",
          :column => "山中急报",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
截至本报付印时，板门附近的战斗仍在继续。诹访、神奈双方昨夜先后发表战报，宣布已将战线推进至对方境内。

据诹访方面公布的消息，昨日一昼夜间，守军共击退对方七次进攻，夺取哨所三处，俘获敌方人员四十余名。战报中特别提到，原先俯瞰板门大道的那座高地现已完全处于己方掌握之中。

约半个钟头以后，神奈方面也发表了攻占该处的消息。随战报一同送来的照片上，几名河童站在一块形状颇为奇特的岩石旁，正在向山下招手。

为弄清楚这座高地究竟在谁的手里，记者特地将两张照片重叠起来对着亮处看了看。就连石头上用白漆写着的禁止攀登四个字，位置也分毫不差。

两份战报均详细列举了对方在战斗中损失的物资及人员。有关己方的伤亡情况，诹访方面表示尚在统计之中，神奈方面则请记者以日后公布的正式名单为准。

今日清晨，市内已有几处张贴战报的布告栏前挤满了等候消息的居民。每当有工作人员提着浆糊桶出现，人群便会自动让出一条路来。

“麻烦你贴高一点吧。下面这几张是昨天晚上才贴上去的，人家好不容易才找到一张近照。”

经一位妇人提醒，工作人员把刚刚贴上去的捷报揭下来，往上移了约莫两尺。下面露出的是一排寻人启事。

另附本报记者于事发当晚摄得的照片一张。因当时现场十分混乱，如有了解照片中二人去向的读者，烦请来函告知。

【照片说明】从现场逃走的两名可疑女子。
NEWS_TEXT
        },
        {
          :title => "从板门回来的白狼天狗们",
          :column => "前线座谈",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
昨夜，记者在诹访市内一家即将打烊的食堂里，遇到了三名刚从板门换班回来的白狼天狗。经本人同意，本报将隐去她们的姓名及所属部队。以下为当时谈话的部分记录。

文　各位在前面辛苦了。刚才我看过今天的战报了，听说连那座山头都已经打下来了？

甲　你说的是哪一次啊？

乙　早上我们上去的时候，上面一个人也没有。过了一会儿下面说，待会儿要往那边打，让我们赶紧下来。

甲　等到下午叫我们再上去的时候，上面就有人了。

文　原来如此…………那么，各位这次回来能休息几天呢？

乙　几天？老板娘，刚才要的那三碗面麻烦快一点啊！我们还得赶回去换人吃饭呢！

丙　你上回写的那个，出差每天有多少补贴的事，到底是上哪儿打听来的？

文　那可是我亲自到负责发放津贴的部门去核实过的哦。怎么，难道还没有发到各位手里吗？

丙　我今天特地去问过了。他说得出了诹访才算出差，让我拿到过神奈的凭据来。

甲　那你把今天早上那张报纸拿给他看看啊！上面写着我们昨天就打到神奈去了吧？

乙　…………还有没有？给我也留一份。

文　啊呀呀，早知道各位这么喜欢看我的报纸，今天就多带几份过来了呢。

丙　等一下，你刚才是不是拍照了？说好不把我们登出来的吧？

文　请放心，照片刊登时自然会将各位的脸遮住的。

丙　那你倒是把墙上那张值班表也遮一下啊！

谈话到这里便匆匆结束了。临走前，三人将尚未动过的面条连碗一起端走，托记者告诉老板娘，明早若是换了另一批人来吃饭，碗也一定会托她们捎回来。明日早餐的三份钱，已经压在酱油瓶底下了。
NEWS_TEXT
        },
        {
          :title => "红魔馆诚聘住家女仆",
          :column => "人事广告",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
位于雅罗的红魔馆现因馆内业务需要，长期招募住家女仆若干名。欢迎活泼开朗、喜爱集体生活的妖精前来应聘。

本馆备有舒适的多人寝室，免费供应一日三餐及下午茶。春夏、秋冬制服各两套，另有宴会用礼服及外出采购时所需的便装。试用期间与正式录用后待遇相同。

日常工作包括庭院清扫、客房整理、餐桌布置及来客接待。初次离家工作的各位也不必担心，女仆长将亲自示范。若第二天仍有记不清楚的地方，可与当日新来的女仆一同再听一遍。

【应聘办法】
请于白天前往红魔馆正门，向门卫说明来意。识字者请携带本人简历一份，不识字者由接待人员代填。

【致曾在本馆工作过的各位】
近日有数名应聘者经查已在本馆任职多年。如仅仅是因为外出以后忘记了自己的寝室在几楼，请直接前往女仆长室询问，无须重新办理入职手续。

另，凡能提供上述人员外出采购时所携款项及购物清单下落者，本馆将另行致谢。

红魔馆女仆长　十六夜咲夜
NEWS_TEXT
        },
      ]
    },
    4 => {
      :name => "文々。新闻 第四号",
      :articles => [
        {
          :title => "客船失事，传说中的龙宫妈祖又出现了？",
          :column => "海路见闻",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
近日，一艘客船在航行途中失去消息。随后经过该处的船只在海面上发现了大量破碎的木板及行李，其中一只旅行箱经船主辨认，确为开船前由他亲手替客人搬上甲板的那一只。

令人费解的是，在沿岸几处港口都已经贴出告示，请来往船只留意海上漂流的生还者时，本报记者却在雅罗街头遇见了告示上正在寻找的两名年轻女子。两人当时正站在布告栏前，其中一人似乎对悬赏金额颇感兴趣。

据附近一带的老船员说，类似的事情从前也有过好几次。明明连船底都撞得粉碎，过了几天，落水的人却好端端地自己回来了。当地人认为，这是由于这一带自古以来便有一位专门搭救遇难船只的女神，俗称龙宫妈祖。

为此，记者走访了几位据说曾受过这位女神恩惠的船员。

“她披着一条很长的带子，说话客客气气的。送我回来的时候还再三叮嘱，千万别把底下的事情告诉别人。人家救了我一条命，这点小事我总得答应她吧？”

这位先生随即从柜子里取出一本装订得相当精美的书，翻到自己当年获救的那一章，指出插图上有两处画得不大像。

至于这位女神是如何在茫茫大海中找到遇险船只的，一位曾经两度获救的老水手向记者提出了一个很有意思的问题。

“头一回我掉下去的时候，她已经在底下等着了。第二回也是。你说她要是肯再往上游那么一点，提前跟咱们打个招呼，我那两条船兴许都还在呢。”
NEWS_TEXT
        },
        {
          :title => "若鹭姬缺席公演，九十九姐妹临时领唱",
          :column => "荆凑乐讯",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
原定于本周在荆凑举行的“草根没有派对”专场演出日前宣布延期。继唱片店的签售会及新曲试听活动之后，这已是主唱若鹭姬小姐连续第三次未能与歌迷见面了。

对于所属事务所发表的“本人正在休假”的声明，一名随团多年的工作人员颇感意外。据他说，前天晚上经纪人还打电话来问，若鹭姬有没有到他家里去玩。

当晚，乐团中已经抵达会场的九十九弁弁、九十九八桥姐妹决定利用原先的场地为等候多时的歌迷演奏几首曲子。由于平时负责演唱的若鹭姬不在，两人特地将歌词抄在纸上，分放在谱架两旁。

“第一句刚唱了几个字，底下就全接过去了。后来我想，干脆让他们唱好了。早知道就不用把字抄得那么大，害我连谱子都看不见。”八桥小姐说。

演出结束后，一段长约半分钟的现场录音迅速在骚灵乐团的歌迷间传开。录音标题为《主唱休假以后，草根没有派对终于全场开麦》。

作为答复，次日便有歌迷整理出普莉兹姆利巴乐团历次公演中小号破音的全部片段，按年代编排，分为上、中、下三辑。梅露兰小姐听过后亲自来信，指出中辑的第三处其实是台下有人在擤鼻涕。

有关若鹭姬小姐将退出乐团的传闻，事务所已予以否认。至于何时恢复活动，据称将于本人回来上班后当面商定。
NEWS_TEXT
        },
        {
          :title => "一盏红灯笼和一碟能治夜盲的烤八目鳗",
          :column => "夜市探访",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
在一条平日少有人走的小路上，最近有家只在入夜以后才开张的八目鳗摊子，生意好得出奇。附近几家酒馆的常客，近来也有不少人特地绕远路去那里吃上一顿宵夜。

“走到那个拐弯的地方，眼前忽然就黑了。四下里什么也瞧不见，只剩下远远的一盏红灯笼。我还以为自己这辈子就这样了呢。哪晓得坐下来吃了半条鱼，连隔壁桌欠条上写着多少钱都看得清清楚楚。”

据摊主米斯蒂娅·萝蕾拉小姐介绍，八目鳗有益于视力，早已是人尽皆知的常识。她特地将摊子摆在此处，也是考虑到夜间走这条路的人多半有此需要。

记者在店内逗留期间，果然有三位客人摸索着找上门来。其中一位进门时连凳子都没找着，结账时却一眼发现老板娘少找了他两枚零钱。

看来疗效确实相当显著。只是记者还有一事不明，像这样灵验的八目鳗，为什么不趁白天也多卖一些呢？

“白天？白天从这儿往前面一看就能看见大路了呀。谁还会拐进来啊？”

从摊子出来，记者试着往前走了约二十步，便回到了出发时的那家酒馆门口。
NEWS_TEXT
        },
        {
          :title => "旧都三日两夜温泉之旅，现正接受预约！",
          :column => "旅行广告",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
您是否已经厌倦了每逢假日便挤满游人的名山胜景？这个休息日，不妨随本社经验丰富的向导，到您的脚底下去走一走！

第一日　沿昔日运送罪人的古道前往旧都。抵达旅舍后自由活动。晚间由当地鬼族居民设宴款待，酒水不限量供应。

第二日　参观保留至今的旧街、酿酒作坊及旧地狱遗址。午后前往地灵殿附近，远眺地灵殿。晚间享用地底天然温泉。

第三日　早餐后清点人数，接回前一晚留宿于当地居民家中的团员，启程返回地面。

团费包括两夜住宿、五餐、往返交通及全程向导费用。自备酒器的旅客可于报名时领取旧都名酒一壶。

※不胜酒力者请于出发前告知向导。席间若有当地居民前来敬酒，请勿以“今天就陪您喝一杯”为由推辞。本社无法事先确定对方所使用的杯子的大小。

※本期广告中刊载的地灵殿内部照片由曾在该处工作的人士提供。欲参观内部的旅客，须事先自行取得主人的同意。
NEWS_TEXT
        },
      ]
    },
    5 => {
      :name => "文々。新闻 第五号",
      :articles => [
        {
          :title => "磁暴过后，神奈多地仍有怨灵出没",
          :column => "神奈通讯",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
连日来，神奈各地相继发生大范围磁暴。除部分地区一度中断供电外，通讯、运输等设施亦受到相当大的影响。昨日午后起，市内主要街道已陆续恢复通行，几处通往山腹的道路目前仍在封锁之中。

最早察觉到异常的是在山中从事测绘工作的河童。事发当日，分头出发的三支测量队依照各自所携带的罗盘向北前进，约一个钟头以后，竟在同一间茶馆里碰了头。

然而，较之仪器的失灵，更令当地居民感到不安的是，近来在地面上频繁出现的怨灵。

据本报向市内几家医院了解，已有多名在夜间外出的居民遭到怨灵袭击，其中也有赶来救助伤者的巡逻人员。昨晚，原先只在入山口处张贴的告示，已经贴到了住宅区的各个路口。

有关此次事故系神奈在地底进行的新型能源试验所致的说法，近日在市内广为流传。前往现场采访的各报记者昨日终于见到了亲自到医院探望伤者的八坂神奈子大人。

“受伤的人由我们负责照料。暂时还不能回家的人，也已经安排了住处。至于山里究竟出了什么事，等在下面工作的人都回来以后，我会给大家一个交代。”

一名记者随即追问，所谓的下面，究竟是指山脚下的研究所，还是指地底。

神奈子大人停下脚步，回头看了他一眼。

“你们要是肯把门口让开，担架倒是马上就能进来了。”

此后院方谢绝了所有记者的探访。
NEWS_TEXT
        },
        {
          :title => "自家院里涌出温泉，入浴时请先敲门",
          :column => "雅罗杂闻",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
继神奈传出地热异常的消息后，雅罗也接连有几户人家在自家院内发现了温泉。其中一户原本经营着一家小浴场，主人将新涌出的热水引入池中，试着开了两天门，竟把先前歇业了半年的老主顾们都招了回来。

“有几个老得我都快认不出来了。进门也不问价钱，把从前的澡票往柜台上一搁，掀开帘子就往里面走。”

说到这里，店主拿出一张已经褪了色的回数券。票面上印着的还是他父亲的名字。自从他接手这家店起，这种票便已经不再发行了。

最初发觉有些不对劲的是一位每晚都来泡澡的老人。据他说，前天他在池子里遇到了一位儿时的玩伴。两人谈得十分投机，临走前还约好了第二天再来。

“等我回去一说，我老婆就把柜子里那本礼簿翻出来给我看。那家伙下葬的时候，我们家还随了礼呢。”

那么，第二天他还敢赴约吗？

“当然得去啊！他昨天跟我说当年我结婚的时候送了我一对银杯子。我回去把礼簿从头翻到尾，明明就只有一只。”

目前，浴场已应有关部门的要求暂时停业。前来调查的人员表示，在弄清池中的客人都是从哪儿进来的以前，光在门口挂上一块休息的牌子恐怕没多大用处。
NEWS_TEXT
        },
        {
          :title => "寻找舍妹古明地恋",
          :column => "寻人启事",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
舍妹古明地恋于日前独自离家，至今尚未回来。以往也时常有出门后忘记回家的情形，不过此次走得似乎远了一些。如有在地面上见过舍妹的朋友，烦请来信告知地灵殿古明地觉收。

舍妹留着浅绿色的短发，常戴一顶系有黄色缎带的黑帽子，身穿黄色上衣、绿色裙子。胸前有一只和我一样的眼睛，平时一直闭着。

倘若她正在您家里做客，请替我问问她，临走前把家里的备用钥匙放在什么地方了。另请转告她，前些日子她看中的那双鞋已经买回来了，若是尺码不合适还可以去换。

她若愿意继续在外面玩些日子，也请由着她去。只是到了一个新的地方，记得给家里寄一张明信片。邮票就放在帽子里面，上回已经缝好了一个小口袋。

古明地觉 敬上

【本报附记】
委托人随信寄来其妹近照一张。因照片上只有一张空长椅，记者以为寄错了，特地去信询问。古明地小姐回信说，拍照的时候妹妹的确坐在那里，请本报再仔细找找。

经本报同人反复确认，照片上确有一名少女。至于最初提出照片上没有人的那位同事，刚才又来问了一遍，为什么要在报上登一张空长椅。
NEWS_TEXT
        },
        {
          :title => "稗田寺子屋新学期招收生徒",
          :column => "荆凑学讯",
          :photo => nil,
          :reserve_photo => true,
          :body => <<'NEWS_TEXT'
荆凑稗田寺子屋即日起接受新学期入学申请。凡有意就学者，无论年龄、种族及以往是否曾经入学，均可于开课前携本人姓名、住址及希望选修的科目前来登记。尚不会书写姓名者，入学第一日由老师教会以后再行补填。

【日间常设课程】
读写、算术、地理、日出史、世界史、习字及礼仪。拟前往飞鸟继续升学的学生，另设考前补习。

【本月公开授课】
上白泽慧音老师主讲《从荆凑的老街看日出的历史》。请于当日早晨在寺子屋门前集合，并自备午饭。沿途经过自己家门口的学生，未经老师许可不得擅自离队回家。

稗田老师主讲《史书上没有留下名字的人们》。本课每月开讲一次，日期视稗田书记公务另行通知。欢迎各位携带家中保存的书信、日记、账簿等前来旁听。原件当日归还。

【夜间班】
特为白天在店内帮忙的学徒及有意重拾书本的成年人开设。账目计算一科可单独报名。店主与学徒一同报名者，如有需要，可安排在不同班级上课。

※有关上学期历史考试的几处疑问，两位老师已于日前商议完毕。凡亲身经历过该段历史的学生，其答案与课本记载稍有出入者，请于放学后留下来，稗田老师希望能和各位详细谈谈。
NEWS_TEXT
        },
      ]
    },
    # 第六号：事件中输入 MaruNews(6)
    6 => {
      :name => "文々。新闻 第六号",
      :articles => [
        # 报道 1 · 日出消息
        {
          :title => "红魔使节抵达日出，会谈内容尚未公开",
          :column => "日出消息",
          :photo => nil,             # 填图片名，例如 "MaruNews/港口照片"
          :reserve_photo => true,    # 首页留照片区；false 可取消
          :body => <<'NEWS_TEXT'
红魔使节已抵达日出，获苏我摄政方面接待。双方会谈的详细内容尚未向本报公开。

一些商人希望新的交涉能减少往来中的阻碍；也有人担心，朝廷谈妥的事情最后仍要由沿街店铺承担费用。

本报记者向接待人员询问会谈安排，对方表示双方交流顺利。记者继续询问讨论了哪些事项，得到的答复仍然是：双方交流顺利。

目前能够确认的是，使团已入宫，相关接待正在进行。至于交流究竟将改变什么，本报会在取得可核实的消息后继续报道。

宫门外等待答复的时间，看来也属于外交的一部分。
NEWS_TEXT
        },
        # 报道 2 · 故国旧闻
        {
          :title => "日出之变以后，街上留下了哪些故事？",
          :column => "故国旧闻",
          :photo => nil,             # 填图片名，例如 "MaruNews/港口照片"
          :reserve_photo => true,    # 首页留照片区；false 可取消
          :body => <<'NEWS_TEXT'
日出之变结束了旧朝的权力格局。神子败亡，物部家受到重创，苏我家逐渐掌握摄政权。

如今谈起那场变故，不同人仍会从不同地方说起：有人记得宫中的诏令，有人记得被关闭的寺门，也有人只记得那一晚没能回家的亲人。

朝廷的记录能够说明谁在何时接掌了职位，却未必能回答每一个逃难者后来去了哪里。

在寺院与旧街附近，一些老人仍保留着当年的物件。本报曾询问为何没有丢弃。一位老人将东西收好，只说：“这不是给后来当官的人看的。”

这篇旧闻，本报还没有问完。
NEWS_TEXT
        },
        # 报道 3 · 奈良街谈
        {
          :title => "旧店换了招牌，旧客还会回来吗？",
          :column => "奈良街谈",
          :photo => nil,             # 填图片名，例如 "MaruNews/港口照片"
          :reserve_photo => true,    # 首页留照片区；false 可取消
          :body => <<'NEWS_TEXT'
日出的街道上，不少旧铺面已经换了主人。有的改卖新货，有的成了当铺，柜台后留下的却还是多年以前的抽屉。

一位店主告诉本报，接手店铺时曾收出几份旧账与书信。如今再看，许多名字都联系不上了。

记者问，既然如此，为何还保存着？对方表示，万一有人回来，至少能让他知道这家店后来变成了什么。

当然，也有店主只想提醒旧客：往年的欠账，不会因为招牌换了就自动消失。

本报建议返乡旅客先认清门口的字，再急着往屋里走。里面可能有人欢迎，也可能有人已经准备好了算盘。
NEWS_TEXT
        },
        # 报道 4 · 编后记
        {
          :title => "这次采访，陪同的人比回答的人还多",
          :column => "编后记",
          :photo => nil,             # 填图片名，例如 "MaruNews/港口照片"
          :reserve_photo => true,    # 首页留照片区；false 可取消
          :body => <<'NEWS_TEXT'
进入宫廷采访，与街头采访颇有不同。

问题尚未问完，旁边便有人确认应由谁来回答；答案刚说到一半，又有人提醒这句话是否适合刊登。本报记者最后得到了一份措辞周全的说明，纸张也十分漂亮。

啊呀呀呀，本报当然理解，各方都有自己的顾虑。

不过，关于会谈、旧政变与城中的种种传闻，读者还在等待可以核实的内容。若答案暂时缺席，本报会先把问题留下。

宫门里面说了什么，本报记者仍会追问。至于今日得到的那份漂亮纸张，已经妥善带回报社，免得有人日后说本报从未来过。
NEWS_TEXT
        },
      ]
    },
  }

  #--------------------------------------------------------------------------
  # 三、内部工具。一般无需修改；不改写全局字体、绘字或输入模块。
  #--------------------------------------------------------------------------
  def self.characters(text)
    return text.to_s.unpack("U*").collect { |code| [code].pack("U*") }
  end

  def self.rect(values)
    return Rect.new(values[0], values[1], values[2], values[3])
  end

  def self.set_font(bitmap, names, size, rgb, bold = false)
    bitmap.font.name = names
    bitmap.font.size = size
    bitmap.font.bold = bold
    bitmap.font.italic = false
    bitmap.font.color = Color.new(rgb[0], rgb[1], rgb[2], 255)
  end

  def self.draw_text(bitmap, x, y, width, height, text, align = 0)
    # 工程的“文字投影”保留了原绘字入口，新闻单独跳过投影。
    if bitmap.respond_to?(:sailcat_draw_text)
      bitmap.sailcat_draw_text(x, y, width, height, text, align)
    else
      bitmap.draw_text(x, y, width, height, text, align)
    end
  end

  def self.play_sound(name)
    return if name == nil || name == ""
    # 通过 Audio 原接口播放，兼容工程已有的音量设置。
    Audio.se_play("Audio/SE/" + name, SE_VOLUME, SE_PITCH)
  end

  def self.transition(frames)
    if TRANSITION_NAME == ""
      Graphics.transition(frames)
    else
      Graphics.transition(frames, "Graphics/Transitions/" + TRANSITION_NAME)
    end
  end

  def self.read(issue_id)
    # 第二章坏结局优先，兼容同时保留过渡开关的存档。
    key = issue_id
    if issue_id == 3 && $game_switches && ($game_switches[142] || $game_switches[144])
      key = :third_war
    end
    issue = NEWS[key]
    if issue == nil
      raise ArgumentError, "文文新闻：找不到编号 #{issue_id}，请检查 NEWS 资料区。"
    end
    Scene_MaruNews.new(issue_id, issue).main
    # 事件指令脚本若返回 false 会重试；正常合上必须返回 true。
    return true
  end

  # 优先兼容游戏原生输入：L 为上页，R 为下页，B 为合上。
  # 实体 PgUp／PgDn／X 作为补充；API 返回 0 时不会挡住原生输入。
  # 两种通道共用按住状态，避免同一次按键被重复识别；不改全局 Input。
  class Keys
    KEY_CODES = {:previous => 0x21, :next => 0x22, :close => 0x58}
    INPUT_KEYS = {:previous => Input::L, :next => Input::R, :close => Input::B}

    def initialize
      @native = nil
      if defined?(Win32API)
        begin
          @native = Win32API.new("user32", "GetAsyncKeyState", ["i"], "i")
        rescue StandardError
          # 外部键盘接口不可用时，仍可通过原生输入操作。
          @native = nil
        end
      end
      @last_down = {}
      @triggered = {}
      KEY_CODES.each do |name, code|
        @last_down[name] = Input.press?(INPUT_KEYS[name]) || physical_down?(code)
      end
    end

    def update
      KEY_CODES.each do |name, code|
        input_key = INPUT_KEYS[name]
        input_trigger = Input.trigger?(input_key)
        native_down = physical_down?(code)
        down = input_trigger || Input.press?(input_key) || native_down
        @triggered[name] = (input_trigger || native_down) && !@last_down[name]
        @last_down[name] = down
      end
    end

    def physical_down?(code)
      return false unless @native
      return (@native.call(code) & 0x8000) != 0
    rescue StandardError
      @native = nil
      return false
    end

    def trigger?(name)
      return @triggered[name]
    end
  end

  #--------------------------------------------------------------------------
  # 四、自动排版。照片区域只限制该篇首页，续页全部使用正常宽度。
  #--------------------------------------------------------------------------
  class Paginator
    NO_LINE_START = "，。！？、；：）》】」』〕〉…—,.;:!?)]}"
    NO_LINE_END = "（《【「『〔〈([{"

    def initialize(measure_bitmap)
      @measure = measure_bitmap
      @width_cache = {}
      @body = BODY_RECT
      @photo = PHOTO_RECT
      raise ArgumentError, "文文新闻：正文框或行高无效。" if
        @body[2] <= 0 || @body[3] < LINE_HEIGHT || LINE_HEIGHT <= 0
    end

    def build(issue)
      pages = []
      issue[:articles].each_with_index do |article, article_index|
        @pages = pages
        @article = article
        @article_index = article_index
        new_page(true)
        text = article[:body].to_s.gsub("\r\n", "\n").gsub("\r", "\n").strip
        # 普通单换行明确换行；空白行使用较小段间距。
        text.split("\n", -1).each do |paragraph|
          if paragraph.strip == ""
            @y += PARAGRAPH_GAP unless @page[:lines].empty?
          else
            remaining = MaruNewsReader.characters(paragraph)
            while !remaining.empty?
              prepare_line
              x, width = line_span
              count = fitting_count(remaining, width)
              line = remaining[0, count].join
              @page[:lines].push([x, @y, width, line])
              remaining = remaining[count..-1] || []
              @y += LINE_HEIGHT
            end
          end
        end
      end
      return pages
    end

    def new_page(first_page)
      @page = {
        :article => @article, :article_index => @article_index,
        :first_page => first_page, :lines => []
      }
      @pages.push(@page)
      @y = @body[1]
    end

    def reserves_photo?
      return @page[:first_page] && @article[:reserve_photo] != false
    end

    def overlaps_photo?
      return false unless reserves_photo?
      return @y < @photo[1] + @photo[3] + PHOTO_GAP &&
        @y + LINE_HEIGHT > @photo[1] - PHOTO_GAP
    end

    def line_span
      width = @body[2]
      if overlaps_photo?
        width = [width, @photo[0] - PHOTO_GAP - @body[0]].min
      end
      return [@body[0], width]
    end

    def prepare_line
      # 照片若被配置得很靠左，跳到照片下方，避免零宽行死循环。
      if overlaps_photo? && line_span[1] < BODY_FONT_SIZE
        @y = @photo[1] + @photo[3] + PHOTO_GAP
      end
      new_page(false) if @y + LINE_HEIGHT > @body[1] + @body[3]
    end

    def character_width(char)
      if !@width_cache.has_key?(char)
        @width_cache[char] = [@measure.text_size(char).width, 1].max
      end
      return @width_cache[char]
    end

    def fitting_count(chars, width)
      count = 0
      used = 0
      while count < chars.size && used + character_width(chars[count]) <= width
        used += character_width(chars[count])
        count += 1
      end
      count = 1 if count == 0
      # 某些字体的整串宽度与单字累加略有差异，再量一次实际字符串。
      while count > 1 && @measure.text_size(chars[0, count].join).width > width
        count -= 1
      end
      # 尽量避免中文逗号、句号落在行首，或左括号落在行尾。
      if count < chars.size && count > 1
        count -= 1 if NO_LINE_START.include?(chars[count])
        while count > 1 && NO_LINE_END.include?(chars[count - 1])
          count -= 1
        end
      end
      return count
    end
  end
end

#==============================================================================
# 阅读画面：在当前场景上方临时打开；不替换 $scene，不重建地图。
# 因此合上后保留正在执行的事件、人物站位和当前音乐。
#==============================================================================
class Scene_MaruNews
  def initialize(issue_id, issue)
    @issue_id = issue_id
    @issue = issue
    @page_index = 0
    @closed = false
  end

  def main
    @calling_scene = $scene
    begin
      Graphics.freeze
      create_sprites
      refresh_page
      MaruNewsReader.play_sound(MaruNewsReader::OPEN_SE)
      MaruNewsReader.transition(MaruNewsReader::OPEN_TRANSITION_FRAMES)
      loop do
        Graphics.update
        Input.update
        update
        break if @closed || $scene != @calling_scene
      end
      Graphics.freeze
    ensure
      dispose_sprites
      # 解除冻结，恢复原场景；不销毁 RPG::Cache 管理的素材。
      MaruNewsReader.transition(MaruNewsReader::CLOSE_TRANSITION_FRAMES)
      Input.update
    end
  end

  def create_sprites
    @keys = MaruNewsReader::Keys.new
    # 全屏阅读直接使用 Sprite，不创建或释放 Viewport。
    @background = RPG::Cache.windowskin(MaruNewsReader::BACKGROUND_NAME)
    @background_sprite = Sprite.new
    @background_sprite.bitmap = @background
    @background_sprite.z = 100000
    @canvas = Bitmap.new(640, 480)
    @text_sprite = Sprite.new
    @text_sprite.bitmap = @canvas
    @text_sprite.z = 100001
    MaruNewsReader.set_font(@canvas, MaruNewsReader::BODY_FONT_NAMES,
      MaruNewsReader::BODY_FONT_SIZE, [0, 0, 0])
    @pages = MaruNewsReader::Paginator.new(@canvas).build(@issue)
    raise ArgumentError, "文文新闻：该期未填写任何报道。" if @pages.empty?
  end

  def refresh_page
    @canvas.clear
    page = @pages[@page_index]
    article = page[:article]
    draw_title(article[:title].to_s)
    draw_photo(article) if page[:first_page] && article[:reserve_photo] != false
    MaruNewsReader.set_font(@canvas, MaruNewsReader::BODY_FONT_NAMES,
      MaruNewsReader::BODY_FONT_SIZE, [0, 0, 0])
    page[:lines].each do |line|
      MaruNewsReader.draw_text(@canvas, line[0], line[1], line[2],
        MaruNewsReader::LINE_HEIGHT, line[3])
    end
    draw_footer(page)
    draw_controls
  end

  def draw_title(title)
    r = MaruNewsReader::TITLE_RECT
    size = MaruNewsReader::TITLE_FONT_SIZE
    loop do
      MaruNewsReader.set_font(@canvas, MaruNewsReader::TITLE_FONT_NAMES,
        size, [255, 255, 255], true)
      break if @canvas.text_size(title).width <= r[2] ||
        size <= MaruNewsReader::MIN_TITLE_SIZE
      size -= 1
    end
    MaruNewsReader.draw_text(@canvas, r[0], r[1], r[2], r[3], title, 1)
  end

  def draw_photo(article)
    r = MaruNewsReader::PHOTO_RECT
    name = article[:photo]
    if name == nil || name == ""
      draw_photo_placeholder if MaruNewsReader::SHOW_EMPTY_PHOTO_FRAME
      return
    end
    begin
      image = RPG::Cache.picture(name)
    rescue StandardError
      # 照片未提供／路径写错时仍保留版位，不让阅读过程崩溃。
      draw_photo_placeholder
      return
    end
    scale = [r[2].to_f / image.width, r[3].to_f / image.height].min
    scale = [scale, 1.0].min unless MaruNewsReader::PHOTO_ALLOW_UPSCALE
    width = [(image.width * scale).to_i, 1].max
    height = [(image.height * scale).to_i, 1].max
    x = r[0] + (r[2] - width) / 2
    y = r[1] + (r[3] - height) / 2
    @canvas.stretch_blt(Rect.new(x, y, width, height), image,
      Rect.new(0, 0, image.width, image.height))
  end

  def draw_photo_placeholder
    r = MaruNewsReader::PHOTO_RECT
    color = Color.new(90, 90, 90, 90)
    @canvas.fill_rect(r[0], r[1], r[2], 1, color)
    @canvas.fill_rect(r[0], r[1] + r[3] - 1, r[2], 1, color)
    @canvas.fill_rect(r[0], r[1], 1, r[3], color)
    @canvas.fill_rect(r[0] + r[2] - 1, r[1], 1, r[3], color)
    MaruNewsReader.set_font(@canvas, MaruNewsReader::BODY_FONT_NAMES,
      18, [0, 0, 0])
    MaruNewsReader.draw_text(@canvas, r[0], r[1] + r[3] / 2 - 14,
      r[2], 28, "照片暂缺", 1)
  end

  def draw_footer(page)
    r = MaruNewsReader::FOOTER_RECT
    MaruNewsReader.set_font(@canvas, MaruNewsReader::BODY_FONT_NAMES,
      MaruNewsReader::FOOTER_FONT_SIZE, [0, 0, 0])
    suffix = page[:first_page] ? "" : "（续）"
    text = @issue[:name].to_s + " · " + page[:article][:column].to_s + suffix
    MaruNewsReader.draw_text(@canvas, r[0], r[1], r[2] - 80, r[3], text)
    MaruNewsReader.draw_text(@canvas, r[0] + r[2] - 80, r[1], 80, r[3],
      "#{@page_index + 1}/#{@pages.size} 页", 2)
  end

  def draw_controls
    # 用底板空白纸纹遮住原有 A/B 提示，只改变阅读画面，不改 PNG 文件。
    @canvas.blt(550, 388, @background, Rect.new(550, 322, 66, 66))
    MaruNewsReader.set_font(@canvas, MaruNewsReader::BODY_FONT_NAMES, 12, [0, 0, 0])
    next_label = @page_index == @pages.size - 1 ? "PgDn 合上" : "PgDn 下页"
    ["PgUp 上页", next_label, "X 合上"].each_with_index do |text, index|
      MaruNewsReader.draw_text(@canvas, 550, 394 + index * 18, 66, 18, text)
    end
  end

  def update
    @keys.update
    if @keys.trigger?(:close)
      close_book
    elsif @keys.trigger?(:next)
      if @page_index == @pages.size - 1
        close_book
      else
        turn_page(1)
      end
    elsif @keys.trigger?(:previous)
      turn_page(-1) if @page_index > 0
    end
  end

  def turn_page(direction)
    @page_index += direction
    MaruNewsReader.play_sound(MaruNewsReader::TURN_SE)
    Graphics.freeze
    refresh_page
    MaruNewsReader.transition(MaruNewsReader::PAGE_TRANSITION_FRAMES)
  end

  def close_book
    MaruNewsReader.play_sound(MaruNewsReader::CLOSE_SE)
    @closed = true
  end

  def dispose_sprites
    @text_sprite.dispose if @text_sprite && !@text_sprite.disposed?
    @background_sprite.dispose if @background_sprite && !@background_sprite.disposed?
    @canvas.dispose if @canvas && !@canvas.disposed?
  end
end

# 唯一公开的事件指令，保留作者要求的大小写；其余名称放在独立命名空间。
def MaruNews(issue_id)
  return MaruNewsReader.read(issue_id)
end
