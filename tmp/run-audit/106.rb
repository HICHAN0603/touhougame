#==============================================================================
#RTAB观光游第四站，特技吟唱 
#==============================================================================
# スキル詠唱 Ver 1.00
# 配布元?サポートURL
# http://members.jcom.home.ne.jp/cogwheel/

class Game_Battler
  
    HASTE_STATE_ID = 22 #符文吟唱
    HASTE_STATE_POWER = 0.75 #加速状态下吟唱时间系数
    
    HASTE2_STATE_ID = 22000 #符文吟唱
    HASTE2_STATE_POWER = 0.8 #加速状态下吟唱时间系数
    
    HASTE3_STATE_ID = 134 #白莲祝福
    HASTE3_STATE_POWER = 0 #超级加速状态下吟唱时间系数
    
    ASTHMA_STATE_ID = 24 #结舌
    ASTHMA_STATE_POWER = 2 #减速状态下吟唱时间系数
    
    ASTHMA2_STATE_ID = 116 #铅中毒
    ASTHMA2_STATE_POWER = 1.5 #减速状态下吟唱时间系数
    
    ASTHMA3_STATE_ID = 202 #秦心面具
    ASTHMA3_STATE_POWER = 0.5
    
    ASTHMA4_STATE_ID = 224 #魅魔魅影
    ASTHMA4_STATE_POWER = 0.75
    
    ASTHMA5_STATE_ID = 232 #稗田结界
    ASTHMA5_STATE_POWER = 0.8
    
    ASTHMA6_STATE_ID = 651 #专注
    ASTHMA6_STATE_POWER = 0.85
    
    ASTHMA7_STATE_ID = 667 #心流
    ASTHMA7_STATE_POWER = 0.7
    
    ASTHMA8_STATE_ID = 682 #裂隙
    ASTHMA8_STATE_POWER = 0.5
