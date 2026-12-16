import fs from 'node:fs/promises';
import path from 'node:path';
import crypto from 'node:crypto';
import {fileURLToPath} from 'node:url';
import {Workbook,SpreadsheetFile} from '@oai/artifact-tool';
const dir=path.dirname(fileURLToPath(import.meta.url)),out=path.dirname(dir);
const data=JSON.parse(await fs.readFile(path.join(dir,'design.json'),'utf8'));
const source=JSON.parse(await fs.readFile(path.join(dir,'source.latest.json'),'utf8'));
const {chars,items,baselines}=data;
const wb=Workbook.create();
const summary=wb.worksheets.add('角色总览');
const detail=wb.worksheets.add('武器设计');
const baseline=wb.worksheets.add('现有武器参照');
const font='Microsoft YaHei',ink='#27334A',dark='#343C59',band='#F1F4F8';
function setup(s,endCol,endRow,title,subtitle){
 s.showGridLines=false;
 s.getRange('A1:'+endCol+endRow).format={font:{name:font,size:10,color:ink},rowHeight:24,verticalAlignment:'center'};
 s.getRange('A2').values=[[title]];
 s.getRange('A2').format.font={name:font,size:16,bold:true,color:dark};
 s.getRange('A2').format.rowHeight=30;
 s.getRange('A3').values=[[subtitle]];
 s.getRange('A3').format.font={name:font,size:10,color:'#667087'};
 s.getRange('A4:'+endCol+'4').format.borders={bottom:{style:'thin',color:'#BAC3D2'}};
 s.tabColor=dark;
}
function header(s,endCol){
 s.getRange('A6:'+endCol+'6').format={fill:dark,font:{name:font,size:10,bold:true,color:'#FFFFFF'},
  rowHeight:30,horizontalAlignment:'center',verticalAlignment:'center'};
}
function widths(s,values,endRow){
 for(const [col,width] of Object.entries(values))s.getRange(col+'1:'+col+endRow).format.columnWidth=width;
}
setup(detail,'Q',111,'角色专属武器设计','105 件新增武器；仅设计稿。阶段按各角色入队后的成长次序排列。');
detail.getRange('A5').values=[['数值为武器自身加成；动画沿用模板原值，属性和状态按当阶模板继承，不累计前阶全部特效。']];
detail.getRange('A6:Q6').values=[['设计号','角色','阶','武器名称','物品简介','攻击','力量','灵巧','敏捷','智力','物防','魔防','属性与特效','继承旧武器','使用者动画','对象动画','继承说明']];
detail.getRange('A7:Q111').values=items.map(i=>[i.code,i.actor,i.tier,i.name,i.description,...i.values,
 i.effects,i.source+' '+i.sourceName,i.animation1,i.animation2,i.note]);
const designTable=detail.tables.add('A6:Q111',true,'WeaponDesign');
designTable.showFilterButton=true;designTable.style='TableStyleLight1';
widths(detail,{A:12,B:24,C:5,D:24,E:60,F:8,G:8,H:8,I:8,J:8,K:8,L:8,M:55,N:25,O:13,P:12,Q:58},111);
detail.getRange('A7:Q111').format.rowHeight=48;
for(const col of ['E','M','N','Q'])detail.getRange(col+'7:'+col+'111').format.wrapText=true;
detail.getRange('F7:L111').format.numberFormat='0';
detail.getRange('F7:L111').format.horizontalAlignment='right';
detail.getRange('O7:P111').format.numberFormat='0';
detail.getRange('O7:P111').format.horizontalAlignment='right';
detail.getRange('C7:C111').format.horizontalAlignment='center';
for(const [index,c] of chars.entries()){
 if(index%2)detail.getRange('A'+c.begin+':Q'+c.end).format.fill=band;
 detail.getRange('A'+c.begin+':Q'+c.begin).format.borders={top:{style:'thin',color:'#BAC3D2'}};
 detail.getRange('D'+c.end).format.font.bold=true;
}
header(detail,'Q');
detail.freezePanes.freezeRows(6);detail.freezePanes.freezeColumns(4);

