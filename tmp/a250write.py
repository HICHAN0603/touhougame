from a250base import *
import os,hashlib
original=path.read_bytes()
scene=Reader(original).read()
events=scene.attrs['@events']
assert [len(x) for x in [a,b,*rest]]==[513,321,1]
assert dump(ev)==dump(events)
cast={'marisa':(0,'魔理沙'),'alice':(21,'爱丽丝'),'reisen':(22,'铃仙'),'iku':(23,'衣玖'),'tewi':(5,'帝'),'kaguya':(8,'辉夜'),'seiran':(2,'清兰'),'ringo':(3,'铃湖'),'sagume':(1,'探女'),'mima':(1,'魅魔'),'rin':(3,'麟')}
first=[];second=[];out=first

def cmd(code,*args):
 out.append(Obj('RPG::EventCommand',{'@parameters':[v.encode() if isinstance(v,str) else v for v in args],'@indent':0,'@code':code}))
def use(start,end):out.extend(copy.deepcopy(src[start:end]))
def wait(n):cmd(106,n)
def anim(actor,num,delay=10):
 cmd(207,actor,num);wait(delay)
def audio(name,code=250):cmd(code,Obj('RPG::AudioFile',{'@volume':90,'@name':name.encode(),'@pitch':100}))
def route(actor,*steps):
 moves=[Obj('RPG::MoveCommand',{'@parameters':list(s[1:]),'@code':s[0]}) for s in [x if isinstance(x,tuple) else (x,) for x in steps]+[(0,)]]
 cmd(209,actor,Obj('RPG::MoveRoute',{'@list':moves,'@skippable':True,'@repeat':False}))
 for move in moves[:-1]:cmd(509,move)
def lines(text):
 for line in text.split('|'):
  while len(line)>22:
   cut=max([i+1 for i,c in enumerate(line[:22]) if c in '，？！。；、' and i>=8] or [min(20,len(line)-5)]);
   while line[cut] in '，、？！。…—～」':cut-=1
   cmd(401,line[:cut]);line=line[cut:]
  cmd(401,line)
def talk(script):
 for row in script.strip().splitlines():
  who,words=row.split(' ',1)
  if who.startswith('e'):
   head=r'\p[4]\name[永琳]\gf[八意永琳, '+who[1:]+']'
  else:
   actor,name=next(data for base,data in cast.items() if who.startswith(base))
   head=rf'\p[{actor}]\name[{name}]\r[{who}]'
  cmd(101,head);lines(words)