#------------------------------------------------------------------------------
# ● 特技吟唱
#------------------------------------------------------------------------------
  def recite_rtp(skill_id, base = false)
    # 詠唱に要する時間。『battler.rtp = 100』でタイムゲージが溜まる時間と同等。
    # 合成スキル使用時は、全員で詠唱タイムを稼ぐため人数×100で通常時と同等。
    case $data_skills[skill_id].name
    
    when"恋符「瞬发型极限火花」"  
     battler.rtp = 60
      #以上为举例说明，有需要请在下面自行设定  
    else
      battler_rtp = 25 #如不设定，默认为无吟唱效果
    end
    
    #####对于名称不固定的技能通过编号指定rtp
    case skill_id
    when 2 #1号特技（下同）
      battler_rtp = 10
    when 3
      battler_rtp = 10
    when 4
      battler_rtp = 15
    when 5
      battler_rtp = 25
    when 6
      battler_rtp = 50
    when 7
      battler_rtp = 30
    when 8
      battler_rtp = 30
    when 9
      battler_rtp = 70
    when 10
      battler_rtp = 5
    when 11
      battler_rtp = 0
    when 12
      battler_rtp = 100
    when 13
      battler_rtp = 45
    when 14
      battler_rtp = 250
    when 19
      battler_rtp = 40
    when 20
      battler_rtp = 40
    when 21
      battler_rtp = 30
    when 22
      battler_rtp = 0
    when 23
      battler_rtp = 40
    when 24
      battler_rtp = 0
    when 25
      battler_rtp = 80
    when 26
      battler_rtp = 45
    when 27
      battler_rtp = 35
    when 28
      battler_rtp = 60
    when 29
      battler_rtp = 60
    when 30
      battler_rtp = 0  
    when 31
      battler_rtp = 100
    when 33
      battler_rtp = 40
    when 35
      battler_rtp = 0
    when 36
      battler_rtp = 25
    when 37
      battler_rtp = 40
    when 38
      battler_rtp = 65
    when 42
      battler_rtp = 40
    when 43
      battler_rtp = 40
    when 44
      battler_rtp = 40
    when 45
      battler_rtp = 40
    when 46
      battler_rtp = 0
    when 47
      battler_rtp = 65
    when 48
      battler_rtp = 65
    when 49
      battler_rtp = 65
    when 50
      battler_rtp = 80
    when 51
      battler_rtp = 65
    when 52
      battler_rtp = 80
    when 53
      battler_rtp = 120
    when 54
      battler_rtp = 70  
    when 55
      battler_rtp = 70 
    when 56
      battler_rtp = 70 
    when 57
      battler_rtp = 70 
    when 58
      battler_rtp = 100 
    when 60
      battler_rtp = 0
    when 61
      battler_rtp = 50
    when 62
      battler_rtp = 80
    when 63
      battler_rtp = 0
    when 64
      battler_rtp = 40
    when 65
      battler_rtp = 0
    when 66
      battler_rtp = 10
    when 71
      battler_rtp = 18
    when 72
      battler_rtp = 23
    when 73
      battler_rtp = 25
    when 74
      battler_rtp = 0
    when 75
      battler_rtp = 50
    when 79
      battler_rtp = 20
    when 80
      battler_rtp = 10
    when 81
      battler_rtp = 0
    when 82
      battler_rtp = 25
    when 83
      battler_rtp = 35
    when 84
      battler_rtp = 50
    when 85
      battler_rtp = 5
    when 86
      battler_rtp = 0
    when 87
      battler_rtp = 60
    when 92
      battler_rtp = 30
    when 93
      battler_rtp = 35
    when 94
      battler_rtp = 15
    when 95
      battler_rtp = 30
    when 96
      battler_rtp = 45
    when 97
      battler_rtp = 50
    when 150
      battler_rtp = 0
    when 151
      battler_rtp = 60
    when 152
      battler_rtp = 80
    when 153
      battler_rtp = 80
    when 154
      battler_rtp = 50
    when 155
      battler_rtp = 100
    when 213
      battler_rtp = 0
    when 214
      battler_rtp = 0
    when 215
      battler_rtp = 0
    when 217
      battler_rtp = 0
    when 218
      battler_rtp = 0
    when 219
      battler_rtp = 0
    when 223
      battler_rtp = 0
    when 224
      battler_rtp = 30
    when 228
      battler_rtp = 30
    when 229
      battler_rtp = 40
    when 231
      battler_rtp = 40
    when 232
      battler_rtp = 40
    when 233
      battler_rtp = 45
    when 224
      battler_rtp = 60
    when 15
      battler_rtp = 100
    when 178
      battler_rtp = 50
    when 76
      battler_rtp = 60
    when 72
      battler_rtp = 40
    when 295
      battler_rtp = 0
    when 296
      battler_rtp = 50
    when 297
      battler_rtp = 10
    when 298
      battler_rtp = 200
    when 299
      battler_rtp = 0
    when 300
      battler_rtp = 300
    when 301
      battler_rtp = 10
    when 314
      battler_rtp = 50
    when 316
      battler_rtp = 60
    when 305
      battler_rtp = 80
    when 306
      battler_rtp = 0
    when 136
      battler_rtp = 40
    when 137
      battler_rtp = 60
    when 138
      battler_rtp = 10
    when 139
      battler_rtp = 50
    when 140
      battler_rtp = 0
    when 141
      battler_rtp = 0
    when 142
      battler_rtp = 55
    when 143
      battler_rtp = 60
    when 144
      battler_rtp = 50
    when 145
      battler_rtp = 80
    when 146
      battler_rtp = 60
    when 147
      battler_rtp = 5
    when 148
      battler_rtp = 150
    when 290
      battler_rtp = 50    
    when 291
      battler_rtp = 100
    when 293
      battler_rtp = 70  
    when 347
      battler_rtp = 80
    when 348
      battler_rtp = 80
    when 349
      battler_rtp = 80
    when 350
      battler_rtp = 80
    when 351
      battler_rtp = 80
    when 352
      battler_rtp = 80
    when 353
      battler_rtp = 5
    when 354
      battler_rtp = 0
    when 347
      battler_rtp = 80
    when 359
      battler_rtp = 50
    when 361
      battler_rtp = 75
    when 363
      battler_rtp = 0
    when 184
      battler_rtp = 300
      
    when 426
      battler_rtp = 50
    when 427
      battler_rtp = 80
    when 428
      battler_rtp = 50
    when 429
      battler_rtp = 0
      
    when 445
      battler_rtp = 80
    when 446
      battler_rtp = 80
    when 447
      battler_rtp = 80
    when 448
      battler_rtp = 80
    when 449
      battler_rtp = 80
    when 450
      battler_rtp = 80 
    when 451
      battler_rtp = 80
    when 452
      battler_rtp = 200 
    when 386
      battler_rtp = 500
    when 503
      battler_rtp = 100
    when 504
      battler_rtp = 150
    when 505
      battler_rtp = 160
    when 506
      battler_rtp = 60      
    when 507
      battler_rtp = 20
    when 508
      battler_rtp = 120      
    when 509
      battler_rtp = 0
    when 510
      battler_rtp = 50
    when 577
      battler_rtp = 40
    when 578
      battler_rtp = 0
    when 579
      battler_rtp = 60
    when 580
      battler_rtp = 0
    when 581
      battler_rtp = 80
    when 582
      battler_rtp = 200
    when 949
      battler_rtp = 70
    when 950
      battler_rtp = 50
    when 951
      battler_rtp = 130
    when 952
      battler_rtp = 0
    when 953
      battler_rtp = 0
    when 954
      battler_rtp = 40
    when 955
      battler_rtp = 80  
    when 620
      battler_rtp = 25
    when 621
      battler_rtp = 50
    when 622
      battler_rtp = 45
    when 623
      battler_rtp = 70
    when 624
      battler_rtp = 70
    when 625
      battler_rtp = 50
    when 626
      battler_rtp = 100
    when 130
      battler_rtp = 60
    when 732
      battler_rtp = 80
    when 733
      battler_rtp = 0
    when 734
      battler_rtp = 60
    when 735
      battler_rtp = 0
    when 736
      battler_rtp = 50
    when 737
      battler_rtp = 0
    when 740
      battler_rtp = 80
    when 742
      battler_rtp = 50
    when 743
      battler_rtp = 70
    when 744
      battler_rtp = 0
    when 745
      battler_rtp = 100
    when 746
      battler_rtp = 150
    when 324
      battler_rtp = 50
    when 325
      battler_rtp = 80
    when 326
      battler_rtp = 0
    when 327
      battler_rtp = 100
    when 328
      battler_rtp = 0
    when 765
      battler_rtp = 0
    when 766
      battler_rtp = 0
    when 767
      battler_rtp = 0 
    when 768
      battler_rtp = 0 
    when 769
      battler_rtp = 0
    when 770
      battler_rtp = 100
    when 771
      battler_rtp = 100
    when 772
      battler_rtp = 50
    when 609
      battler_rtp = 100  
    when 610
      battler_rtp = 0  
    when 611
      battler_rtp = 200  
    when 612
      battler_rtp = 120  
    when 613
      battler_rtp = 150  
    when 614
      battler_rtp = 0  
    when 615
      battler_rtp = 300
    when 784
      battler_rtp = 150  
    when 785
      battler_rtp = 300  
    when 786
      battler_rtp = 0  
    when 787
      battler_rtp = 120  
    when 788
      battler_rtp = 150  
    when 789
      battler_rtp = 0  
    when 790
      battler_rtp = 0
    when 792
      battler_rtp = 50
    when 109
      battler_rtp = 100 
    when 110
      battler_rtp = 0 
    when 111
      battler_rtp = 0 
    when 114
      battler_rtp = 80 
    when 116
      battler_rtp = 40 
    when 117
      battler_rtp = 60 
    when 120
      battler_rtp = 100
    when 806
      battler_rtp = 150 
    when 807
      battler_rtp = 0 
    when 808
      battler_rtp = 0 
    when 809
      battler_rtp = 0 
    when 810
      battler_rtp = 0 
    when 811
      battler_rtp = 0
    when 815
      battler_rtp = 200
    when 817
      battler_rtp = 100
    when 818
      battler_rtp = 50
    when 820
      battler_rtp = 80
    when 822
      battler_rtp = 200
    when 527
      battler_rtp = 200
    when 956
      battler_rtp = 0
    when 957
      battler_rtp = 50
    when 958
      battler_rtp = 80
    when 959
      battler_rtp = 50
    when 960
      battler_rtp = 100
    when 961
      battler_rtp = 75
    when 963
      battler_rtp = 200
    when 814
      battler_rtp = 0
    when 815
      battler_rtp = 50
    when 818
      battler_rtp = 100
    when 819
      battler_rtp = 70
    when 820
      battler_rtp = 175
    when 821
      battler_rtp = 0
    when 822
      battler_rtp = 250
    when 830
      battler_rtp = 10
    when 831
      battler_rtp = 100
    when 832
      battler_rtp = 80
    when 833
      battler_rtp = 0
    when 834
      battler_rtp = 70
    when 835
      battler_rtp = 120
    when 836
      battler_rtp = 200
    when 836
      battler_rtp = 200
    when 843
      battler_rtp = 0
    when 845
      battler_rtp = 80
    when 846
      battler_rtp = 50
    when 847
      battler_rtp = 100
    when 850
      battler_rtp = 100
    when 731
      battler_rtp = 200
    when 731
      battler_rtp = 200
    when 1009
      battler_rtp = 0
    when 1011
      battler_rtp = 150
    when 1014
      battler_rtp = 100
    when 1017
      battler_rtp =80
    when 1019
      battler_rtp = 0
    when 1020
      battler_rtp = 50
    when 1021
      battler_rtp = 100
    when 1028
      battler_rtp = 60
    when 1029
      battler_rtp = 100
    when 1030
      battler_rtp = 0
    when 863
      battler_rtp = 0
    when 864
      battler_rtp = 100
    when 865
      battler_rtp = 100
    when 866
      battler_rtp = 100
    when 867
      battler_rtp = 100
    when 868
      battler_rtp = 100
    when 869
      battler_rtp = 150
    when 870
      battler_rtp = 150
    when 870
      battler_rtp = 150
    when 1047
      battler_rtp = 90
    when 1048
      battler_rtp = 100
    when 1049
      battler_rtp = 0
    when 1050
      battler_rtp = 120
    when 1051
      battler_rtp = 150
    when 1052
      battler_rtp = 50
    when 903
      battler_rtp = 60
    when 904
      battler_rtp = 60
    when 905
      battler_rtp = 100
    when 906
      battler_rtp = 100
    when 907
      battler_rtp = 100
    when 908
      battler_rtp = 100
    when 909
      battler_rtp = 150
    when 910
      battler_rtp = 150
    when 911
      battler_rtp = 150
    when 912
      battler_rtp = 150
    when 913
      battler_rtp = 250
    when 916
      battler_rtp = 100
    when 917
      battler_rtp = 80
    when 918
      battler_rtp = 150
    when 919
      battler_rtp = 300
    when 922
      battler_rtp = 50
    when 923
      battler_rtp = 0
    when 924
      battler_rtp = 0
    when 925
      battler_rtp = 15
    when 633
      battler_rtp = 50
    when 634
      battler_rtp = 80
    when 636
      battler_rtp = 0
    when 637
      battler_rtp = 100
    when 638
      battler_rtp = 50
    when 640
      battler_rtp = 60
    when 641
      battler_rtp = 80
    when 642
      battler_rtp = 125
    when 644
      battler_rtp = 80
    when 645
      battler_rtp = 100
    when 242
      battler_rtp = 50
    when 245
      battler_rtp = 80
    when 246
      battler_rtp = 0
    when 247
      battler_rtp = 100
    end
    unless base == true

      ################################################
      battler_rtp = Talent.天赋宣言速度修正(self,skill_id,battler_rtp)
      ################################################
      battler_rtp *= HASTE_STATE_POWER if self.state?(HASTE_STATE_ID)
      battler_rtp *= HASTE2_STATE_POWER if self.state?(HASTE2_STATE_ID)
      battler_rtp *= HASTE3_STATE_POWER if self.state?(HASTE3_STATE_ID)
      battler_rtp *= ASTHMA_STATE_POWER if self.state?(ASTHMA_STATE_ID)
      battler_rtp *= ASTHMA2_STATE_POWER if self.state?(ASTHMA2_STATE_ID)
      battler_rtp *= ASTHMA3_STATE_POWER if self.state?(ASTHMA3_STATE_ID)
      battler_rtp *= ASTHMA4_STATE_POWER if self.state?(ASTHMA4_STATE_ID)
      battler_rtp *= ASTHMA5_STATE_POWER if self.state?(ASTHMA5_STATE_ID)
      battler_rtp *= ASTHMA6_STATE_POWER if self.state?(ASTHMA6_STATE_ID)
      battler_rtp *= ASTHMA7_STATE_POWER if self.state?(ASTHMA7_STATE_ID)
      battler_rtp *= ASTHMA8_STATE_POWER if self.state?(ASTHMA8_STATE_ID)
      #battler_rtp *= ASTHMA9_STATE_POWER if self.state?(ASTHMA9_STATE_ID)
      
      if self.state?(253000) #铜中毒
        battler_rtp *= (1+0.7*self.states_turn[2530000])
      end  
      if self.state?(254000) #铝中毒
        battler_rtp *= (1+0.5*self.states_turn[254000])
      end 
      #蕾米莉亚魔力加咏唱
      #if self.state?(124) #持有命运状态
      destiny_flag = false
      destiny_actor = nil
      if $game_temp.in_battle
        if self.is_a?(Game_Enemy)
          for actor in $game_troop.enemies
            if actor.state?(800)
              destiny_actor = actor
              destiny_flag = true
              break
            end
          end
        else
          for actor in $game_party.actors
            if actor.state?(800)
              destiny_actor = actor
              destiny_flag = true
              break
            end
          end
        end
      else
        if self.is_a?(Game_Actor)
          for actor in $game_party.actors
            if actor.state?(800)
              destiny_actor = actor
              destiny_flag = true
              break
            end
          end
        end 
      end
      if destiny_flag #如果场上有人持有命运状态
        if destiny_actor.exist?
          bonus_int = (300+destiny_actor.level*5)
          if destiny_actor.int > bonus_int
            extra_int = destiny_actor.int-bonus_int
            coef = extra_int*1.846/destiny_actor.level
            coef2 = (100-coef)/100.0
            coef2 = 0.5 if coef2 < 0.5
            battler_rtp = (battler_rtp*coef2).round
          end
        end
      end
      
      ###天子EX
 #     if self.weapon_id == 69
 #       battler_rtp = 0
  #    end
      
    end
    
    battler_rtp = 0 if battler_rtp < 0
    
    return battler_rtp
  end
