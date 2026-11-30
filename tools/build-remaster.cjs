// Keep linked button objects alive for existing scripts, but collapse their
// placements to zero scale so they have no visible art or clickable area.
const fs = require('fs');
const zlib = require('zlib');
const {spawnSync} = require('child_process');
const input = fs.readFileSync('source/get-my-roof.swf');
const body = zlib.inflateSync(input.subarray(8));
const hidden = new Set([353,347,349,335]);
const changes=[];
function matrixEnd(b,start){let bit=start*8;const read=n=>{let v=0;while(n--) {v=v*2+((b[bit>>3]>>(7-bit%8))&1);bit++;}return v;};if(read(1)){const n=read(5);read(n);read(n);}if(read(1)){const n=read(5);read(n);read(n);}const n=read(5);read(n);read(n);return Math.ceil(bit/8);}
function bits(s){while(s.length%8)s+='0';return Buffer.from(s.match(/.{8}/g).map(x=>parseInt(x,2)));}
const zeroMatrix=bits('1'+'00001'+'0'+'0'+'0'+'00001'+'0'+'0');
function tag(code,data){const h=Buffer.alloc(data.length<63?2:6);h.writeUInt16LE((code<<6)|Math.min(63,data.length));if(data.length>=63)h.writeUInt32LE(data.length,2);return Buffer.concat([h,data]);}
function patchTags(b,start=0,parent=0){const parts=[b.subarray(0,start)];let p=start;while(p<b.length){const h=b.readUInt16LE(p);p+=2;const code=h>>6;let len=h&63;if(len===63){len=b.readUInt32LE(p);p+=4;}let data=b.subarray(p,p+len);p+=len;
 if(code===39)data=patchTags(data,4,data.readUInt16LE(0));
 if(code===9)data=Buffer.from([0x16,0x1b,0x22]);
 if(code===26&&(data[0]&2)&&(data[0]&4)){const id=data.readUInt16LE(3);if(hidden.has(id)){const end=matrixEnd(data,5);changes.push({parent,characterId:id,depth:data.readUInt16LE(1)});data=Buffer.concat([data.subarray(0,5),zeroMatrix,data.subarray(end)]);}}
 parts.push(tag(code,data));}return Buffer.concat(parts);}
