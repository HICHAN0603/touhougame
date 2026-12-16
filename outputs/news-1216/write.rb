require 'zlib'
require 'fileutils'
eval(File.read("tmp/check250.rb").split("before,after=")[0])
module RPG;class Item;end; class CommonEvent;end;end
dir="outputs/news-1216/"
paths=['Data/Scripts.rxdata','Data/Items.rxdata','Scripts/Scene_MaruNews.rb']
orig=paths.map{|p| File.binread(p)}
scripts,items=orig.take(2).map{|str|Marshal.load(str)}
ce=Marshal.load(File.binread('Data/CommonEvents.rxdata'))
row=scripts.find{|r|r[1]=='Scene_MaruNews'}
src=Zlib::Inflate.inflate(row[2]).force_encoding('UTF-8')
parts=File.read(dir+'issues.txt',encoding:'bom|utf-8').gsub("\r","")
def change(s,parts,offline)
  sep=s[/\r*\n/]
  a=s.index('    # 第二号')
  b=offline ? s.index('    # 第六号') : s.index('}',s.index('    # 第三号'))
  raise unless a && b
  s=s[0...a]+parts.strip.sub(/\A/,'    ').gsub("\n",sep)+sep+(offline ? '' : '  ')+s[b..]
  s=s.sub(/下面的六期正文[^\n\r]+/,'第三号由第二章结局开关决定版本。')
  raise unless s.include?('    issue = NEWS[issue_id]')
  s.sub('    issue = NEWS[issue_id]',<<~'CODE'.lines.map{|l|'    '+l.chomp}.join(sep))
    # 第二章坏结局优先，兼容同时保留过渡开关的存档。
    key = issue_id
    if issue_id == 3 && $game_switches && ($game_switches[142] || $game_switches[144])
      key = :third_war
    end
    issue = NEWS[key]
CODE
end
newsrc=change(src,parts,false)
offline=change(orig[2].dup.force_encoding('UTF-8'),parts,true)
row[2]=Zlib::Deflate.deflate(newsrc)
(143..145).each do |i|
 raise unless items[i].v('name').empty? && items[i].v('common_event_id')==0
 items[i]=Marshal.load(Marshal.dump(items[142]))
 items[i].instance_variable_set(:@id,i)
 items[i].instance_variable_set(:@common_event_id,i+52)
 items[i].instance_variable_set(:@name,("文々。新闻·第百二十"+['','一','二'][i-143]+"季").b)
end
out=[Marshal.dump(scripts),Marshal.dump(items),offline.b]
module Input;L=1;R=2;B=3;end
def test(src)
 RubyVM::InstructionSequence.compile(src)
 env=Module.new
 env.module_eval(src)
 scene=env.const_get(:Scene_MaruNews)
 scene.class_eval{define_method(:initialize){|id,issue| $result=issue};define_method(:main){}}
 reader=env.const_get(:MaruNewsReader)
 [[141],[142],[143],[144],[141,142],[]].each do |flags|
  $game_switches=flags.to_h{|id|[id,true]}
  (1..5).each do |i|
   raise unless reader.read(i)
   articles=$result[:articles]
   war=i==3 && !(flags & [142,144]).empty?
   raise if i!=1 && articles.size!=(war ? 3 : 4)
   next if i==1
   raise unless articles.all?{|a|a[:reserve_photo] && a[:body].size>260}
   raise unless articles.first[:title].include?('战事持续')==war
  end
 end
 reader::NEWS
end
def verify(out,orig,ce)
 scripts,items=out.take(2).map{|s|Marshal.load(s)}
 [scripts,items].each_with_index do |arr,j|
  before=Marshal.load(orig[j])
  dif=arr.each_index.select{|k|Marshal.dump(arr[k])!=Marshal.dump(before[k])}
  raise dif.inspect unless dif==(j==0 ? [scripts.index{|r|r[1]=='Scene_MaruNews'}] : [143,144,145])
 end
 (141..145).each do |i|
  o=items[i]
  raise unless o.v('id')==i && !o.v('consumable') && ce[o.v('common_event_id')].v('list')[0].v('parameters')[0]=="MaruNews(#{i-140})"
 end
 live=test(Zlib::Inflate.inflate(scripts.find{|r|r[1]=='Scene_MaruNews'}[2]).force_encoding('UTF-8'))
 other=test(out[2].dup.force_encoding('UTF-8'))
 [2,3,:third_war,4,5].each do |id|
  raise unless live[id]==other[id]
  p [id,live[id][:articles].map{|a|a[:body].gsub(/\s/,'').size}.sum]
 end
end
verify(out,orig,ce)
backup=dir+Time.now.strftime('%H%M%S')
Dir.mkdir(backup)
paths.each_with_index{|p,i|File.binwrite(backup+'/'+File.basename(p),orig[i]);File.binwrite(dir+File.basename(p),out[i])}
raise unless paths.map{|p|File.binread(p)}==orig
paths.reverse_each{|p|File.rename(dir+File.basename(p),p)}
verify(paths.map{|p|File.binread(p)},orig,ce)
puts backup