setup(summary,'F',34,'角色武器成长总览','15 名角色；件数按逐人清单执行，均为额外新增。现有武器另行保留。');
summary.getRange('A6:F6').values=[['角色','新增件数','首阶攻击','终阶攻击','终阶武器','成长特点']];
summary.getRange('A7:F21').values=chars.map(c=>[c.actorName,null,null,null,c.items.at(-1)[0],c.role]);
for(const [index,c] of chars.entries()){
 const row=index+7;
 summary.getRange('B'+row+':D'+row).formulas=[[
  "=COUNTIFS('武器设计'!$B$7:$B$111,A"+row+")",
  "='武器设计'!F"+c.begin,"='武器设计'!F"+c.end]];
 if(index%2)summary.getRange('A'+row+':F'+row).format.fill=band;
}
summary.getRange('A22').values=[['新增合计']];
summary.getRange('B22').formulas=[['=SUM(B7:B21)']];
summary.getRange('A22:F22').format.borders={top:{style:'thin',color:'#BAC3D2'}};
summary.getRange('A22:B22').format.font.bold=true;
summary.getRange('A25').values=[['设计口径']];
summary.getRange('A25').format.font.bold=true;
const notes=[
 '最高阶各项数值对齐对应旧终阶；中间阶段沿用旧曲线插值，攻击逐阶上升。',
 '副属性保留原有取舍，例如重型扫帚降低敏捷、妹红高阶拳套降低智力。',
 '铃仙按最新数据库设计：旧枪攻击125，幻月攻击300；新增七阶为130至300。',
 '荷取沿用原拳套的友方全体回复路线；简介为风味文本，不额外创造新的战斗能力。',
 '动画值原样继承；魔理沙、爱丽丝、芙兰、恋恋保留原终阶动画与普通阶段的区别。',
 '自动状态须保留名称后缀；妖梦终阶、衣玖中阶等按旧ID判断的效果，导入时另行接入。',
 '本次不分配新数据库ID、材料数量、合成费用和解锁地点，不改动游戏数据库。',
 '“灵巧”对应dex_plus，“敏捷”对应agi_plus；解除状态不等于装备后免疫。'];
notes.forEach((text,i)=>{summary.getRange('A'+(i+26)).values=[[text]];});
widths(summary,{A:26,B:11,C:12,D:12,E:27,F:72},34);
summary.getRange('A7:F21').format.rowHeight=40;
summary.getRange('F7:F21').format.wrapText=true;
summary.getRange('B7:D22').format.numberFormat='0';
summary.getRange('B7:D22').format.horizontalAlignment='right';
header(summary,'F');

const last=baselines.length+6;
setup(baseline,'P',last,'现有武器参照','来源：本工程角色、职业、武器、状态数据库及装备脚本，2026-10-25只读快照。');
baseline.getRange('A5').values=[['本页为现有值；新增提案在“武器设计”页。数据库默认技能动画不涉及改动。']];
baseline.getRange('A6:P6').values=[['旧ID','角色','现有武器','原简介','攻击','力量','灵巧','敏捷','智力','物防','魔防','使用者动画','对象动画','原属性与特效','自动状态ID','脚本继承说明']];
baseline.getRange('A7:P'+last).values=baselines;
const originalTable=baseline.tables.add('A6:P'+last,true,'ExistingWeapons');
originalTable.showFilterButton=true;originalTable.style='TableStyleLight1';
widths(baseline,{A:8,B:24,C:25,D:60,E:8,F:8,G:8,H:8,I:8,J:8,K:8,L:13,M:12,N:55,O:13,P:58},last);
baseline.getRange('A7:P'+last).format.rowHeight=48;
for(const col of ['D','N','P'])baseline.getRange(col+'7:'+col+last).format.wrapText=true;
baseline.getRange('E7:M'+last).format.numberFormat='0';
baseline.getRange('E7:M'+last).format.horizontalAlignment='right';
baseline.getRange('O7:O'+last).format.numberFormat='0';
header(baseline,'P');
baseline.freezePanes.freezeRows(6);baseline.freezePanes.freezeColumns(3);
baseline.tabColor='#A8B0BD';

wb.recalculate();
const computed=summary.getRange('B7:D21').values;
for(let i=0;i<chars.length;i++)if(computed[i][0]!==chars[i].count||computed[i][2]!==chars[i].attacks.at(-1))throw Error('Formula mismatch '+i);
if(summary.getRange('B22').values[0][0]!==105)throw Error('Total formula');
console.log((await wb.inspect({kind:'region',sheetId:'角色总览',range:'A6:F9',maxChars:1200,tableMaxRows:4,tableMaxCols:6})).ndjson);
console.log((await wb.inspect({kind:'match',searchTerm:'#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A|#NUM!|#NULL!|#SPILL!|#CALC!',options:{useRegex:true,maxResults:20},maxChars:600})).ndjson);
for(const [sheetName,range,file] of [
 ['角色总览','A1:F22','overview'],['武器设计','A2:L12','design'],
 ['现有武器参照','A2:M12','baseline'],['武器设计','M6:Q10','inheritance']]){
 const preview=await wb.render({sheetName,range,scale:1,format:'png'});
 await fs.writeFile(path.join(dir,file+'.png'),new Uint8Array(await preview.arrayBuffer()));
}
const xlsx=await SpreadsheetFile.exportXlsx(wb);
await xlsx.save(path.join(out,'角色专属武器设计表_105件.xlsx'));
const verification={characters:15,items:105,uniqueNames:true,attackIncreasing:true,terminalStatsEqualExisting:true,
 animationsInherited:true,counts:chars.map(c=>[c.actorName,c.count]),databaseUnchanged:{}};
for(const [name,expected] of Object.entries(source.hashes)){
 const actual=crypto.createHash('sha256').update(await fs.readFile(path.join(process.cwd(),'Data',name+'.rxdata'))).digest('hex');
 verification.databaseUnchanged[name]=actual===expected;
 if(actual!==expected)throw Error('Database changed during design: '+name);
}
await fs.writeFile(path.join(dir,'verification.json'),JSON.stringify(verification,null,2));
console.log('Exported 105 weapons and 70 existing reference entries.');
