// DEV-021 evidence: Chromium draws a canvas sized to whole device pixels 1:1 (0 misplaced edges) when image-rendering is pixelated
// and the emulated device size is whole pixels; e.g. 412x915 at 2.625 (= 1081.5 x 2401.9) resamples the page. Run from game/: node <this file>.
const {chromium}=require('playwright');const {PNG}=require('pngjs');
(async()=>{const b=await chromium.launch({args:['--use-angle=swiftshader','--enable-unsafe-swiftshader']});
const vps=[[408,912,2.625],[392,872,2.75],[416,920,2.625],[412,915,2.625],[412,916,2.625],[393,872,2.75]];
for(const mode of ['exact']){let tot=0,rep=[];
for(const [W,H,dpr] of vps){
const p=await (await b.newContext({viewport:{width:W,height:H},deviceScaleFactor:dpr})).newPage();
await p.setContent(`<style>html,body{margin:0}canvas{display:block;image-rendering:pixelated}</style><canvas id=c></canvas><script>
const r=devicePixelRatio,w=Math.floor(innerWidth*r),h=Math.floor(innerHeight*r),c=document.getElementById('c');c.width=w;c.height=h;
const f=v=>'${mode}'=='ceil64'?Math.ceil(v*64)/64:'${mode}'=='floor64'?Math.floor(v*64)/64:'${mode}'=='round64'?Math.round(v*64)/64:v;
c.style.width=f(w/r)+'px';c.style.height=f(h/r)+'px';
const g=c.getContext('2d');for(let y=0;y<h;y+=4)for(let x=0;x<w;x+=4){g.fillStyle=((x+y)/4)%2?'#fff':'#000';g.fillRect(x,y,4,4)}</script>`);
await p.waitForTimeout(150);const png=PNG.sync.read(await p.screenshot({scale:'device'}));
const [cw,ch]=await p.evaluate(()=>[c.width,c.height]);let bad=0;
for(let y=0;y+1<Math.min(ch,png.height);y++)for(let x=0;x<Math.min(cw,png.width);x+=7){const i=(y*png.width+x)*4,j=((y+1)*png.width+x)*4;const edge=png.data[i]!==png.data[j];if(edge!==((y%4)==3))bad++;}
for(let x=0;x+1<Math.min(cw,png.width);x++)for(let y=0;y<Math.min(ch,png.height);y+=7){const i=(y*png.width+x)*4,j=(y*png.width+x+1)*4;const edge=png.data[i]!==png.data[j];if(edge!==((x%4)==3))bad++;}
rep.push(`${dpr}:${bad}`);tot+=bad;await p.close();}
console.log(mode,tot,rep.join(' '));}
await b.close();})();
