#==============================================================================
# 本脚本来自www.66RPG.com，使用和转载请保留此信息
#============================================================================== 

#============================================================================
# ■ Keyboard Script
#----------------------------------------------------------------------------
# 　By: Cybersam
#   Date: 25/05/05
#   Version 4
#============================================================================
# 66对此脚本使用方法的说明(可能不是很准确，反正大体能用)：
#
# ★、Kboard.keyboard(键位)  返回是否按下这个键的判断。
#     比如条件分歧：Kboard.keyboard($R_Key_H)
#                   则当按下键盘H键的时候条件分歧成立
#
# ★、Kboard.keyb(键位) == 1 当连续按住某键返回真，否则为false
#     比如条件分歧：Kboard.keyb($R_Key_U) == 1
#                   则当持续按下键盘U的时候条件分歧成立
#
# ★、Kboard.key(键位,1) 似乎可以做开关用。按下一次变为true，再按变false
#============================================================================

module Kboard
  #==========================================================================
  # 以下是全键盘按键列表
  #--------------------------------------------------------------------------
  $Rmouse_BUTTON_L = 0x01        # left mouse button
  $Rmouse_BUTTON_R = 0x02        # right mouse button
  $Rmouse_BUTTON_M = 0x04        # middle mouse button
  $Rmouse_BUTTON_4 = 0x05        # 4th mouse button 
  $Rmouse_BUTTON_5 = 0x06        # 5th mouse button
  #--------------------------------------------------------------------------
  $R_Key_BACK      = 0x08        # BACKSPACE key
  $R_Key_TAB       = 0x09        # TAB key
  $R_Key_RETURN    = 0x0D        # ENTER key
  $R_Key_SHIFT     = 0x10        # SHIFT key
  $R_Key_CTLR      = 0x11        # CTLR key
  $R_Key_ALT       = 0x12        # ALT key
  $R_Key_PAUSE     = 0x13        # PAUSE key
  $R_Key_CAPITAL   = 0x14        # CAPS LOCK key
  $R_Key_ESCAPE    = 0x1B        # ESC key
  $R_Key_SPACE     = 0x20        # SPACEBAR
  $R_Key_PRIOR     = 0x21        # PAGE UP key
  $R_Key_NEXT      = 0x22        # PAGE DOWN key
  $R_Key_END       = 0x23        # END key
  $R_Key_HOME      = 0x24        # HOME key
  $R_Key_LEFT      = 0x25        # LEFT ARROW key
  $R_Key_UP        = 0x26        # UP ARROW key
  $R_Key_RIGHT     = 0x27        # RIGHT ARROW key
  $R_Key_DOWN      = 0x28        # DOWN ARROW key
  $R_Key_SELECT    = 0x29        # SELECT key
  $R_Key_PRINT     = 0x2A        # PRINT key
  $R_Key_SNAPSHOT  = 0x2C        # PRINT SCREEN key
  $R_Key_INSERT    = 0x2D        # INS key
  $R_Key_DELETE    = 0x2E        # DEL key
  #--------------------------------------------------------------------------
  $R_Key_0         = 0x30        # 0 key
  $R_Key_1         = 0x31        # 1 key
  $R_Key_2         = 0x32        # 2 key
  $R_Key_3         = 0x33        # 3 key
  $R_Key_4         = 0x34        # 4 key
  $R_Key_5         = 0x35        # 5 key
  $R_Key_6         = 0x36        # 6 key
  $R_Key_7         = 0x37        # 7 key
  $R_Key_8         = 0x38        # 8 key
  $R_Key_9         = 0x39        # 9 key
  #--------------------------------------------------------------------------
  $R_Key_A         = 0x41        # A key
  $R_Key_B         = 0x42        # B key
  $R_Key_C         = 0x43        # C key
  $R_Key_D         = 0x44        # D key
  $R_Key_E         = 0x45        # E key
  $R_Key_F         = 0x46        # F key
  $R_Key_G         = 0x47        # G key
  $R_Key_H         = 0x48        # H key
  $R_Key_I         = 0x49        # I key
  $R_Key_J         = 0x4A        # J key
  $R_Key_K         = 0x4B        # K key
  $R_Key_L         = 0x4C        # L key
  $R_Key_M         = 0x4D        # M key
  $R_Key_N         = 0x4E        # N key
  $R_Key_O         = 0x4F        # O key
  $R_Key_P         = 0x50        # P key
  $R_Key_Q         = 0x51        # Q key
  $R_Key_R         = 0x52        # R key
  $R_Key_S         = 0x53        # S key
  $R_Key_T         = 0x54        # T key
  $R_Key_U         = 0x55        # U key
  $R_Key_V         = 0x56        # V key
  $R_Key_W         = 0x57        # W key
  $R_Key_X         = 0x58        # X key
  $R_Key_Y         = 0x59        # Y key
  $R_Key_Z         = 0x5A        # Z key
  #--------------------------------------------------------------------------
  $R_Key_LWIN      = 0x5B        # Left Windows key (Microsoft Natural keyboard) 
  $R_Key_RWIN      = 0x5C        # Right Windows key (Natural keyboard)
  $R_Key_APPS      = 0x5D        # Applications key (Natural keyboard)
  #--------------------------------------------------------------------------
  $R_Key_NUMPAD0   = 0x60        # Numeric keypad 0 key
  $R_Key_NUMPAD1   = 0x61        # Numeric keypad 1 key
  $R_Key_NUMPAD2   = 0x62        # Numeric keypad 2 key
  $R_Key_NUMPAD3   = 0x63        # Numeric keypad 3 key
  $R_Key_NUMPAD4   = 0x64        # Numeric keypad 4 key
  $R_Key_NUMPAD5   = 0x65        # Numeric keypad 5 key
  $R_Key_NUMPAD6   = 0x66        # Numeric keypad 6 key
  $R_Key_NUMPAD7   = 0x67        # Numeric keypad 7 key
  $R_Key_NUMPAD8   = 0x68        # Numeric keypad 8 key
  $R_Key_NUMPAD9  = 0x69        # Numeric keypad 9 key
  $R_Key_MULTIPLY  = 0x6A        # Multiply key (*)
  $R_Key_ADD       = 0x6B        # Add key (+)
  $R_Key_SEPARATOR = 0x6C        # Separator key
  $R_Key_SUBTRACT  = 0x6D        # Subtract key (-)
  $R_Key_DECIMAL   = 0x6E        # Decimal key
  $R_Key_DIVIDE    = 0x6F        # Divide key (/)
  #--------------------------------------------------------------------------
  $R_Key_F1        = 0x70        # F1 key
  $R_Key_F2        = 0x71        # F2 key
  $R_Key_F3        = 0x72        # F3 key
  $R_Key_F4        = 0x73        # F4 key
  $R_Key_F5        = 0x74        # F5 key
  $R_Key_F6        = 0x75        # F6 key
  $R_Key_F7        = 0x76        # F7 key
  $R_Key_F8        = 0x77        # F8 key
  $R_Key_F9        = 0x78        # F9 key
  $R_Key_F10       = 0x79        # F10 key
  $R_Key_F11       = 0x7A        # F11 key
  $R_Key_F12       = 0x7B        # F12 key
  #--------------------------------------------------------------------------
  $R_Key_NUMLOCK   = 0x90        # NUM LOCK key
  $R_Key_SCROLL    = 0x91        # SCROLL LOCK key
  #--------------------------------------------------------------------------
  $R_Key_LSHIFT    = 0xA0        # Left SHIFT key
  $R_Key_RSHIFT    = 0xA1        # Right SHIFT key
  $R_Key_LCONTROL  = 0xA2        # Left CONTROL key
  $R_Key_RCONTROL  = 0xA3        # Right CONTROL key
  $R_Key_L_ALT    = 0xA4        # Left ALT key
  $R_Key_R_ALT    = 0xA5        # Right ALT key
  #--------------------------------------------------------------------------
  $R_Key_SEP      = 0xBC        # , key
  $R_Key_DASH      = 0xBD        # - key
  $R_Key_DOTT      = 0xBE        # . Key
  #--------------------------------------------------------------------------
  GetKeyState = Win32API.new("user32","GetAsyncKeyState",['I'],'I')
  GetKeyboardState = Win32API.new("user32","GetKeyState",['I'],'I')
  GetSetKeyState = Win32API.new("user32","SetKeyboardState",['I'],'I')
  #--------------------------------------------------------------------------
  module_function
  #--------------------------------------------------------------------------
  def keyb(rkey)
     if GetKeyState.call(rkey) != 0
       return 1
     end
     return 0
  end
   #--------------------------------------------------------------------------
  def keyboard(rkey,flag = false)
    return GetKeyState.call(rkey) != 0 if flag
    GetKeyState.call(rkey) & 0x01 == 1  #
  end
  #--------------------------------------------------------------------------
  def key(rkey, key = 0)
    GetKeyboardState.call(rkey) & 0x01 == key #
  end
  
  def clear
    keyset=[
      $Rmouse_BUTTON_L,
      $Rmouse_BUTTON_R,
      $Rmouse_BUTTON_M,
      $Rmouse_BUTTON_4,
      $Rmouse_BUTTON_5,
      #--------------------------------------------------------------------------
      $R_Key_BACK,
      $R_Key_TAB,
      $R_Key_RETURN,
      $R_Key_SHIFT,
      $R_Key_CTLR,
      $R_Key_ALT,
      $R_Key_PAUSE,
      $R_Key_CAPITAL,
      $R_Key_ESCAPE,
      $R_Key_SPACE,
      $R_Key_PRIOR,
      $R_Key_NEXT,
      $R_Key_END,
      $R_Key_HOME,
      $R_Key_LEFT,
      $R_Key_UP,
      $R_Key_RIGHT,
      $R_Key_DOWN,
      $R_Key_SELECT,
      $R_Key_PRINT,
      $R_Key_SNAPSHOT,
      $R_Key_INSERT,
      $R_Key_DELETE,
      #--------------------------------------------------------------------------
      $R_Key_0,
      $R_Key_1,
      $R_Key_2,
      $R_Key_3,
      $R_Key_4,
      $R_Key_5,
      $R_Key_6,
      $R_Key_7,
      $R_Key_8,
      $R_Key_9,
      $R_Key_A,
      $R_Key_B,
      $R_Key_C,
      $R_Key_D,
      $R_Key_E,
      $R_Key_F,
      $R_Key_G,
      $R_Key_H,
      $R_Key_I,
      $R_Key_J,
      $R_Key_K,
      $R_Key_L,
      $R_Key_M,
      $R_Key_N,
      $R_Key_O,
      $R_Key_P,
      $R_Key_Q,
      $R_Key_R,
      $R_Key_S,
      $R_Key_T,
      $R_Key_U,
      $R_Key_V,
      $R_Key_W,
      $R_Key_X,
      $R_Key_Y,
      $R_Key_Z,
      #--------------------------------------------------------------------------
      $R_Key_LWIN,
      $R_Key_RWIN,
      $R_Key_APPS,
      #--------------------------------------------------------------------------
      $R_Key_NUMPAD0,
      $R_Key_NUMPAD1,
      $R_Key_NUMPAD2,
      $R_Key_NUMPAD3,
      $R_Key_NUMPAD4,
      $R_Key_NUMPAD5,
      $R_Key_NUMPAD6,
      $R_Key_NUMPAD7,
      $R_Key_NUMPAD8,
      $R_Key_NUMPAD9,
      $R_Key_MULTIPLY,
      $R_Key_ADD,
      $R_Key_SEPARATOR,
      $R_Key_SUBTRACT,
      $R_Key_DECIMAL,
      $R_Key_DIVIDE,
      #--------------------------------------------------------------------------
      $R_Key_F1,
      $R_Key_F2,
      $R_Key_F3,
      $R_Key_F4,
      $R_Key_F5,
      $R_Key_F6,
      $R_Key_F7,
      $R_Key_F8,
      $R_Key_F9,
      $R_Key_F10,
      $R_Key_F11,
      $R_Key_F12,
      #--------------------------------------------------------------------------
      $R_Key_NUMLOCK,
      $R_Key_SCROLL,
      #--------------------------------------------------------------------------
      $R_Key_LSHIFT,
      $R_Key_RSHIFT,
      $R_Key_LCONTROL,
      $R_Key_RCONTROL,
      $R_Key_L_ALT,
      $R_Key_R_ALT,
      #--------------------------------------------------------------------------
      $R_Key_SEP,
      $R_Key_DASH,
      $R_Key_DOTT]
      
    for k in keyset
      keyboard(k)
    end
    
  end
  
end

#==============================================================================
# 本脚本来自www.66RPG.com，使用和转载请保留此信息
#============================================================================== 