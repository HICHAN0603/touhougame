module Graphics
  module_function
  FPS_DLL = Win32API.new('kernel32','GetModuleHandleA','p','l').call('RGSS103J')
  FPS_WPMPL = Win32API.new('kernel32','WriteProcessMemory','lplll','l')
  FPS_WPMLP = Win32API.new('kernel32','WriteProcessMemory','llpll','l')
  temp = "\0" * 4
  FPS_WPMPL.call(-1, temp, FPS_DLL + 0x12B6C4, 4, 0)
  FPS_FPS = temp.unpack("l")[0] + 0x124
  def fps_unlimit(bool = true)
    if bool
      FPS_WPMLP.call(-1,FPS_DLL+0x1552B,"\xEB",1,0)
    else
      FPS_WPMLP.call(-1,FPS_DLL+0x1552B,"\x74",1,0)
    end
  end
  def fps_render_always(bool = true)
    if bool
      FPS_WPMLP.call(-1,FPS_DLL+0x2AE4,"\xEB",1,0)
    else
      FPS_WPMLP.call(-1,FPS_DLL+0x2AE4,"\x7D",1,0)
    end
  end
  def fps
    f = "\0" * 4
    FPS_WPMPL.call(-1, f, FPS_FPS, 4, 0)
    (f.unpack("l")[0] + 500) / 1000
  end
end
