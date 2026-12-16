import fs from 'node:fs/promises';
import crypto from 'node:crypto';
import zlib from 'node:zlib';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=process.cwd();
const out=path.dirname(fileURLToPath(import.meta.url));
const decode=b=>{try{return new TextDecoder('utf-8',{fatal:true}).decode(b)}catch{return new TextDecoder('gb18030').decode(b)}};
class Reader {
  constructor(b){this.b=b;this.p=2;this.syms=[];this.objects=[];}
  number(){const c=this.b.readInt8(this.p++);if(!c)return 0;if(c>4)return c-5;if(c<-4)return c+5;let v=0;for(let i=0;i<Math.abs(c);i++)v+=this.b[this.p++]*256**i;return c<0?v-256**(-c):v;}
  read(){const t=String.fromCharCode(this.b[this.p++]);let n,v,k;switch(t){
    case '0':return null;case 'T':return true;case 'F':return false;case 'i':return this.number();
    case '[':v=[];this.objects.push(v);n=this.number();while(n--)v.push(this.read());return v;
    case '"':n=this.number();v=this.b.subarray(this.p,this.p+n);this.p+=n;this.objects.push(v);return v;
    case ':':n=this.number();v=this.b.subarray(this.p,this.p+n).toString();this.p+=n;this.syms.push(v);return v;
    case ';':return this.syms[this.number()];case '@':return this.objects[this.number()];
    case 'o':k=this.read();v={__class:k};this.objects.push(v);n=this.number();while(n--){k=this.read();v[k]=this.read();}return v;
    case 'u':k=this.read();n=this.number();v={__class:k,data:this.b.subarray(this.p,this.p+n)};this.p+=n;this.objects.push(v);return v;
    case '{':case '}':v={};this.objects.push(v);n=this.number();while(n--){k=this.read();v[Buffer.isBuffer(k)?decode(k):String(k)]=this.read();}if(t==='}')v.__default=this.read();return v;
    case 'I':v=this.read();n=this.number();while(n--){this.read();this.read();}return v;
    default:throw new Error('Marshal '+t+' at '+this.p);
  }}
}
const clean=v=>Buffer.isBuffer(v)?decode(v):Array.isArray(v)?v.map(clean):v&&typeof v==='object'?Object.fromEntries(Object.entries(v).map(([k,a])=>[k,clean(a)])):v;
const data={date:'2026-10-25',hashes:{}};
for(const name of ['Actors','Classes','Weapons','Armors','Scripts','System','States']){
 const bytes=await fs.readFile(path.join(root,'Data',name+'.rxdata'));
 data.hashes[name]=crypto.createHash('sha256').update(bytes).digest('hex');
 const parsed=new Reader(bytes).read();
 if(name==='Scripts') data.scripts=parsed.map((e,i)=>({index:i,name:decode(e[1]),code:decode(zlib.inflateSync(e[2]))}));
 else if(name==='System')data.elements=clean(parsed['@elements']);
 else if(name==='States')data.states=parsed.filter(Boolean).map(s=>({id:s['@id'],name:decode(s['@name'])}));
 else data[name.toLowerCase()]=clean(parsed);
}
await fs.writeFile(path.join(out,'source.latest.json'),JSON.stringify(data,null,2));
const before=JSON.parse(await fs.readFile(path.join(out,'source.json'),'utf8'));
console.log('Changed existing weapon IDs:', data.weapons.flatMap((w,i)=>JSON.stringify(w)!==JSON.stringify(before.weapons[i])?[i]:[]));
