module RPG
 class Map;end
 class Event
  class Page
   class Condition;end
   class Graphic;end
  end
 end
 class MoveRoute;end
 class MoveCommand;end
 class EventCommand;end
 class AudioFile;end
end
class Table
 def self._load(data);new.tap{|o|o.instance_variable_set(:@raw,data)};end
end
class Color<Table;end
class Tone<Table;end
class Object
 def v(x);instance_variable_get('@'+x);end
end
before,after=ARGV.map{|path|Marshal.load(File.binread(path))}
raise unless before.v('data').v('raw')==after.v('data').v('raw')
e=after.v('events'); old=before.v('events');raise unless old.keys==e.keys
def content(x)
 case x
 when Array then x.map{|v|content(v)}
 when Hash then x.transform_values{|v|content(v)}
 else x.instance_variables.empty? ? x : [x.class,x.instance_variables.to_h{|v|[v,content(x.instance_variable_get(v))]}]
 end
end
changed=e.keys.reject{|k|content(e[k])==content(old[k])}.sort
raise changed.inspect unless changed==[1,3,4,5,6,21,22,23]
all=[]
e[4].v('pages').each do |page|
 l=page.v('list');raise unless l.last.v('code')==0
 l.each_with_index do |c,i|
  a=c.v('parameters');code=c.v('code');all<<[code,a]
  if [101,401].include?(code)
   raise unless a[0].force_encoding('UTF-8').valid_encoding?
   raise a[0] if code==101 && a[0].include?('\\name') && l[i+1].v('code')!=401
  end
  if code==209
   moves=a[1].v('list');raise if a[1].v('repeat')||moves.last.v('code')!=0
   moves[0...-1].each_with_index{|m,j|raise unless l[i+j+1].v('code')==509 && Marshal.dump(m)==Marshal.dump(l[i+j+1].v('parameters')[0])}
  end
 end
end
raise unless all.select{|code,args|code==301}.map(&:last)==[[56,false,false]]
raise unless all.select{|code,args|code==122}.map{|code,args|args.last}==[90,95,96,97,100]
raise unless all.include?([123,['A',0]]) && all.include?([121,[37,37,1]]) && all.include?([121,[9,9,1]])
puts "Ruby Marshal OK, changed events #{changed}, #{all.length} commands"
