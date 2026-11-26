const fs=require('fs'),zlib=require('zlib'),assert=require('assert');
const swf=fs.readFileSync('build/get-my-roof-remaster.swf');
const body=zlib.inflateSync(swf.subarray(8));
let p=Math.ceil((5+4*(body[0]>>3))/8)+4;
const bitmaps=new Map(),sprites=new Map();
while(p<body.length){const h=body.readUInt16LE(p);p+=2;let n=h&63;if(n===63){n=body.readUInt32LE(p);p+=4;}const d=body.subarray(p,p+n);p+=n;if((h>>6)===21)bitmaps.set(d.readUInt16LE(0),d.subarray(2));if((h>>6)===39)sprites.set(d.readUInt16LE(0),d);}
for(const [symbol,bitmap,name]of[[1148,33000,'background'],[1193,33002,'homeowner'],[1237,33004,'title'],[1235,33006,'background-clear-sky']]){
 assert(bitmaps.get(bitmap)?.equals(fs.readFileSync('remaster/assets/main-menu/'+name+'-v1.png')),'Menu image differs: '+name);
 assert.equal(sprites.get(symbol)?.readUInt16LE(2),1,'Menu art must be a static one-frame sprite: '+name);
}
const source=fs.readFileSync('remaster/scripts/com/getoffmyroof/screens/MainScreen.as','utf8');
assert(source.includes('new fog.as3.FogDevAssets_MiniLogoClass()'),'Main Menu must use the cloud-free native backdrop');
assert(!source.includes('refreshMenuArt'),'Menu must not retain removed asynchronous art calls');
console.log('Four menu PNGs are embedded unchanged as native, static SWF assets.');
