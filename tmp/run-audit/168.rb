# 新渐变方法 Zunk 2010 11 19
# 放弃了

# 参考了夏娜的脚本 2012 05 28

#module Graphics
#  def self.full_transition(duration = 8,filename = "",vague = 40)
#    self.transition(0)
#  end
#end

#==============================================================================
# ■ Graphics
#------------------------------------------------------------------------------
# 　Graphics模块。
#
#   重定义了两个方法，但和原来的有点不同，由于那可恶的255，郁闷... - -b
#
#==============================================================================

module Graphics
  
  @@vt = Viewport.new(0,0,1280,960)
  @@vt.z = 9999999
  
  @@st = nil
  @@bt = Bitmap.new(@@vt.rect.width,@@vt.rect.height)
  @@bt.fill_rect(@@bt.rect,Color.new(0,0,0,255))

  module_function

 # def transition(frame_count = 20,filename = "")
 #   full_transition(frame_count,filename)
 # end
  
  def full_transition(frame_count = 20,filename = "")
    block_input ##反串键
    if @@st.nil?
      self.transition(frame_count,filename)
      return
    end
    value = (255.to_f / frame_count)
    
    if filename == ""
      pls = 0
      for i in 0...frame_count
        pls += value
        @@st.opacity = 255 - pls
        self.update
      end
      @@st.dispose
      @@st = nil
      return
    end

    mask_sp = Sprite.new(@@vt)
    mask_bi = Bitmap.new(filename)
    mask_sp.bitmap = mask_bi
    mask_sp.z = @@st.z + 1
    mask_sp.blend_type = 2

    pls = 0
    for i in 0...frame_count
      pls += value
      mask_sp.opacity = 255 - pls
      @@bt.fill_rect(@@bt.rect,Color.new(pls,pls,pls,255 - pls))
      self.update
    end

    mask_bi.dispose
    mask_sp.dispose
    @@st.dispose
    @@st = nil
  end

 # def freeze
 #   full_freeze
 # end
  
  def full_freeze
    @@st = Sprite.new(@@vt)
    @@st.bitmap = @@bt
  end
  
end