def place(actor,x,y,d):cmd(202,actor,0,x,y,d)
def sync():cmd(210)
src=a
use(0,64);sync();audio('048-Explosion01');cmd(225,5,6,16);anim(-1,10)
talk('''marisasup 呜哇————？！
alicesup 什么声音？！''')
route(22,(29,5),4,4);sync();talk('reisensup …………师父大人！！');sync();use(66,79)
cmd(223,a[3].attrs['@parameters'][0],8);wait(10)
cmd(201,0,250,17,11,4,1);place(21,18,11,4);place(22,16,10,4);place(23,18,10,4)
cmd(223,a[62].attrs['@parameters'][0],8);wait(12)
talk('reisenanger 你这家伙！等一下再找你算账！')
use(83,91);route(22,1,16);sync();wait(15)
talk('''reisenem ……………………
alicethink …………怎么了，铃仙？
reisensup 头…………头………………
marisaem 哈？''');anim(22,10)
talk('''reisensup 二号的头掉下来了啊啊啊啊啊————！！
marisasup 什么————？！''')
route(-1,37,1,17,38);route(21,1,17);sync()
talk('''marisafail 呜…………这、这也未免太…………
alices …………等一下，魔理沙。
alicethink 你看她的脖子那里。
marisasup …………诶？
marisaem 怎么全都是些乱七八糟的线啊？
ikusup 这是…………机械人？''')
route(22,17);talk('reisensup 师父大人！这到底是怎么回事啊？！');use(93,97);talk('reisenem …………哈？');use(97,102)
talk('''e0 毕竟前来投奔自己的孩子，总该先给她检查一下身体吧？
ringothink …………您平时给人检查身体的时候，还有往里面塞炸弹的习惯吗？
e1 呵呵，那也要看是什么人了。
kaguyaneet2 铃仙，你回来得稍微晚了一点呢。
kaguya 刚才那孩子还在这里好端端地给我们端茶，突然就掏出手枪朝永琳开了一枪。
tewiem 吓死咱了，差一点就把茶给洒了。
kaguyaneet 然后就变成现在这个样子了。
reisenem 二号…………朝师父大人开枪？''');use(102,107)
talk('''marisaem …………因幡Z？
tewiem 怎么听起来像是咱的强化版…………''');use(107,112)
talk('''sagume 清兰。
seiransup …………！
sagume 不必多问。''');route(1,37,4,38);sync();use(115,133)
talk('''kaguyaneet2 嗯嗯，不要。
seiran …………公主殿下，我还没有念完。
kaguyasup 诶？刚才不是已经念过一次了吗？
seirananger 因为刚才念到一半的时候突然发生了爆炸，所以得重新念一遍…………
kaguyahappy 真是辛苦你了呢。
seiran ………………
ringoanger 啊啊啊，算了算了，给我吧。''');route(3,2,19);sync()
talk('''ringo 公主殿下，对于您当年的出逃行为，月夜见大人可以酌情予以宽免。
ringohappy 甚至，我们可以为您重新提供之前居住的宫殿。
ringo 当然，这些事情可以在月都法庭上谈判。''');use(142,151)
route(23,17);use(153,156);route(3,3,19);sync()
talk('ringo 当然，为了迎接两位大人回到月都，我们可是做了相当充分的准备。');route(23,16);talk('iku 原来如此…………');use(156,159)
talk('''marisaem …………其实我刚才也想说这个。
alicethink 话说回来，你们好像完全没有问过|永远亭其他人的意见呢。''');use(161,169)
route(2,18);route(3,18);anim(22,10)
talk('''seiran ………………
ringohappy …………好久不见啦，铃仙。
reisenfail 啊、啊哈哈…………好久不见…………
reisenem ……………………''');route(22,37,3,3,3,1,17);sync();use(180,185);use(177,180);talk('reisen 啊…………是！');use(190,197);use(187,190);use(197,207)
talk('marisaem 早知道刚才就不过来了…………');use(207,215)
talk('''reisenfail 可是！她当时还在跟我说话啊！
reisenanger 我怎么可能知道她说着说着|就会突然把我从后面推下去啊！
e6 所以你就这么一路游到龙宫去了？
reisenfail 我也很想知道为什么会游到那里去啊！！''');use(217,230)
talk('''kaguyaneet 说起来，那件羽衣我以前还穿过呢。
marisasup …………啊？
kaguyahappy 当年那帮家伙来接我的时候啊。
kaguyaneet2 怎么样，要我给你讲讲吗？
marisaem …………现在还是算了吧。''');use(230,235);use(236,247)
route(3,17);route(2,18);wait(10)
talk('''sagumethink …………………………
ringothink …………喂，清兰。
seiran …………干嘛？
ringosup 我们好像上当了诶。
seirananger …………这种事情就不用特地告诉我了。''');use(247,258)
talk('''iku …………不防的。
kaguyasup 诶？
iku 洗过以后还得晾干，一般需要两到三个时辰左右。
kaguyaem ………………
marisaem …………没有人在问你这个吧。''');route(1,19);route(2,19);route(3,19);use(258,265)
talk('e0 是呢…………上次见到她们的时候，一个个都还没有我这么高呢。');use(265,276)
talk('''kaguyaneet 唔…………那么，永琳。
kaguyaneet2 要不我们就稍微跟她们回去一趟吧？
seiransup …………真的？！
kaguyahappy 等我什么时候住腻了这里以后。
seiran …………………………
tewicheat 公主上次住腻一个地方花了多长时间来着？
e0 一千二百年左右吧。
ringothink …………探女大人，我们先找个地方住下来如何？
sagumeem …………你们两个稍微给我认真一点。''');anim(1,8)
talk('''sagume 既然两位执意如此，那么在下也只能按照命令行事了。
sagume 清兰、铃湖。
seirananger 是！
ringohappy 了解～''')
for j in [7,9,10,31,32,34,37]:route(j,4)
wait(12);talk('reisensup …………师父大人！');use(276,325)
talk('aliceanger 等一下等一下！先让她把东西还给你啊！');use(325,328)
talk('''marisaanger …………我有说过要借给你吗？！
e0 不过…………稍微有点可惜呢。''');route(4,18);wait(15)
talk('''e0 如果早一点拿到这把折扇的话，|\c[2]二号其实也没必要死掉吧。\c[0]
reisensup …………诶？''');use(331,333);anim(4,8);route(4,16)
talk('''sagumethink …………原来如此。
sagume 这么说来，从一开始您就已经准备好|把我们送回去了么？
e1 呵呵，这么多年过去，你的反应还是一如既往地快呢。
sagumethink ………………
sagume 不过，既然已经知道了您的打算，在下自然也不会再让您————''');use(336,342)
talk('''sagumesup …………？！
e1 或许你确实不该说话呢，探女。
e3 刚才还差那么一点点的说。''');use(342,351)
talk('ringosup 诶？这边吗？');route(3,2,19);sync()
talk('''tewihappy 嗯嗯，就是那里！刚才进来的时候，您可没站这么偏啊。
ringo ……………………
seirananger 你个白痴！！干嘛真的站过去啊！！
ringosup 啊————？！
sagumesup 这个气息…………水轮印？！''');use(357,364)
talk('''seiransup 等、等一下！探女大人！！
ringoanger 啊啊啊啊啊！这下回去又要写检讨了————！
sagumethink ………………
sagume 八意大人。
e6 嗯？
sagume 您欠绵月家那两个孩子的解释，还是请您有朝一日亲自去说吧。
e1 呵呵，有机会的话。''');use(364,366);cmd(224,b[71].attrs['@parameters'][0],24);use(366,378)
place(1,14,14,8);place(3,15,15,8);use(378,382)
talk('''marisaem ……………………
alice 怎么了？
marisaem …………我刚才还在想待会儿先打哪一个来着。
kaguyahappy 哎呀呀，那可真是不好意思呢～''');use(382,407)
route(22,37,1,1,3,16);sync();talk('''reisenem …………师父大人。
e0 怎么了？
reisenthink 那孩子…………以前在月之都的时候，真的一直都在打年糕吗？
e0 应该是事先准备好的记忆吧。
reisenem …………这样啊。
reisenem 亏我还听她抱怨了整整一个下午呢…………''');route(5,37,(29,5),1,1,1,3,18);sync()
talk('''tewi …………喂，铃仙。
reisenem 干嘛啦。
tewi 她借咱的那本料理书还在你那里吗？
reisenthink …………什么料理书？
tewi 昨天找咱借的啊。
tewiem 说是先稍微看一下，免得到时候什么都不会，被前辈笑话了。
reisenem ……………………
reisenem …………明明跟她说过我会教她的。''');wait(24)
talk('''tewi 好啦好啦，待会儿咱帮你一起搬进去吧。
reisenem …………嗯。''');route(5,2,4,4,4,16,38);route(22,2,4,4,16);sync()
use(407,415);talk('iku 是的，在下永江衣玖，奉龙宫之命前来调查水轮印失窃一事。');use(415,440);sync();use(440,443)
talk('ikuem …………果然是您啊。');use(443,449)
talk('''iku 只是有一件事情在下想要请教您。
e0 请说。
iku 您在取走水轮印之前，应该知道那下面封印着什么吧？
e6 嗯？那条黑龙吗？
iku …………是的。
e0 怎么了？
ikuem …………它醒了。
e1 哦，果然醒了啊。
ikuem ………………………………
marisaem …………衣玖？
ikuem …………恕我冒昧。
iku 您刚才说的…………是果然吗？
e0 是啊，毕竟当初就是用水轮印把它封起来的嘛。
e0 取走以后自然就会醒过来了。
ikuanger ……………………………………''');anim(23,8,18)
talk('''aliceem …………魔理沙，你稍微离她远一点。
marisaem 为什么？
alicefail …………我头发已经开始飘起来了。
ikuanger 您…………您知不知道为了处理那条龙，我们龙宫这几天究竟…………！！
tewisup 啊？不是说那条龙已经被干掉了吗？
ikuem ………………
tewi 咱回来的时候还特地去看了一眼呢。
marisaem 是啊，托某只兔子的福，本小姐这辈子还是第一次在海底屠龙呢。
e1 哎呀，那真是帮了大忙了。
e0 我本来还打算明天亲自过去一趟的。
ikusup …………明天？
e6 嗯，今天这边不是还有客人吗？
ikuem …………………………
ikuem …………在下明白了。
marisaem …………你真的明白了吗？
iku 总之，这件事情暂且搁置一旁…………''');use(449,457)
talk('marisa …………这么说起来。');use(457,459);talk('alicethink 所以水轮印和氐人族长寿的秘密没有任何关系吗？');use(461,467)
talk('''marisahappy …………那个，公主殿下。
kaguyaneet 嗯？
marisahappy2 你们家那个药…………能给我闻一下吗？
aliceem …………你还真是一点都不客气啊。''');use(467,470)
talk('''iku 啊，在那之前还有最后一件事。
e6 嗯？
iku 能否麻烦您给在下写一份证明？
e6 …………证明？
iku 关于此次水轮印失窃事件，确系由其原持有者本人授意一事。
iku 最好能够注明您的姓名、住址以及取回水轮印的具体缘由。
ikuhappy 另外还请在末尾签个字。
e0 ……………………
marisaem …………你还真敬业啊。
ikuem …………我说各位。
ikuem 你们该不会以为事情解决了，我回去以后就不用写报告了吧？
tewihappy 噗哈哈哈哈哈哈————！！''');route(23,19);anim(5,10)
talk('''iku 还有那边那位笑得很开心的小姐。
tewisup 诶？
iku 关于擅自闯入龙宫禁地以及破坏公共设施一事，稍后也请您配合一下。
tewiem …………………………
marisahappy2 哈哈哈哈哈哈哈哈哈哈！！！！
iku 魔理沙小姐也一样。
marisasup 哈？！
iku 您那艘船的残骸…………|至今还堵在海底洞窟里面呢。
marisaanger 那他妈到底是拜谁所赐啊————？！
ikuem ……………………
ikuem …………那么，关于那艘船的事情，在下就酌情予以省略了。
aliceem …………还真是灵活呢。''');use(470,489)
talk('marisaem2 这就是不匿名的安全风险了。');use(491,496);talk('marisasup …………！！');use(496,501);talk('e1 呵呵…………');use(501,504);talk('marisaanger 喂！！');use(504,506);talk('marisahappy …………总算可喜可贺！');use(508,513)
# Second scene
src=b;out=second
use(0,11);talk('''reisenem …………………………
marisaem …………你这张乌鸦嘴。''');cmd(225,4,5,14);use(11,43);audio('场景——冴月麟',241);use(43,50)
talk('tewisup 等、等一下！咱明明已经把她甩掉了啊！');use(50,55);cmd(101,r'\name[？？？]');lines('狐假虎威的游戏还要玩到什么时候？');talk('rinsup …………啊呀。');cmd(242,1)
cmd(101,r'\name[？？？]');lines('终于带对地方了吗，「小丑」麟。|如果你再带错一次搞不好我会直接毙了你。');anim(-1,11,16);talk('marisasup ………………诶？');route(3,37,3,3,19,38);sync();use(55,58);use(61,75);cmd(246,2);audio('Scar44',241);route(-1,37,1);sync();wait(12);use(75,85)
route(-1,(29,5),(14,0,2),2,16);use(91,100);route(-1,(14,0,-2),16);use(104,108);sync();talk('marisafail 疼疼疼疼疼………………');use(108,112)
talk('''mima 哦？你还知道我是你师父啊？
marisaanger 这句话应该由我来说才对吧！！''');use(112,129);talk('e0 …………原来如此。');use(129,152);talk('marisaem …………哈？');use(152,190);use(190,197);talk('mimaem …………你今天的话格外多呢，麟。');cmd(242,2)
talk('''rinhappy 是是是～那么容我把刚才的话说完吧。
rinduel 这里确实只有组长一个人…………|但是你们可能也只有四个人哦。''');use(200,219);audio('场景-危难时刻',241)
talk('''tewianger 公主殿下！！现在是享受的时候吗？！
rinthink 嗯？这个兔子没接触过水轮印，所以没有受到术式的影响吗？
rinhappy 呵呵，亲爱的月之头脑大人，连我对水轮印做了两层手脚都没有发现吗？
e6 …………………………
iku …………容我确认一下。
rin 嗯嗯？
iku 之前在鬼岩城内企图夺取水轮印的人，就是您没错吧？
rinhappy 哎呀呀，漂亮的龙宫使者小姐也认识我吗？
iku …………果然是您啊。''');route(23,37,1,18);sync()
talk('''iku 魔理沙小姐。
marisaem …………干嘛？
ikuduel 那边那位能否交给在下处理？
rinem ………………
rinem 那个…………咱刚才是不是已经说明过，咱只是个观察者来着？
iku 根据龙宫方面的规定，您现在已经涉嫌参与至少三起………………
rinsup2 组长！！
mimahappy 哈哈哈哈哈哈哈！！
mimahappy2 看来你在这边也相当受欢迎呢，麟。
rinem …………真是的。''');route(3,37,(29,5),1,2,2,19,38);sync();route(1,19)
talk('''mima 那么，剩下的就是你们了。
marisasad ……………………
mima 怎么了，魔理沙？|刚才不是还有很多事情想问我吗？
marisasad …………师父。
marisas 我说啊…………你是不是一直都知道我在找你？
mima ………………
alicesad 魔理沙…………
marisas 爱丽丝你先别说话。''');wait(16)
talk('''marisas 我问你是不是一直都知道我在找你啊？
mimahappy2 呵呵，你闹出那么大的动静，想不知道也很困难吧？
marisasad …………………………
marisaem 哈哈…………哈哈哈哈哈哈…………
mimasup 嗯？
marisas 我还以为你死在哪个荒山野岭里面了呢。''');anim(-1,8);cmd(225,3,5,8)
talk('''marisaanger 搞了半天原来还活蹦乱跳地|在外面当什么狗屁组长啊？！
rinhappy 哎呀，这话咱可不能当作没听见呢～
marisamelee 你给我闭嘴！！
rinem ……………………
reisenfail …………好、好可怕。
alices …………这家伙真的生气了啊。
marisaanger 五年啊！！整整五年！！
marisaanger 就算是出去生个孩子，|现在也已经满地乱跑了吧？！
mimahappy2 哦？你希望我给你带个师妹回来吗？
marisamelee 谁他妈跟你讨论这个了啊！！！
marisaanger 你知不知道我光是在魔法森林里|就找了你多长时间啊？！
mima 我倒是听说有人把我以前住的地方|翻了个底朝天呢。
marisaem ………………
mima 连地下室里那几个上了锁的柜子都给我撬开了。
marisaem2 ……………………''');route(21,17);anim(21,11)
talk('''aliceem …………原来是你撬的啊。
marisaanger 那是为了寻找线索！！
mima 那么，线索找到了吗？
marisaem …………没有。
mima 里面的魔导书呢？
marisaem ………………
marisaem2 …………顺便拿回去研究了一下。
mimahappy 哈哈哈哈哈哈哈哈！！
aliceem 亏你当时还有脸跟我说|是魅魔老师留给你的遗产…………
mimasup …………遗产？
marisamelee 啊啊啊啊啊！爱丽丝你也给我闭嘴！！''');route(1,37,4,38);sync()
talk('''mimahappy2 那么，就当作是我留给你的遗产好了。
mima 作为交换，把水轮印交给我如何？
marisas ………………
marisas …………想得美。
mima 哦？
marisaanger 连个招呼都不打就消失了五年，一回来就想从我这里拿东西？
marisaanger 天底下哪有这么便宜的事情啊！
mimahappy2 呵呵…………那你打算怎么办？''');anim(-1,8,16)
talk('''marisas …………师父。
marisa 以前你说过吧？
marisa 什么时候能在你手底下赢上一次，就算我出师了。
mima ………………
mimasup 我有说过这种话吗？
marisaanger 你这家伙————！！！
mimahappy 哈哈哈哈哈哈！！开个玩笑，开个玩笑而已。
mimahappy2 不过我记得上一次你来找我要求出师的时候，好像连我家的窗户都给炸飞了呢。
aliceem 还有隔壁的屋顶。
marisaem …………为什么你会知道？
aliceanger 因为那是我家的屋顶啊！！
mimahappy 呵呵………………
mima 那么，魔理沙。
mimahappy2 这次也打算把自己一起炸飞吗？
marisahappy 嘿嘿…………你就尽管笑吧。
marisamelee 待会儿可别哭着求我放过你啊！
reisensup 等、等一下，魔理沙小姐！''');route(-1,19)
talk('''marisa 啊？
reisenthink 您刚才说的出师…………|是一定要一个人打赢她吗？
marisasup …………诶？''');route(-1,16);wait(12)
talk('''marisaem …………师父，有这条规定吗？
mima …………没有呢。
marisahappy2 哦哦哦哦哦哦————！！''')
route(22,37,(29,5),(14,-1,3),16);wait(4);route(23,37,(14,-1,2),16);wait(3);route(21,37,(14,-1,3),16);sync()
talk('''aliceem …………真是拿你没办法。
ikuduel 那么，在下也就不客气了。
mima 嗯？那边的兔子也要来吗？
reisenem ………………
reisenfail 说实话…………我现在非常想找个地方|躲起来的说。
reisenduel 但是师父大人她们都在我后面啊…………
kaguyahappy 铃仙～加油哦～
tewicheat 打赢了咱就把上个月欠你的钱还给你！
reisenanger 你现在就给我还啊！！
mimahappy 呵呵呵呵…………有意思。''');cmd(242,2);anim(1,74,22)
talk('''mimablack4 那么，就让我看看吧。
mimaangry2 这五年来，你究竟长进了多少！
marisamelee 大家，一起上！
marisamelee 把这个不良师父揍一顿————！！''');use(319,320)
cmd(242,2);wait(20)
talk('''marisafail 呼…………呼………………
reisenfail 呜…………已经不行了…………耳朵里面全都是嗡嗡嗡的声音…………
ikuem …………在下今天所经历的事情，恐怕已经足够写上一本书了。
alicesad 魔理沙…………还站得起来吗？
marisafail 废、废话…………本小姐还………………''');route(-1,(14,0,0),17);sync();cmd(225,2,5,6);wait(14)
talk('''aliceem ………………
mima ………………
rinthink 哦呀呀………………
rinhappy 组长，您的帽子呢？
mimaem2 …………闭嘴。
marisasup …………诶？''');route(-1,16,(14,0,0));sync();wait(12)
talk('''marisa ………………
marisahappy 噗。
mimaem ……………………
marisahappy2 哈哈哈哈哈哈哈哈哈哈哈哈哈！！
marisahappy 爱丽丝！你快看啊！我把她那顶破帽子给打飞了啊！！
aliceem …………你倒是很有精神嘛。''');audio('还魂草变奏',241)
talk('''mima …………最后那个魔法，是谁教你的？
marisasup …………哈？
mima 我可不记得教过你这种乱七八糟的东西。
marisa 我自己弄出来的啊。
mimasup 你自己？
marisaanger 废话！教我的那个人都已经跑路五年了，我上哪儿找人教我去啊？！
mima …………………………
mimahappy 呵呵…………哈哈哈哈哈哈！
marisaem 笑、笑什么啊！
mima 没什么。
mimahappy2 看来当年把你一个人丢在魔法森林里，倒也不全是件坏事呢。
marisaanger 你少给自己的失职找借口啊！！''');route(21,1,17);sync()
talk('''alices …………魅魔老师。
mima 嗯？
alice 这家伙以前每隔一段时间就会跑到我家里来，问我有没有见过您。
marisaem …………喂，爱丽丝。
alicethink 后来就不怎么问了。
alice 因为只要一听说哪里出现了一个长得有点像您的家伙，她自己就已经跑过去了。
mima ……………………
alices 所以刚才那个玩笑…………|我个人觉得一点都不好笑呢。
marisasad 爱丽丝……………………''');wait(17)
talk('''aliceem 而且每次路费还都是找我借的。
marisaem ………………
marisaanger 最后这句话有必要特地说出来吗？！
mima …………呵呵。''');route(1,18);wait(10)
talk('''mimahappy2 真是麻烦你了呢，爱丽丝。
aliceem …………您也知道啊。
rin 组长，差不多该走了哦？''');cmd(121,37,37,1);wait(50)
for j in (4,5,8):anim(j,8,4)
talk('''tewihappy 哦哦哦哦哦！能动了能动了！
kaguyaneet2 啊呀呀，结束了吗？
e0 ………………
mimahappy2 呵呵，真是遗憾呢。
mima 看来你的术式维持的时间，比我预计的还要稍微短上一些。
rinem …………您刚才要是少说几句，说不定我们现在已经回去了呢。
e1 怎么样？还需要我稍微帮一下忙吗？
mima 不必了。
mimahappy2 再继续纠缠下去的话，搞不好连我也要被送到月亮上去了呢。''');route(1,16);anim(3,74,12)
talk('''marisasup …………等等！师父！！
mima 还有什么问题吗，不孝徒弟？
marisaem …………刚才那个。
mima 嗯？
marisa 到底算不算我赢了啊？
mima ……………………
mimahappy2 呵呵，到头来你最在意的还是这个吗？
marisaanger 当、当然了！我可是等了五年了啊！''');route(1,19);wait(20)
talk('''mima ………………
mimahappy2 干得不错，魔理沙。
marisasup …………诶？
mima 比我想象中的还要出色得多呢。
marisasad …………………………
marisahappy 嘿、嘿嘿…………那当然啦！
mimahappy2 不过，拿四个人来打我一个人，亏你也好意思问自己是不是出师了呢。
marisaanger 你刚才明明说过没有这条规定的啊！！
mimahappy 哈哈哈哈哈哈哈！！''');route(1,16);wait(12)
talk('''marisas …………喂，师父！
mima 嗯？
marisasad …………你什么时候回魔法森林啊？''');wait(24)
talk('''mimahappy2 呵呵…………偶尔也该由徒弟主动来拜访一下自己的师父吧？
marisaanger 那你倒是告诉我去哪里找你啊！！
mima 刚才不是已经告诉过你了么？
marisasup …………诶？''');route(1,19);wait(12)
talk('''mima 雾雨魔理沙。
mimahappy2 我很期待看到你也加入怪绮组的一天。
alicesup …………！！
rinhappy 哦哦…………还真是相当不得了的待遇呢。
rinhappy2 那么各位，有缘再见啦～
ikusup 等等！那边那位小姐！！关于鬼岩城的事情还没有————''');cmd(207,1,74);cmd(207,3,74);wait(14);cmd(224,b[71].attrs['@parameters'][0],12)
for j in (1,3):route(j,37,(42,0))
sync();wait(24)
talk('''ikuem ………………………………
ikuem …………跑掉了。
marisasad ………………………………
alicesad …………魔理沙？
marisa 爱丽丝。
alice 嗯？
marisaem …………我刚才怎么就忘了问她呢。
alicethink 问什么？
marisaem2 …………那几本魔导书到底还要不要还啊？
aliceem ……………………''');route(21,4,4,17);sync();anim(-1,10,5);cmd(225,3,5,6);route(-1,18)
talk('''marisafail 好疼！！
aliceem …………亏我还稍微担心了你一下。
marisahappy 哈哈哈哈哈哈…………''');route(-1,16);wait(18)
talk('''marisa …………怪绮组啊。
marisahappy 嘿嘿，总算让我给找着了。''');cmd(242,2);wait(25);out.append(copy.deepcopy(a[396]));route(4,16);route(-1,19);route(21,19);route(22,19);route(23,19);sync()
talk('''e0 真是出乎意料的客人呢。
e1 不过，这样一来…………|倒是又让你们帮了一个大忙。
kaguyaneet 那么，永琳，刚才进行到哪里来着？
e0 水轮印的交接仪式，公主殿下。
kaguyahappy 啊，对对对。
kaguyahappy 那么，伟大的水轮印交接仪式第二次正式开始啦～
marisaem …………这次应该没有人了吧？''')
for actor in (-1,5,22,23,21):route(actor,17,(15,7),18,(15,7),19 if actor in [-1,21,22,23] else 16)
sync();talk('''tewiem ………………
reisenem ………………
ikuem ………………
aliceem ………………为什么我们要这么做？''');anim(-1,8,15);audio('055-Right01');cmd(101,r'获得了\c[2]水之天仪\c[0]！')
talk('''marisahappy2 哦哦哦哦哦————！！
marisahappy 终于啊！终于到手了啊！！
marisahappy 爱丽丝！你知道为了这玩意儿，本小姐这几天究竟吃了多少苦头吗？！
aliceem …………你吃的那些苦头，好像我也一口都没落下吧？
marisahappy 啊哈哈哈哈，那倒也是…………
kaguyahappy 既然难得来了一趟，各位不妨在永远亭住上一晚如何？
kaguyaneet2 正好我这里还有几个相当有意思的难题，一直都找不到合适的人来————
marisaanger 不用了！！
kaguyasup …………诶？
marisaem …………虽然不知道为什么，但是刚才突然有了一种相当不好的预感。
aliceem …………真巧啊，我也是。
tewi 那么，铃仙。咱们先把二号搬进去吧？
reisenem 啊…………嗯。''');route(5,37,(29,5),3,3,3,3,1,1,1,1,17);route(22,37,1,3,19);sync()
talk('''reisenem 那个…………魔理沙小姐。
marisa 嗯？
reisenthink 您之前…………一直都在找您的师父吗？
marisa 是啊，找了好几年了呢。
reisenem …………这样啊。
marisa 怎么突然问起这个了？
reisenhappy 没什么…………只是觉得，还能再见到她真是太好了呢。
marisasad ……………………
marisa …………是啊。''');route(22,18);anim(5,10,12);route(-1,16)
talk('''marisa 啊，对了！铃仙！
reisensup 诶？
marisahappy 你们永远亭里面应该有厨房吧？
reisenem ……………………
reisenanger 所以说到底为什么您还在惦记着兔肉火锅的事情啊————！！
marisahappy2 哈哈哈哈哈哈哈哈！！
marisahappy 这次不吃那个啦！
marisa 本小姐有点饿了，随便给我弄点地上的料理就好。
reisenem ………………
reisenem 真是的…………这个时候|哪里还有人给您做饭啊…………
tewi 铃仙————！快点啊————！
reisen 来了来了！！''');route(22,3,3,17);sync()
talk('''reisen …………魔理沙小姐！
marisa 嗯？
reisenhappy 稍微等我一下哦！等一下我亲自给您做吧！
marisahappy 哦哦！那就拜托你啦！''');route(6,37,(42,0));route(22,4,4,4,4,4,4,4,(42,0));route(5,4,4,4,4,4,4,4,(42,0));sync();route(21,17);route(-1,18)
talk('''aliceem …………你还真是会使唤人呢。
marisahappy 嘛嘛，反正闲着也是闲着～
alicehappy …………呵呵。
iku 那么，八意小姐，关于刚才提到的证明…………
e0 ………………
kaguyahappy 噗。''');wait(22);cmd(242,2);cmd(223,a[3].attrs['@parameters'][0],24);wait(28)
cmd(235,1);cmd(122,18,18,0,0,100);cmd(123,'A',0);cmd(121,9,9,1);route(-1,38,(29,4),19);sync();cmd(223,a[62].attrs['@parameters'][0],18);wait(21);cmd(0)
# Reuse the two autoruns and the existing self-switch A page.
for page,commands in zip(events[4].attrs['@pages'],[first,second]):
 page.attrs['@list']=commands
 for i,c in enumerate(commands):
  code=c.attrs['@code'];args=c.attrs['@parameters']
  if code in (101,401):
   text=args[0].decode().replace('优华昙院','优昙华院').replace('[p[1]',r'\p[1]').replace('他们回到了他们该回到的地方','她们回到了她们该回到的地方').rstrip()
   args[0]=text.encode()
   if code==101:
    for face in re.findall(r'\\r\[(.*?)\]',text):assert Path('Graphics/Faces/'+face+'.png').exists(),face
  if code==401:assert commands[i-1].attrs['@code'] in (101,401)
  if code==209:
   for offset,m in enumerate(args[1].attrs['@list'][:-1],1):assert plain(commands[i+offset].attrs['@parameters'][0])==plain(m)
  if code in (241,245,250):
   name=plain(args[0].attrs['@name']);folder={241:'BGM',245:'BGS',250:'SE'}[code];assert list(Path('Audio',folder).glob(name+'.*')),name
  if code==0:assert i==len(commands)-1
body=events[6].attrs['@pages'][0].attrs
body['@graphic'].attrs.update({'@character_name':b'reisen2_actions16_down','@direction':4,'@pattern':3})
body['@direction_fix']=True
for j in (1,3,5,6,21,22,23):
 blank=copy.deepcopy(events[2].attrs['@pages'][1]);blank.attrs['@condition'].attrs['@variable_value']=100
 blank.attrs['@through']=True;blank.attrs['@trigger']=0
 assert blank.attrs['@condition'].attrs['@variable_id']==18 and blank.attrs['@condition'].attrs['@variable_valid'] and len(blank.attrs['@list'])==1
 events[j].attrs['@pages'].append(blank)
raw=dump(scene)
assert dump(Reader(raw).read())==raw
stage=Path('tmp/scene250_verified.rxdata');stage.write_bytes(raw)
print('input',hashlib.sha256(original).hexdigest(),'stage',hashlib.sha256(raw).hexdigest())
print('Messages',sum(c.attrs['@code']==101 for c in first+second))
