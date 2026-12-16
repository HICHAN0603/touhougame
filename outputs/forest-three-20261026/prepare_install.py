from pathlib import Path
p=Path(__file__).resolve().parent
s=(p.parent/'forest-restore-20261026'/'install_forest.py').read_text(encoding='utf-8')
s=s.replace("['5151','5152','5154','5156','5158','5159','5162']","['5160','5161','5153']")
s=s.replace("'old_map_count':len(old_maps),'added_graphics':0", "'roots_and_grass':json.loads((OUT/'roots-water-report.json').read_text(encoding='utf-8')),'old_map_count':len(old_maps),'added_graphics':0")
s=s.replace('仅使用现有101号图块及自动元件；未匹配细节按用户确认近似，出入口渐隐按用户确认省略。','仅使用现有101号图块及自动元件；完整拼接树根，原水域全部替换为草地，无事件。')
(p/'install_three.py').write_text(s,encoding='utf-8')