end


class Scene_Battle
#------------------------------------------------------------------------------
# ● 特技吟唱
#------------------------------------------------------------------------------
  def recite_time(battler,base = false)
    # 詠唱に要する時間。『battler.rtp = 100』でタイムゲージが溜まる時間と同等。
    # 合成スキル使用時は、全員で詠唱タイムを稼ぐため人数×100で通常時と同等。
    
    #吟唱动画
    battler.rtp = battler.recite_rtp(battler.current_action.skill_id,base)
  unless battler.is_a?(Game_Enemy) and battler.id == 1800000
    if battler.is_a?(Game_Actor) and battler.id == 200000 #博士吟唱科学
     if battler.rtp >= 14000000000
    battler.animation.push([742,true]) #160帧吟唱
     elsif battler.rtp >= 800000000000
    battler.animation.push([741,true]) #80帧吟唱
     elsif battler.rtp >= 4000000000
    battler.animation.push([740,true]) #40帧吟唱
    if battler.rtp == 99999999 #声之波纹疾走
      common_event = $data_common_events[133]
      $game_system.battle_interpreter.setup(common_event.list, 0)
    end  
    
     end

    else  
     if battler.rtp >= 140
    battler.animation.push([903,true]) #160帧吟唱
     elsif battler.rtp >= 80
    battler.animation.push([902,true]) #80帧吟唱
     elsif battler.rtp >= 40
    battler.animation.push([901,true]) #40帧吟唱
     end
    end
  end  
    battler.rtp *= @max  / 100
  end
end