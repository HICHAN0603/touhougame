eval(File.read("tmp/check250.rb").split("before,after=")[0])
class Table
 def _dump(d);@raw;end
end
path='Data/Map147.rxdata'
raw=File.binread(path)
def list(map);map.v('events')[4].v('pages')[0].v('list');end
map=Marshal.load(raw)
a=list(map)
idx=a.each_index.select{|i|a[i].v('code')==101}
raise unless idx.size==67 && idx[66]==269 && a.size==304
def copy(x);Marshal.load(Marshal.dump(x));end
h={}
idx.each_with_index{|j,i|h[i]=a[j].v('parameters')[0].dup.force_encoding('UTF-8')}
h[49]=h[49].sub('[1]','[3]')
h[61]=h[61].sub('[1]','[3]')
h[80]=h[36].sub('alicesup','aliceanger')
changes={}
def parse(s,h,a)
 s.lines.flat_map do |line|
  num,body=line.strip.split(' ',2)
  lines=[h.fetch(num.to_i)]+body.split('|')
  raise line if lines.size>4
  lines.each_with_index.map do |txt,i|
   c=copy(a[i==0 ? 28 : 29])
   c.v('parameters')[0]=txt.b
   c
  end
 end
end
def block(a,j)
 k=j+1;k+=1 while a[k].v('code')==401
 a[j...k]
end
def edit(a,idx,h,changes,n,s,how=:replace)
 old=block(a,idx[n])
 add=parse(s,h,a)
 changes[idx[n]]=[old.size,case how
 when :before then add+old
 when :after then old+add
 else add end]
end
change=lambda{|n,s,how=:replace|edit(a,idx,h,changes,n,s,how)}
change.call(4,<<'TXT')
4 幸亏这家伙是个半吊子，不然…………\!|听说在冥界死掉的话就要成佛了呢。
TXT
change.call(5,<<'TXT')
5 说不定那两把剑下去，|连灵魂都不给你剩下了哦？
TXT
change.call(6,<<'TXT')
6 不过话说回来，后面该不会还有和她对峙，|然后不得不表明自己真实身份的剧情吧？
6 …………算了，估计系统太复杂也懒得做。
TXT
change.call(17,<<'TXT')
17 …………真不愧是半吊子园丁呢。\!|换成其他人我们几个早就完蛋了吧。
TXT
change.call(34,<<'TXT',:after)
4 …………我说帕秋莉。
4 你是怎么做到指着露娜萨，说着梅露兰的担当，|最后叫出莉莉卡的名字来的？
TXT
change.call(36,<<'TXT')
4 …………这三个连发色都不一样啊。
29 啊呀，看来总算有一位认识我们的了呢～
36 话说回来，现在冥界已经请得起|普莉兹姆利巴乐团来看门儿了么？
4 比红魔馆气派多了呢。
34 ……………………
TXT
change.call(41,<<'TXT')
66 诹访新国立馆的那场？
29 诶？你也有买票吗？
4 怎么可能…………\!|不过有件事我倒是一直挺好奇的。
66 你们巡演的内场票和山顶票好像是一个价来着？
33 啊…………这个是公司那边决定的啦。
66 而且还得先花钱开通FB的年度会员，|才有资格抽选内场前十排的座位对吧？
45 ………………
66 上次不是有个倒霉蛋买了二百多张专辑，|最后给抽到了最后一排么？
66 我还特地去看了她上次去那边看演出时|拍的照片呢。
9 看得清吗？
66 相当清楚哦。\!|连对面神奈市内的建筑物都看得见呢。
32 你倒是往舞台上看啊！！
TXT
change.call(47,<<'TXT',:after)
36 ………………诶？
36 原来那个是真的啊？！
80 我就说怎么可能一晚上涨了七万多个粉丝！|当时还有一大堆人跟我说是西行寺家|转发了你们的新专辑带来的自然流量！
33 …………姐姐，我好像知道她是谁了。
32 啊！难道是上次在我们新曲下面|把每一处走音的时间都标出来的那个？！
4 …………顺便一提第二分三十六秒那里|我后来又听了几遍，应该是伴奏的问题。
32 果然是你啊！！！
10 …………爱丽丝。
66 怎么了？
9 你是不是特别喜欢她们啊？
80 哈啊————？！
28 呜哇！干、干什么啊！
80 你还不如说我特别喜欢你呢！
10 ……………………
34 ……………………
14 ……………………
36 …………所以说为什么你们三个|突然都不说话了啊？！
33 奇怪…………我记得上次已经用|官方账号把你拉黑了来着？
66 你们三个又没拉黑我。
29 …………莉莉卡，记得提醒我一下。
4 ……………………
TXT
change.call(49,<<'TXT')
49 啊？是吗？\!|现在已经去了。
TXT
change.call(61,<<'TXT')
61 你说的确实有道理…………
61 如果你能把我们的名字和乐器一一对应，|我们就给你打个九八折。
66 露娜萨·普莉兹姆利巴，|小提琴手，队长，团内大姐。
66 梅露兰·普莉兹姆利巴，|小号手，主舞，综艺担当。
66 莉莉卡·普莉兹姆利巴，|键盘手，忙内，门面。
55 ……………………
66 需要我把出道日期、历代专辑首周销量|还有你们三个的个人应援色也报一遍吗？
10 …………果然还是很喜欢吧。
80 都说了不是啊！！
58 嗯嗯，那么一共是九百八十万元～|谢谢惠顾！
TXT
change.call(66,<<'TXT')
4 ……………………
9 爱丽丝？走了哦？
36 啊…………！！
14 怎、怎么了？！
36 刚才莉莉卡承认刷粉的那段|忘记录下来了…………！！
10 …………………………
34 …………………………
4 …………赶快接着走吧。
TXT
changes.keys.sort.reverse_each{|j|len,cmd=changes[j];a[j,len]=cmd}
def verify(data,raw)
 m=Marshal.load(data); orig=Marshal.load(raw)
 l=list(m);o=list(orig)
 nontext=lambda{|arr|arr.reject{|c|[101,401].include?(c.v('code'))}}
 raise 'stage' unless Marshal.dump(nontext.call(l))==Marshal.dump(nontext.call(o))
 msgs=l.select{|c|c.v('code')==101}.size
 text=l.select{|c|c.v('code')==401}.map{|c|c.v('parameters')[0].dup.force_encoding('UTF-8')}.join
 raise unless text.valid_encoding? && %w[门面 综艺担当 拉黑 忘记录下来了 九百八十万元].all?{|s|text.include?(s)} && !text.include?('草根没有派对')
 raise unless l.last.v('code')==0
 l.each_with_index{|c,j| next unless c.v('code')==101
  raise unless (2..4).include?(block(l,j).size)
  head=c.v('parameters')[0].dup.force_encoding('UTF-8')
  raise head if head.include?('梅露兰') && !head.start_with?('\\p[3]')
 }
 l.replace(o)
 raise 'other changes' unless Marshal.dump(m)==Marshal.dump(orig)
 p [msgs,text.size]
end
out=Marshal.dump(map)
verify(out,raw)
dir='outputs/entrance147-'+Time.now.strftime('%Y%m%d-%H%M%S')
Dir.mkdir(dir)
File.binwrite(dir+'/Map147.rxdata',raw)
tmp=dir+'/new.rxdata'
File.binwrite(tmp,out)
raise unless File.binread(path)==raw
File.rename(tmp,path)
verify(File.binread(path),raw)
puts dir
