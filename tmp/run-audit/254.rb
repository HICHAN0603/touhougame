# 使用时请在原皮肤文件基础上另制作一份无箭头版本
# 储存为"原皮肤文件名_无箭头.png"并放到Windowskins目录下

# 请放在所有窗口相关脚本之后
#==============================================================================
# ■ BG_Sprite
#------------------------------------------------------------------------------
# 　场景背景类。
#==============================================================================
class BG_Sprite < Sprite
  attr_accessor :number
  #--------------------------------------------------------------------------
  # ● 初始化对像
  #     init_z :初始z坐标
  #     list : 载入背景图名字列表
  #--------------------------------------------------------------------------
  def initialize(list,viewport = nil)
    @bitmaps = []
    @list = list
    @number = 0
    for bitmap_name in @list
      bitmap = RPG::Cache.windowskin(bitmap_name)
      @bitmaps.push(bitmap)
    end
    super(viewport)
    self.z = 0
    update
  end
  #--------------------------------------------------------------------------
  # ● 更新
  #--------------------------------------------------------------------------
  def update
    self.bitmap = @bitmaps[@number]
    super
  end
  #--------------------------------------------------------------------------
  # ● 重设
  #--------------------------------------------------------------------------
  def reset
    for bitmap in @bitmaps
      bitmap.dispose
    end
    @bitmaps = []
    for bitmap_name in @list
      bitmap = RPG::Cache.windowskin(bitmap_name)
      @bitmaps.push(bitmap)
    end
    self.bitmap.dispose
    self.bitmap = @bitmaps[@number]
  end  
  #--------------------------------------------------------------------------
  # ● 卸载
  #--------------------------------------------------------------------------
  def dispose
    for bitmap in @bitmaps
      bitmap.dispose
    end
    super
  end
  #--------------------------------------------------------------------------
  # ● 属性
  #--------------------------------------------------------------------------
  def width
    return self.bitmap.width
  end  
  def height
    return self.bitmap.height
  end  
end