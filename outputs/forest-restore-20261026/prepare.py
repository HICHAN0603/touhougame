from pathlib import Path
p=Path(__file__).resolve().parent
src=(p.parent/'map-restore-20261026'/'restore.py').read_text(encoding='utf-8-sig')
src=src.replace('from rxmarshal import load, dump, Obj, User',"import sys\nsys.path.insert(0,str(Path(__file__).resolve().parent.parent / 'map-restore-20261026'))\nfrom rxmarshal import load, dump, Obj, User")
src=src.replace('[105]','[101]').replace("['5304','5305','5310','5311']","['5151','5152','5154','5156','5158','5159','5162']")
(p/'restore_forest.py').write_text(src,encoding='utf-8')
