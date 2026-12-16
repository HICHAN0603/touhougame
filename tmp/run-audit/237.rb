# Win32Tools by Fux2
# 欢迎访问rpg.blue获取更多RPG Maker资源
# 发布、转载时请保留此处文字

class String
  def address
    [self].pack("p").unpack("L").first
  end
  def byte_length
    ret = 0
    each_byte{ret+=1}
    ret
  end
end

module Fux2

  module Win32Tools
    
    WriteProcessMemoryR = Win32API.new('kernel32','WriteProcessMemory','lplll','i')
    WriteProcessMemoryW = Win32API.new('kernel32','WriteProcessMemory','llpll','i')
    GetModuleHandle = Win32API.new('kernel32','GetModuleHandle','p','l')
    VirtualProtect = Win32API.new('kernel32','VirtualProtect','lllp','l')
    GetProcAddress = Win32API.new('kernel32','GetProcAddress','lp','l')

    CallWindowProc = Win32API.new('user32','CallWindowProc','ppll','v')
    MoveWindow = Win32API.new('user32','MoveWindow','llllll','v')
    GetSystemMetrics = Win32API.new('user32','GetSystemMetrics','l','l')
    GetWindowRect = Win32API.new('user32','GetWindowRect','lp','v')
    GetWindowLong = Win32API.new('user32','GetWindowLong','ll','l')
    FindWindow = Win32API.new('user32','FindWindow','pp','l')
    AdjustWindowRectEx = Win32API.new('user32','AdjustWindowRectEx','plll','l')
    GetDC = Win32API.new('user32','GetDC','L','L')

    def self.readmem(buf,addr,len)
      WriteProcessMemoryR.call(-1,buf,addr,len,0)
    end
    
    def self.writemem(addr,buf,len)
      WriteProcessMemoryW.call(-1,addr,buf,len,0)
    end
    
    def self.nop(addr,len)
      buf = "\x90" * len
      writemem(addr,buf,len)
    end
    
    def self.read_ptr_value(addr,*stacks)
      rem = "\0"*4
      value = addr
      stacks.each do |offset|
        readmem(rem,value+offset,4)
        value = rem.unpack("L")[0]
      end
      return value
    end
    
    def self.get_proc_addr(module_name,proc_name)
      mod = GetModuleHandle.call(module_name)
      raise 'getprocaddress faild' if mod==0
      ret = GetProcAddress.call(mod,proc_name)
      raise 'getprocaddress faild' if ret==0
      ret
    end
    
    def self.unprotect(addr,len)
      VirtualProtect.call(addr,len,0x40,"\0"*4)
    end
    
    def self.init
      @@hModule = GetModuleHandle.call("RGSS103J.dll")
      raise 'wrong dll file' if @@hModule==0
      @@window_hWnd = read_ptr_value(module_handle+0x12B6C4,0,8)
      @@hook_contents = {}
    end
    
    def self.module_handle
      @@hModule
    end
    
    def self.window_hwnd
      @@window_hWnd
    end

    def self.callfunc(funcstr,args)
      CallWindowProc.call(funcstr,args,0,0)
    end
    
    def self.set_window_size(x,y,w,h)
      MoveWindow.call(@@window_hWnd,x,y,w,h,1)
    end
    
    def self.get_desktop_size
      [GetSystemMetrics.call(0),GetSystemMetrics.call(1)]
    end
    
    def self.get_window_hdc
      GetDC.call(window_hwnd)
    end

    def self.get_window_size
      rem = "\0"*16
      GetWindowRect.call(@@window_hWnd,rem)
      l,t,r,b = *rem.unpack("l*")
      ret = [l,t,r-l,b-t]
      return ret
    end
    
    def self.get_tray_size
      hwnd = FindWindow.call("Shell_TrayWnd","")
      rem = "\0"*16
      GetWindowRect.call(hwnd,rem)
      l,t,r,b = *rem.unpack("l*")
      ret = [l,t,r-l,b-t]
      return ret
    end
    
    def self.get_window_size_with_client(width,height)
      style = GetWindowLong.call(@@window_hWnd,-16)
      exStyle = GetWindowLong.call(@@window_hWnd,-20)
      rcClient = [0,0,width,height].pack("l*")
      AdjustWindowRectEx.call(rcClient, style, 0, exStyle)
      size = rcClient.unpack("l*")
      [size[2]-size[0],size[3]-size[1]]
    end

    def self.hook(name,addr,len,code,*args)
      if @@hook_contents[name]
        raise 'hooked function'
      else
        @@hook_contents[name] = Hooker.new(addr,0,len,code,*args)
        @@hook_contents[name].prepare
      end
    end
    
    def self.hook_head(name,addr,len,code,*args)
      if @@hook_contents[name]
        raise 'hooked function'
      else
        @@hook_contents[name] = Hooker.new(addr,1,len,code,*args)
        @@hook_contents[name].prepare
      end
    end
    
    def self.get_hooker(name)
      @@hook_contents[name]
    end
    
    init
    
    class Hooker
      
      JUMP_TYPE = [0xE8,0xE9]
      
      def initialize(addr,type,len,code,*vars)
        @addr = addr
        @count = len
        @type = type
        @code = code
        @vars = vars
        @ptrs = "\x0"
        @rem = "\x0"*@count
        @hook_code = "\x0"*@count
        @asm_code = "\x0"
        @is_turn_on = false
      end
      
      def calc_asm_code
        asm_code = []
        @ptrs = @vars.pack("L*")
        ptr_vars = @ptrs.address
        @code.each do |byte|
          if byte<0
            addr = ptr_vars+(byte.abs-1)*4
            asm_code.push(*[addr].pack("L").unpack("C*"))
          elsif byte>=1000
            index = byte/1000-1
            asm_code.push(*[@vars[index]].pack("L").unpack("C*"))
          else
            asm_code << byte
          end
        end
        @asm_code = asm_code.pack("C*")
      end
      
      def prepare
        Win32Tools.readmem(@rem,@addr,@count)
        calc_asm_code
        addr_code = @asm_code.address
        hook_code = [JUMP_TYPE[@type],addr_code-@addr-5]+[0x90]*(@count-5)
        @hook_code = hook_code.pack("CLC*")
        Win32Tools.unprotect(addr_code,@asm_code.byte_length)
      end
      
      def turn_on
        return if @is_turn_on
        Win32Tools.writemem(@addr,@hook_code,@count)
        @is_turn_on = true
      end

      def turn_off
        return unless @is_turn_on
        Win32Tools.writemem(@addr,@rem,@count)
        @is_turn_on = false
      end
      
      def get_var(index)
        ret = "\0"*4
        Win32Tools.readmem(ret,@ptrs.address+index*4,4)
        ret.unpack("L").first
      end
      
      def get_var_addr(index)
        @ptrs.address+index*4
      end

    end

  end
  
  module RGSS3Runtime
    ADDR_EVAL = Win32Tools.module_handle + 0x3C10
  end
  
end