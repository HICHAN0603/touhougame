from pathlib import Path
p=Path(__file__).resolve().parent
s=(p/'refine_forest.py').read_text(encoding='utf-8')
s=s.replace('tiles=atlas();refs={};unique={}', 'tiles={k:v for k,v in atlas().items() if k<784};refs={};unique={}')
s=s.replace("np.load(OUT/'matches.npz')", "np.load(OUT/'refined.npz')")
s=s.replace("pending=[(k,v) for k,v in unique.items() if k not in matches]", """building_keys={refs['5162'][y,x].tobytes() for y in range(27,42) for x in range(20,44)}
pending=[(k,v) for k,v in unique.items() if k not in building_keys and any(t>=784 for t in matches[k])]""")
s=s.replace("np.savez_compressed(OUT/'refined.npz'", "np.savez_compressed(OUT/'polished.npz'")
s=s.replace("(OUT/'errors.json')", "(OUT/'polish-errors.json')")
s=s.replace("for n,ref in refs.items():\n", "tiles=atlas()\nfor n,ref in refs.items():\n")
s=s.replace("np.save(OUT/f'{n}-map.npy',data);Image.fromarray(canvas).save(OUT/f'{n}-restored.png')", """if n=='5162':
        # Assemble the complete existing tower roof, retaining original tile IDs.
        for dy in range(5):
            for dx in range(7):
                source=384+(87+dy)*8+dx
                data[2,28+dy,36+dx]=source
        for y in range(h):
            for x in range(w):
                rr=np.zeros((32,32,3),np.uint8)
                for ti in data[:,y,x]:
                    if ti:rr=over(rr,tiles[int(ti)])
                canvas[y*32:y*32+32,x*32:x*32+32]=rr
    np.save(OUT/f'{n}-map.npy',data);Image.fromarray(canvas).save(OUT/f'{n}-restored.png')""")
(p/'polish_forest.py').write_text(s,encoding='utf-8')