const rectBits=5+4*(body[0]>>3),start=Math.ceil(rectBits/8)+4;
const patched=patchTags(body,start);
// SWF stage RECT: 960 x 540 pixels, in twips; preserve FPS and frame count.
const stageRect=bits('10000'+[0,19200,0,10800].map(v=>v.toString(2).padStart(16,'0')).join(''));
const result=Buffer.concat([stageRect,patched.subarray(Math.ceil(rectBits/8))]);
for(const id of hidden)if(!changes.some(x=>x.characterId===id))throw Error('No placement patched for '+id);
const header=Buffer.from(input.subarray(0,8));header.writeUInt32LE(result.length+8,4);
fs.mkdirSync('build',{recursive:true});
fs.writeFileSync('build/get-my-roof-remaster.swf',Buffer.concat([header,zlib.deflateSync(result)]));
fs.writeFileSync('build/menu-changes.json',JSON.stringify({hiddenButtons:{353:'Credits',347:'Add This Game to Your Website',349:'Play More Games',335:'Play More Games (pause/results)'},placements:changes},null,2)+'\n');
console.log('Built remaster; collapsed '+changes.length+' button placements.');
require('./weapon-swf-assets.cjs').patchFile('build/get-my-roof-remaster.swf');
const jar = process.env.FFDEC_JAR || 'C:/Program Files (x86)/FFDec/ffdec.jar';
if(!fs.existsSync(jar))throw Error('Set FFDEC_JAR to the installed JPEXS ffdec.jar path.');
const importRoot='build/import-scripts';
fs.cpSync('remaster/scripts',importRoot,{recursive:true});
const playerSource=importRoot+'/com/getoffmyroof/rendering/PlayerRenderer.as';
const atlasBase64=fs.readFileSync('remaster/assets/player/player-atlas.png').toString('base64');
fs.writeFileSync(playerSource,fs.readFileSync(playerSource,'utf8').replace('__PLAYER_ATLAS_BASE64__',atlasBase64));
const pigeonSource=importRoot+'/com/getoffmyroof/rendering/PigeonRenderer.as';
fs.writeFileSync(pigeonSource,fs.readFileSync(pigeonSource,'utf8').replace('__PIGEON_ATLAS_BASE64__',fs.readFileSync('remaster/assets/pigeon-bomber/combined-pigeon-atlas.png').toString('base64')));
if(fs.existsSync('build/get-my-roof-fixed.swf'))fs.unlinkSync('build/get-my-roof-fixed.swf');
const bossSource=pigeonSource;
fs.writeFileSync(bossSource,fs.readFileSync(bossSource,'utf8').replace('__BOSS_ATLAS_BASE64__',fs.readFileSync('remaster/assets/boss-soldier/combined-boss-atlas.png').toString('base64')));
fs.writeFileSync(bossSource,fs.readFileSync(bossSource,'utf8').replace('__WIDE_BOSS_ATLAS_BASE64__',fs.readFileSync('remaster/assets/boss-bomber/combined-wide-boss-atlas.png').toString('base64')));
const hudSource=importRoot+'/com/getoffmyroof/rendering/PlayerUIRenderer.as';
const rewardBadgeAssets = [
  ['__ACHIEVEMENT_EARNED_BASE64__','achievement-earned-v1.png'],
  ['__ACHIEVEMENT_LOCKED_BASE64__','achievement-locked-v1.png'],
  ['__LEVEL_MEDAL_BASE64__','level-medal-v1.png'],
  ['__ACHIEVEMENT_EARNED_COMPACT_BASE64__','achievement-earned-45-v1.png'],
  ['__ACHIEVEMENT_LOCKED_COMPACT_BASE64__','achievement-locked-45-v1.png'],
  ['__LEVEL_MEDAL_COMPACT_BASE64__','level-medal-32-v1.png'],
  ['__LEVEL_MEDAL_HIGHLIGHT_BASE64__','level-medal-36-v1.png']
];
let hudScript=fs.readFileSync(hudSource,'utf8');
hudScript=hudScript.replace('__LEVEL_LOADING_ART_BASE64__',fs.readFileSync('remaster/assets/hud/level-loading-v1.jpg').toString('base64'));
for(const [token,name] of rewardBadgeAssets) {
  hudScript=hudScript.replace(token,fs.readFileSync('remaster/assets/hud/'+name).toString('base64'));
}
fs.writeFileSync(hudSource,hudScript);
fs.writeFileSync(hudSource,fs.readFileSync(hudSource,'utf8').replace('__POINTS_COIN_BASE64__',fs.readFileSync('remaster/assets/hud/points-coin.png').toString('base64')));
fs.writeFileSync(hudSource,fs.readFileSync(hudSource,'utf8').replace('__HUD_HEART_BASE64__',fs.readFileSync('remaster/assets/hud/heart-v1.png').toString('base64')).replace('__HUD_WETNAP_BASE64__',fs.readFileSync('remaster/assets/hud/wetnap-v1.png').toString('base64')).replace('__HUD_HEART_SMALL_BASE64__',fs.readFileSync('remaster/assets/hud/heart-small-v1.png').toString('base64')).replace('__HUD_WETNAP_SMALL_BASE64__',fs.readFileSync('remaster/assets/hud/wetnap-small-v1.png').toString('base64')));
fs.writeFileSync(hudSource,fs.readFileSync(hudSource,'utf8').replace('__HUD_ICONS_BASE64__',fs.readFileSync('remaster/assets/hud/icons/hud-icons-128-v1.png').toString('base64')).replace('__HUD_ICONS_SMALL_BASE64__',fs.readFileSync('remaster/assets/hud/icons/hud-icons-32-v1.png').toString('base64')));
const mainScreenSource=importRoot+'/com/getoffmyroof/screens/MainScreen.as';
const menuButtonArt=fs.readFileSync('remaster/assets/main-menu/menu-animation-atlas-v1.png').toString('base64');
fs.writeFileSync(mainScreenSource,fs.readFileSync(mainScreenSource,'utf8').replace('__MENU_BUTTON_ART_BASE64__',menuButtonArt));
const failureScreenSource=importRoot+'/com/getoffmyroof/screens/LevelFailedScreen.as';
const roofOverrunArt=fs.readFileSync('remaster/assets/hud/roof-overrun-v1.png').toString('base64');
fs.writeFileSync(failureScreenSource,fs.readFileSync(failureScreenSource,'utf8').replace('__ROOF_OVERRUN_BASE64__',roofOverrunArt));
const compiled=spawnSync('java',['-jar',jar,'-onerror','abort','-importScript','build/get-my-roof-remaster.swf','build/get-my-roof-fixed.swf',importRoot],{encoding:'utf8'});
fs.writeFileSync('docs/runtime-fix-build.log',(compiled.stdout||'')+(compiled.stderr||''));
if(compiled.error||compiled.status!==0||!fs.existsSync('build/get-my-roof-fixed.swf'))throw compiled.error||Error('Runtime patch compilation failed; see docs/runtime-fix-build.log');
const fontResult=spawnSync('java',['-cp',jar,'tools/EmbedHudFont.java','build/get-my-roof-fixed.swf','build/get-my-roof-remaster.swf',process.env.HUD_FONT_PATH||'C:/Windows/Fonts/arialbd.ttf'],{encoding:'utf8'});
if(fontResult.status!==0)throw Error('HUD font embedding failed: '+fontResult.stderr);
console.log(fontResult.stdout.trim());
require('./weapon-swf-assets.cjs').patchMenuArtwork('build/get-my-roof-remaster.swf');
console.log('Applied direct-to-menu startup with duplicate initialization guard.');
