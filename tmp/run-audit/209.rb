#FPS
    if $DEBUG == true
       Graphics.frame_rate = $测试加速
    else
       Graphics.frame_rate = $戰鬥加速
    end

#RGSS
RGSS103J=Win32API.new('kernel32','LoadLibrary','p','l').call('RGSS103J')
WriteProcessMemory=Win32API.new('kernel32','WriteProcessMemory','llpll','l')

#防脚本已被备份
WriteProcessMemory.call(-1,RGSS103J+0x94D8,"\0",1,0)

#防F12
WriteProcessMemory.call(-1,RGSS103J+0x278B,"\xEB",1,0)