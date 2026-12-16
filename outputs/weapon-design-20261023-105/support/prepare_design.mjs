import fs from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const dir=path.dirname(fileURLToPath(import.meta.url)),out=path.dirname(dir);
const src=JSON.parse(await fs.readFile(path.join(dir,'source.latest.json'),'utf8'));
const chars=JSON.parse(await fs.readFile(path.join(dir,'weapon_concepts.json'),'utf8'));
const statKeys=['@atk','@str_plus','@dex_plus','@agi_plus','@int_plus','@pdef','@mdef'];
const stateNames=new Map(src.states.map(s=>[s.id,s.name]));
const state=id=>stateNames.get(id)||String(id);
const auto=w=>Number(w['@name'].split(',')[1]||0);
const name=w=>w['@name'].split(',')[0];
function effects(w){
 const p=[],es=w['@element_set'],species=es.filter(i=>i>=1&&i<=7);
 if(species.length)p.push(species.length===7?'全种族特效':species.map(i=>src.elements[i]).join('、')+'特效');
 const elements=es.filter(i=>i>=8&&i<=16).map(i=>src.elements[i]);
 if(elements.length)p.push(elements.join('、')+'属性');
 const rules=es.filter(i=>i>=17).map(i=>src.elements[i]||('属性'+i));
 if(rules.length)p.push(rules.join('、'));
 if(w['@plus_state_set'].length)p.push('附加：'+w['@plus_state_set'].map(state).join('、'));
 if(w['@minus_state_set'].length)p.push('解除：'+w['@minus_state_set'].map(state).join('、'));
 if(auto(w))p.push('装备自动状态：'+state(auto(w)));
 return p.join('；')||'无附加属性或状态';
}
function note(w){
 const p=[];
 if(auto(w))p.push('数据库名须带 ,'+auto(w)+'，继承“'+state(auto(w))+'”自动状态');
 if(w['@id']===45)p.push('完整继承需适配武器45判定：附加技能44、反击伤害倍率1.5');
 if(w['@id']===75)p.push('天赋脚本存在武器75专属判定，新ID后续单独接入');
 return p.join('；')||'动画、图标、属性和附加／解除状态沿用所列模板';
}
const items=[],baselines=[];
const oldNames=new Set(src.weapons.filter(Boolean).map(name));
for(const c of chars){
 c.actorName=src.actors[c.actor]['@name'];
 if(c.items.length!==c.count||c.attacks.length!==c.count)throw Error('Count '+c.code);
 const anchors=c.anchors.map(i=>src.weapons[i]).sort((a,b)=>a['@atk']-b['@atk']);
 c.begin=items.length+7;
 for(let i=0;i<c.count;i++){
  const atk=c.attacks[i];
  if(i&&atk<=c.attacks[i-1])throw Error('Curve '+c.code);
  if(atk<anchors[0]['@atk']||atk>anchors.at(-1)['@atk'])throw Error('Cap '+c.code);
  let lo=anchors[0];
  for(const a of anchors)if(a['@atk']<=atk)lo=a;
  const hi=anchors.find(a=>a['@atk']>=atk)||anchors.at(-1);
  const ratio=lo['@atk']===hi['@atk']?0:(atk-lo['@atk'])/(hi['@atk']-lo['@atk']);
  const values=statKeys.map((k,j)=>j===0?atk:Math.round(lo[k]+ratio*(hi[k]-lo[k])));
  const [title,description]=c.items[i];
  if(oldNames.has(title))throw Error('Existing name reused '+title);
  for(let j=0;j<statKeys.length;j++){
   const existing=anchors.map(a=>a[statKeys[j]]);
   if(values[j]<Math.min(...existing)||values[j]>Math.max(...existing))throw Error('Stat cap '+title);
  }
  items.push({code:c.code+'-'+String(i+1).padStart(2,'0'),actor:c.actorName,actorId:c.actor,tier:i+1,
   name:title,description,values,source:lo['@id'],sourceName:name(lo),animation1:lo['@animation1_id'],
   animation2:lo['@animation2_id'],autoState:auto(lo),icon:lo['@icon_name'],
   elements:lo['@element_set'],plus:lo['@plus_state_set'],minus:lo['@minus_state_set'],
   effects:effects(lo),note:note(lo),interpolation:{lower:lo['@id'],upper:hi['@id'],ratio}});
 }
 c.end=items.length+6;
 const last=items.at(-1),original=anchors.at(-1);
 if(last.values.some((n,j)=>n!==original[statKeys[j]]))throw Error('Terminal mismatch '+c.code);
 for(const w of anchors)baselines.push([w['@id'],c.actorName,name(w),w['@description'],...statKeys.map(k=>w[k]),
   w['@animation1_id'],w['@animation2_id'],effects(w),auto(w),note(w)]);
}
if(items.length!==105||new Set(items.map(i=>i.name)).size!==105)throw Error('Total / unique');
await fs.writeFile(path.join(dir,'design.json'),JSON.stringify({date:src.date,chars,items,baselines},null,2));
const md=['# 角色专属武器设计表','','15 名角色，105 件新增武器。数值参考 2026-10-25 当前数据库；游戏数据库未修改。','',
 '攻击逐阶提升，最高阶各项数值对齐原终阶。副属性保留旧曲线中的取舍；负数为真实加成。',
 '动画、图标、属性和状态按所列旧武器继承，不累计前阶所有效果。材料、费用、解锁与新数据库ID本次不设计。',''];
for(const c of chars){
 md.push('## '+c.actorName+'（新增 '+c.count+' 件）','',c.role,'',
  '|阶|武器名称|攻击|力量|灵巧|敏捷|智力|物防|魔防|物品简介|动画（使用者／对象）|继承模板|',
  '|---:|---|---:|---:|---:|---:|---:|---:|---:|---|---|---|');
 for(const i of items.filter(i=>i.actorId===c.actor))md.push('|'+[i.tier,i.name,...i.values,i.description,
  i.animation1+'／'+i.animation2,i.source+' '+i.sourceName].join('|')+'|');
 md.push('','各阶属性与特效：');
 for(const i of items.filter(i=>i.actorId===c.actor))md.push('- '+i.tier+'. '+i.name+'：'+i.effects+'。'+i.note+'。');
 md.push('');
}
await fs.writeFile(path.join(out,'角色专属武器设计表_105件.md'),md.join('\n'));
console.log(JSON.stringify({characters:chars.length,weapons:items.length,baselines:baselines.length,uniqueNames:105}));
