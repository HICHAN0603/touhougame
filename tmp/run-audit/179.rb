# 读取外部脚本
# 脚本储存在Scripts目录下，后缀为ruby
# 在任何地方使用load_script("文件名(不含后缀)")即可运行

def load_script(filename,parameters=[])
  #File.open("Scripts/"+filename+".ruby"){|f| eval(f.read)}
  ###补丁修正
  path = "Scripts/"+filename+".ruby"
  newscript=$patch_scripts[path]
  if newscript.nil?
    begin
      file = File.open(path)
    rescue
      return false
    end
    eval(EasyConv.s2u(file.read))
  else
    eval(EasyConv.s2u(newscript))
  end
  return true
end