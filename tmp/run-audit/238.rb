# LargerWindow by Fux2
# 欢迎访问rpg.blue获取更多RPG Maker资源
# 发布、转载时请保留此处文字

module Fux2
  module GameResetController
    
    ADDR_UPDATE_PRESS = Win32Tools.module_handle + 0x278B

    def self.set_enable(flag)
      if flag
        Win32Tools.writemem(ADDR_UPDATE_PRESS,"\x7D",1)
      else
        Win32Tools.writemem(ADDR_UPDATE_PRESS,"\xEB",1)
      end
    end
  end
  
  module WindowManager
    
    ADDR_GRAPHICS_UPDATE = Win32Tools.module_handle + 0x15470
    ADDR_SWITCH_FULLSCREEN = Win32Tools.module_handle + 0x87720
    ADDR_FULLSCREEN_BACK = Win32Tools.module_handle + 0x30DC
    ADDR_WINDOW_STRUCT_BASE = Win32Tools.module_handle + 0x12B6C4

    ADDR_HOOK_GRAPHICS_UPDATE1 = Win32Tools.module_handle + 0x2AC2
    ADDR_HOOK_GRAPHICS_UPDATE2 = Win32Tools.module_handle + 0x2F0C
    ADDR_HOOK_GRAPHICS_UPDATE3 = Win32Tools.module_handle + 0x2F6A
    ADDR_HOOK_GAMEDRAW = Win32Tools.module_handle + 0x884DE
    ADDR_HOOK_FULLSCREEN = Win32Tools.module_handle + 0x30D7

    CODE_HOOK_GRAPHICS_UPDATE = [
      0x55,
      0x8B,0xEC,
      0x51,
      0xC6,0x05,-1,0x01,
      0xFF,0x75,0x0C,
      0xFF,0x75,0x08,
      0xFF,0x15,-2,
      0xC6,0x05,-1,0x00,
      0x8B,0xE5,
      0x5D,
      0xC2,0x08,0x00
    ]
    
    CODE_HOOK_GRAPHICS_UPDATE_DEC = [
      0x55,
      0x8B,0xEC,
      0x51,
      0xC6,0x05,1000,0x01,
      0xFF,0x75,0x0C,
      0xFF,0x75,0x08,
      0xFF,0x15,-2,
      0xC6,0x05,1000,0x00,
      0x8B,0xE5,
      0x5D,
      0xC2,0x08,0x00
    ]
    
    CODE_HOOK_GAMEDRAW = [
      0x55,
      0x8B,0xEC,
      0x80,0x3D,1000,0x00,
      0x74,0x37,
      0x8B,0x45,0x28,
      0x8B,0x4D,0x14,
      0x8B,0x55,0x24,
      0x50,
      0x8B,0x45,0x18,
      0x50,
      0x51,
      0x52,
      0x8B,0x55,0x20,
      0x52,
      0x8B,0x55,0x1C,
      0x52,
      0x8B,0x55,0x10,
      0x03,0xC0,
      0x50,
      0x03,0xC9,
      0x51,
      0x8B,0x4D,0x0C,
      0x8D,0x04,0x12,
      0x8B,0x55,0x08,
      0x50,
      0x51,
      0x52,
      0xFF,0x15,-3,
      0x5D,
      0xC2,0x24,0x00,
      0x5D,
      0xFF,0x25,-2
    ]

    CODE_HOOK_FULLSCREEN = [
      0x50,
      0x8B,0x44,0x24,0x04,
      0xA3,-1,
      0x58,
      0xFF,0x15,-2,
      0x60,
      0x68,3000,
      0xFF,0x15,-4,
      0x83,0xC4,0x04,
      0x61,
      0xFF,0x25,-5
    ]

    STR_FULLSCREEN_EVENT = 'Fux2::WindowManager.after_switch_fullscreen'
    
    DEFAULT_WIDTH = 640
    DEFAULT_HEIGHT = 480
    
    @@is_double = false
    @@screen_width_addr = 0
    
    def self.set_game_window_size(width,height)
      need_w,need_h = *Win32Tools.get_window_size_with_client(width,height)
      desktop_w,desktop_h = *Win32Tools.get_desktop_size
      if need_w<=desktop_w && need_h<=desktop_h
        new_x = (desktop_w-need_w)/2
        new_y = (desktop_h-need_h)/2
        Win32Tools.set_window_size(new_x,new_y,need_w,need_h)
        return true
      else
        return false
      end
    end

    def self.set_multiple(multiple,save=true)
      multiple = [[1,multiple].max,3].min
      if multiple==1
        set_game_window_size(DEFAULT_WIDTH,DEFAULT_HEIGHT)
        close_hooker
        @@is_double = false if save
      else
        tw = DEFAULT_WIDTH * multiple
        th = DEFAULT_HEIGHT * multiple
        if set_game_window_size(tw,th)
          Win32Tools.writemem(@@screen_width_addr,[tw].pack("L"),4)
          open_hooker
          @@is_double = true if save
        end
      end
      Graphics.update
    end
    
    def self.open_hooker
      return if is_fullscreen?
      Win32Tools.get_hooker('reUpdate1').turn_on
      Win32Tools.get_hooker('reUpdate2').turn_on
      Win32Tools.get_hooker('reUpdate3').turn_on
      Win32Tools.get_hooker('reDraw').turn_on
    end
    
    def self.close_hooker
      Win32Tools.get_hooker('reUpdate1').turn_off
      Win32Tools.get_hooker('reUpdate2').turn_off
      Win32Tools.get_hooker('reUpdate3').turn_off
      Win32Tools.get_hooker('reDraw').turn_off
    end
    
    def self.init
      @@screen_width_addr = Win32Tools.read_ptr_value(ADDR_WINDOW_STRUCT_BASE,0,0x134,0xB4,0x20)+0x4
      Win32Tools.hook('reUpdate1',ADDR_HOOK_GRAPHICS_UPDATE1,5,CODE_HOOK_GRAPHICS_UPDATE,1,ADDR_GRAPHICS_UPDATE)
      ptr_indraw_flag = Win32Tools.get_hooker('reUpdate1').get_var_addr(0)
      Win32Tools.hook('reUpdate2',ADDR_HOOK_GRAPHICS_UPDATE2,5,CODE_HOOK_GRAPHICS_UPDATE_DEC,ptr_indraw_flag,ADDR_GRAPHICS_UPDATE)
      Win32Tools.hook('reUpdate3',ADDR_HOOK_GRAPHICS_UPDATE3,5,CODE_HOOK_GRAPHICS_UPDATE_DEC,ptr_indraw_flag,ADDR_GRAPHICS_UPDATE)
      
      addr_bitblt = Win32Tools.get_proc_addr('gdi32','BitBlt')
      addr_sbitblt = Win32Tools.get_proc_addr('gdi32','StretchBlt')

      Win32Tools.hook('reDraw',ADDR_HOOK_GAMEDRAW,6,CODE_HOOK_GAMEDRAW,ptr_indraw_flag,addr_bitblt,addr_sbitblt)
      Win32Tools.hook_head('fullScreenSwitch',ADDR_HOOK_FULLSCREEN,5,CODE_HOOK_FULLSCREEN,0,ADDR_SWITCH_FULLSCREEN,STR_FULLSCREEN_EVENT.address,RGSS3Runtime::ADDR_EVAL,ADDR_FULLSCREEN_BACK)
      Win32Tools.get_hooker('fullScreenSwitch').turn_on
    end
    
    def self.after_switch_fullscreen
      muilt = (@@is_double && !is_fullscreen?) ? 2 : 1
      set_multiple(muilt,false)
    end

    def self.is_fullscreen?
      Win32Tools.get_hooker('fullScreenSwitch').get_var(0) == 1
    end
    
    def self.is_double?
      @@is_double
    end

    init
  end
  
end

class << Input
  alias _fux_ud update unless $@
  def update
    _fux_ud
    if trigger?(Input::F5)
      if Fux2::WindowManager.is_double?
        Fux2::WindowManager.set_multiple(1)
      else
        Fux2::WindowManager.set_multiple(2)
      end
    end
  end
end

Fux2::GameResetController.set_enable(false)