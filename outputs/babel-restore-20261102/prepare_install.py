from pathlib import Path
p=Path(__file__).resolve().parent
s=(p.parent/'forest-restore-20261026'/'install_forest.py').read_text(encoding='utf-8')
s=s.replace("NAMES=['5151','5152','5154','5156','5158','5159','5162']","NAMES=json.loads((OUT/'names.json').read_text())")
s=s.replace("'@tileset_id':101","'@tileset_id':112").replace("'tileset_id':101","'tileset_id':112").replace("==101","==112")
s=s.replace("f'魔法森林-{n}（还原）'","f'巴别塔-{n}（还原）'").replace("'@parent_id':0","'@parent_id':237")
s=s.replace("'note':'仅使用现有101号图块及自动元件；未匹配细节按用户确认近似，出入口渐隐按用户确认省略。'", "'note':'使用现有112号锁妖塔，父地图237新·巴别塔，无事件，不含说明文字，图块集未修改。'")
s=s.replace("overview=Image.new('RGB',(1600,1060),(14,34,21))","overview=Image.new('RGB',(1800,1800),(5,7,13))")
s=s.replace('(380,495)','(290,320)').replace('i%4*400+(400-im.width)//2','i%6*300+(300-im.width)//2').replace('i//4*530+25','i//6*360+25').replace('i%4*400+8,i//4*530+5','i%6*300+8,i//6*360+5')
s=s.replace("infos_path.write_bytes(raw_infos)","""infos_path.write_bytes(raw_infos)
recovery=OUT/'import-ready';recovery.mkdir(exist_ok=True)
for fp,content in pending:(recovery/fp.name).write_bytes(content)
(recovery/'MapInfos.snapshot.rxdata').write_bytes(raw_infos)""")
(p/'install_babel.py').write_text(s,encoding='utf-8')
