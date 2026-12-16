import struct
from dataclasses import dataclass

@dataclass
class Symbol:
    name: str
@dataclass
class Obj:
    cls: str
    attrs: dict
@dataclass
class User:
    cls: str
    data: bytes
@dataclass
class IV:
    value: object
    attrs: dict

class Reader:
    def __init__(self, data):
        self.data=data; self.p=2; self.symbols=[]; self.objects=[]
    def take(self,n):
        v=self.data[self.p:self.p+n]; self.p+=n; return v
    def integer(self):
        c=struct.unpack('b',self.take(1))[0]
        if c==0:return 0
        if c>4:return c-5
        if c<-4:return c+5
        b=self.take(abs(c)); return int.from_bytes(b,'little',signed=False) if c>0 else int.from_bytes(b,'little')-(1 << (8*abs(c)))
    def raw(self):return self.take(self.integer())
    def pairs(self):
        d={}
        for _ in range(self.integer()):
            k=self.read(); v=self.read(); d[k.name]=v
        return d
    def read(self):
        t=self.take(1)
        if t==b'0':return None
        if t==b'T':return True
        if t==b'F':return False
        if t==b'i':return self.integer()
        if t==b':':
            s=Symbol(self.raw().decode()); self.symbols.append(s); return s
        if t==b';':return self.symbols[self.integer()]
        if t==b'@':return self.objects[self.integer()]
        if t==b'I':return IV(self.read(),self.pairs())
        if t==b'"':
            s=self.raw(); self.objects.append(s); return s
        if t==b'[':
            a=[]; self.objects.append(a)
            for _ in range(self.integer()):a.append(self.read())
            return a
        if t==b'{':
            d={}; self.objects.append(d)
            for _ in range(self.integer()):
                k=self.read(); v=self.read(); d[k]=v
            return d
        if t==b'o':
            o=Obj(self.read().name,{}); self.objects.append(o); o.attrs=self.pairs(); return o
        if t==b'u':
            o=User(self.read().name,self.raw()); self.objects.append(o); return o
        if t==b'f':
            o=float(self.raw()); self.objects.append(o); return o
        raise ValueError((t,self.p))

class Writer:
    def __init__(self):self.buf=bytearray(b'\x04\x08');self.symbols={};self.objects={}
    def integer(self,n):
        if n==0:self.buf.append(0)
        elif 0<n<123:self.buf.append(n+5)
        elif -124<n<0:self.buf.append((n-5)&255)
        else:
            size=next(i for i in range(1,9) if (-1<<(i*8))<=n<(1<<(i*8)))
            self.buf.append(size if n>0 else (-size)&255);self.buf.extend((n % (1<<(8*size))).to_bytes(size,'little'))
    def raw(self,b):self.integer(len(b));self.buf.extend(b)
    def sym(self,s):
        if s in self.symbols:self.buf.extend(b';');self.integer(self.symbols[s])
        else:self.symbols[s]=len(self.symbols);self.buf.extend(b':');self.raw(s.encode())
    def pairs(self,d):
        self.integer(len(d))
        for k,v in d.items():self.sym(k);self.write(v)
    def write(self,o):
        if o is None:self.buf.extend(b'0');return
        if o is True:self.buf.extend(b'T');return
        if o is False:self.buf.extend(b'F');return
        if isinstance(o,int):self.buf.extend(b'i');self.integer(o);return
        if isinstance(o,Symbol):self.sym(o.name);return
        if isinstance(o,IV):self.buf.extend(b'I');self.write(o.value);self.pairs(o.attrs);return
        if id(o) in self.objects:self.buf.extend(b'@');self.integer(self.objects[id(o)]);return
        self.objects[id(o)]=len(self.objects)
        if isinstance(o,bytes):self.buf.extend(b'"');self.raw(o)
        elif isinstance(o,list):
            self.buf.extend(b'[');self.integer(len(o))
            for v in o:self.write(v)
        elif isinstance(o,dict):
            self.buf.extend(b'{');self.integer(len(o))
            for k,v in o.items():self.write(k);self.write(v)
        elif isinstance(o,Obj):self.buf.extend(b'o');self.sym(o.cls);self.pairs(o.attrs)
        elif isinstance(o,User):self.buf.extend(b'u');self.sym(o.cls);self.raw(o.data)
        elif isinstance(o,float):self.buf.extend(b'f');self.raw(str(o).encode())
        else:raise TypeError(type(o))

def load(path):return Reader(path.read_bytes()).read()
def dump(o):
    w=Writer();w.write(o);return bytes(w.buf)
def plain(o):
    if isinstance(o,IV):return plain(o.value)
    if isinstance(o,bytes):
        for enc in ['utf-8','gbk','shift_jis']:
            try:return o.decode(enc)
            except UnicodeDecodeError:pass
        return repr(o)
    if isinstance(o,Obj):return {k:plain(v) for k,v in o.attrs.items()}
    if isinstance(o,User):return {'class':o.cls,'size':len(o.data)}
    if isinstance(o,list):return [plain(v) for v in o]
    if isinstance(o,dict):return {k:plain(v) for k,v in o.items()}
    return o

if __name__=='__main__':
    from pathlib import Path
    import json
    out=Path(__file__).parent
    tilesets=load(Path('Data/Tilesets.rxdata'));infos=load(Path('Data/MapInfos.rxdata'))
    maps=[]
    for path in Path('Data').glob('Map[0-9]*.rxdata'):
        m=load(path)
        if m.attrs['@tileset_id']==105:
            mid=int(path.stem[3:]);maps.append({'id':mid,'info':plain(infos.get(mid)),'map':plain(m)})
            (out/f'existing-{mid}.table').write_bytes(m.attrs['@data'].data)
    meta={'tileset':plain(tilesets[105]),'maps':maps,'infos':plain(infos)}
    (out/'metadata.json').write_text(json.dumps(meta,ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps({'tileset':meta['tileset'],'maps':maps,'max_id':max(infos)},ensure_ascii=False,indent=2))
