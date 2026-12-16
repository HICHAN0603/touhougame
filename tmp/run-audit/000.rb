###补丁制作 2012 06 17

### 使用方法：
### 在Patch_source/Graphics目录下按原游戏目录结构放入要修改的图片
### 在Patch_source/Data目录下按原游戏目录结构放入要修改的数据库文件(除脚本)
### 在Patch_source/Scripts目录下按原游戏目录结构放入要修改的外部脚本文件
### 在Patch_source/DataScripts目录下按原游戏目录结构放入要修改的系统脚本(需要保存为和外部脚本一样的文本文件,也可以保存为RXDATA导出数组)
### 然后在游戏中运行Patch.make(补丁编号),即可在Patch目录下生成补丁,编号必须为数字

### 生成后的补丁按生成时样子放在Patch目录中即可生效
### 多个补丁存在时，如果补丁间有重复内容，大编号的补丁会覆盖小编号补丁

##初始化全局对象
$patch_graphics={}
$patch_data={}
$patch_scripts={}
$patch_datascripts={}

#==============================================================================
# ■ Dir
#------------------------------------------------------------------------------
# 
#==============================================================================
class Dir
  #--------------------------------------------------------------------------
  # ● 取得目录下文件名列表
  #--------------------------------------------------------------------------  
  def self.traversal(root)
    return [] if !FileTest.exist?(root)
    list = Dir.entries(root)
    paths=[]
    for i in 2...list.size
      filepath=root+"/"+list[i]
      if FileTest.directory?(filepath)
        paths+=traversal(filepath)
      else
        paths.push(filepath)
      end
    end
    return paths
  end
end

###生成补丁对象

#==============================================================================
# ■ Patch
#------------------------------------------------------------------------------
#==============================================================================
module Patch
  #--------------------------------------------------------------------------
  # ● 生成补丁文件
  #   把放在src目录下的文件打包为补丁存入dest目录
  #   order表示这个补丁的编号，编号大的补丁使用时会覆盖编号小的补丁的效果
  #   编号从0开始
  #--------------------------------------------------------------------------  
  def self.make(order,src="Patch_source",dest="Patch")
    #调用API
    copy = Win32API.new('kernel32',"CopyFileA",'p,p,l','')
    
    #创建补丁目录
    Dir.mkdir("#{dest}") unless FileTest.directory?("#{dest}")
    Dir.mkdir("#{dest}/#{order}")unless FileTest.directory?("#{dest}/#{order}")
    
    ###读入文件列表
    #图片文件，忽略后缀，不能有文件名重复的
    array_patch_graphics=Dir.traversal(src+"/Graphics")
    #普通数据，包括地图与数据库等
    array_patch_data=Dir.traversal(src+"/Data")
    #外部脚本，在调用时运行，后缀为ruby
    array_patch_scripts=Dir.traversal(src+"/Scripts")
    #系统脚本，会在Main前被运行，后缀为ruby
    array_patch_datascripts=Dir.traversal(src+"/Datascripts")
    
    ###生成文件名与文件对应列表并打包文件
    patch_graphics={}
    patch_data={}
    patch_scripts={}
    patch_datascripts={}
    for i in 0...array_patch_graphics.size
      filename = array_patch_graphics[i]
      path="#{dest}/#{order}/M#{i}.mpq"
      if File.extname(filename)==".swf"
        patch_graphics[filename.gsub(/^#{src}\//) {""}]=path
        copy.call(filename, path,0) 
      else
        filename = filename.gsub!(/\..*?$/) {""}
        patch_graphics[filename.gsub(/^#{src}\//) {""}]=path
        save_data(Bitmap.new(filename),path)
      end
    end
    save_data(patch_graphics,"#{dest}/#{order}/M.mpq")
    
    for i in 0...array_patch_data.size
      filename = array_patch_data[i]
      path="#{dest}/#{order}/S#{i}.mpq"
      patch_data[filename.gsub(/^#{src}\//) {""}]=path
      copy.call(filename, path,0) 
    end
    save_data(patch_data,"#{dest}/#{order}/S.mpq")
    
    for i in 0...array_patch_scripts.size
      filename = array_patch_scripts[i]
      file = File.open(filename)
      patch_scripts[filename.gsub(/^#{src}\//) {""}]=file.read
      file.close
    end
    save_data(patch_scripts,"#{dest}/#{order}/H.mpq")
    
    for i in 0...array_patch_datascripts.size
      filename = array_patch_datascripts[i]
      file = File.open(filename)
      patch_datascripts[filename.gsub(/^#{src}\//) {""}]=file.read
      file.close
    end 
    save_data(patch_datascripts,"#{dest}/#{order}/Y.mpq")
  end
  
  #--------------------------------------------------------------------------
  # ● 读取补丁文件并注入到全局变量
  #--------------------------------------------------------------------------  
  def self.load(dest="Patch")
    return unless FileTest.directory?("#{dest}")
    subdirs = Dir.entries(dest)
    orders = []
    for i in 2...subdirs.size
      order = subdirs[i]
      next unless FileTest.directory?(dest+"/"+order.to_s)
      orders.push(order.to_i)
    end
    orders.sort!
    for order in orders
      patch_graphics=load_data("#{dest}/#{order}/M.mpq")
      patch_graphics.each {|k,v| $patch_graphics[k]=v}
      
      patch_data=load_data("#{dest}/#{order}/S.mpq")
      patch_data.each {|k,v| $patch_data[k]=v}

      patch_scripts=load_data("#{dest}/#{order}/H.mpq")
      patch_scripts.each {|k,v| $patch_scripts[k]=v}

      patch_datascripts=load_data("#{dest}/#{order}/Y.mpq") 
      patch_datascripts.each {|k,v| $patch_datascripts[k]=v}
    end
  end
  #脚本 -> txt
  def self.write_script(text, id = nil, filename = nil, dest = "Patch_source")
    Dir.mkdir(dest) unless FileTest.directory?(dest)
    path = dest + "/" + "Datascripts/"
    type = ".txt"
    #过滤名字
    #sy = ['/','[','\\','\/',':','*','?','"','<','>','|',']',' ','-']
    #filename.gsub!(/./) {|s| (sy.include?(s) ? "" : s)} #gsub!(/★[\\\/:*?"<>\\|]+（）()-/,"")
    #filename = id.to_s+"_"+filename if !id.nil?
    #filename = path + filename + type
    if id.nil?
      id = ""
    end
    if filename.nil?
      filename = "Script_"
    end
    filename = path + filename + id.to_s + type
    @f = File.open(filename,File::CREAT|File::APPEND|File::WRONLY)#File::APPEND
    @f.write(text)
    @f.close
  end
  
  def self.rxdata_to_txt(file_name = "Scripts")
    src = "Patch_source/#{file_name}.rxdata"
    @scripts = load_data(src)
    for subscript in 0...@scripts.size
      begin
        write_script(Zlib::Inflate.inflate(@scripts[subscript][2]),nil,"Patch" )
      rescue Exception => ex
        print "Exception:\n #{ex}"
      end
    end
  end
  
  def self.rxdata_to_txt_list(file_name = "Scripts")
    src = "Patch_source/#{file_name}.rxdata"
    @scripts = load_data(src)
    for subscript in 0...@scripts.size
      begin
        str = Zlib::Inflate.inflate(@scripts[subscript][2])
        write_script(str, subscript, "Patch_" )
      rescue Exception => ex
        print "Exception:\n #{ex}"
      end
    end
  end
  
  def self.run
    for subscript in 0...@scripts.size
      begin
        str = Zlib::Inflate.inflate(@scripts[subscript][2])
        eval(str)
      rescue Exception => ex
        print "Run Exception:\n #{ex}"
      end
    end
  end
  
  def self.make_patch(order, src="Patch_source", dest="Patch")
    begin
      rxdata_to_txt_list
      make(order, src, dest)
    rescue Exception => ex
      print "Run Exception:\n #{ex}"
    end
  end
end

module RPG
  module Cache
    @cache = {}
    def self.load_bitmap(folder_name, filename, hue = 0)
      path = folder_name + filename
      if not @cache.include?(path) or @cache[path].disposed?
        if filename != ""
          spath = (path.gsub(/\..*?$/) {""})
          patchpath=$patch_graphics[spath]
          if patchpath.nil?
            @cache[path] = Bitmap.new(path)
          else
            @cache[path] = load_data(patchpath)
          end
        else
          @cache[path] = Bitmap.new(32, 32)
        end
      end
      if hue == 0
        @cache[path]
      else
        key = [path, hue]
        if not @cache.include?(key) or @cache[key].disposed?
          @cache[key] = @cache[path].clone
          @cache[key].hue_change(hue)
        end
        @cache[key]
      end
    end
  end
end

#--------------------------------------------------------------------------
# ● 重定义数据读取方法
#--------------------------------------------------------------------------  
def load_datax(path)
  if !$patch_data.nil?
    patchpath=$patch_data[path]
    unless patchpath.nil?
      return load_data(patchpath)
    end
  end
  return load_data(path)
end

###载入补丁
Patch.load

##运行系统脚本
if $patch_datascripts.size >0
  sort_keys = $patch_datascripts.keys.sort {|a,b| a[/\d+/].to_i - b[/\d+/].to_i}
  for i in 3...sort_keys.size
    key = sort_keys[i]
    #eval(EasyConv.s2u($patch_datascripts[key].to_s))
    eval($patch_datascripts[key].to_s)
  end
  sort_keys = nil
  exit
end
#$patch_datascripts.each {|k,v| eval(EasyConv.s2u(v.to_s))}