const fs=require('fs'), cp=require('child_process')
const colors={
 k:'342139',l:'493149',p:'805275',v:'956399',h:'c098b4',w:'fff0dc',c:'f5dfcd',d:'d7b9b6',e:'9b7885',u:'675069',
 o:'f5742c',a:'ffa049',r:'d85d25',b:'963238',y:'ffda55',g:'e39a34',j:'fff695',s:'ffd09d',f:'fca663',x:'fa8762',z:'b84c47',
 t:'67cebc',m:'368b91',n:'aff3d2',q:'404067',i:'fffcf2',D:'ad877f',P:'533761',F:'e99b6c'
}
const pal=Object.fromEntries(Object.entries(colors).map(([k,c])=>[k,Buffer.from(c+'ff','hex')]))
const W=48,H=56,all=[]
let grid
function put(x,y,c){if(c=='.'||c==' ')return;if(!pal[c])throw c;if(y<0||y>=H||x<0||x>=W)throw [x,y];grid[y][x]=c}
function paint(X,Y,art,swap={}){art.trimEnd().split('\n').forEach((s,y)=>[...s].forEach((c,x)=>put(X+x,Y+y,swap[c]||c)))}
function bar(x,X,y,c){for(let q=x;q<=X;q++)put(q,y,c)}
function line(x,y,X,Y,r,c){let n=Math.max(Math.abs(X-x),Math.abs(Y-y),1)
for(let j=0;j<=n;j++) {let a=Math.round(x+(X-x)*j/n),b=Math.round(y+(Y-y)*j/n)
for(let dy=-r;dy<=r;dy++){let w=r-(Math.abs(dy)==r&&r>=2?1:0);bar(a-w,a+w,b+dy,c)}}}
const S=4,sw=W*S,sh=H*S,R=Math.round
const heads=[99,99,94,91,90,99].map((w,i)=>({w,b:cp.execFileSync('magick',[__dirname+'/head'+i+'.png','-depth','8','rgba:-'])}))
const boots=[
['.kkkk.','.kqqk.','.kcck.','.kork.','kwwwwk','kdcwck','kkkkkk'],
['.kkkk','.kqqk','.kcck','.koook','klkwwwk','kdcwcck','kkkkkkk'],
['.kkkk','.kqqk','.kcck','.koook','klkkwwk','kedcwwwk','kkkkkkkk'],
['.kkkk','.kqqk','.kcdk','.korok','kllldk','klqqlk','kkkkkk'],
['.kkkk','.kqqk','.kcck','.krrk','klqqlk','kllllk','kkkkkk']
].map(rows=>rows.join('\n'))
function render(d,i,walk){
grid=Array.from({length:H},()=>Array(W).fill('.'))
let A=d*Math.PI/4,fx=Math.sin(A),fy=Math.cos(A),x=24,phase=i%4, bob=walk?[0,0,-1,-1][phase]:[0,0,0,-1,-1,0,0,0][i],y=33+bob
function pos(s,f,lateral,cy,depth=.61){return [x+R(fx*f-fy*s*lateral),cy+R((fy*f+fx*s*lateral)*depth)]}
let leg=s=>{
let t=(i+(s==1?0:4))%8
let f=walk?[5,2.5,0,-2.5,-5,-4.5,0,4.5][t]:0
let lift=walk?[0,0,0,0,0,1,3,2][t]:0
let [a,b]=pos(s,f,3.6,49-lift,.60)
let [h,j]=pos(s,0,3,y+2,.28)
let [k,l]=pos(s,walk?[3,2,1,0,-1,1,3,4][t]:0,3.6,39+Math.min(bob,0)-R(lift*.75),.41)
let shadow=(s==-1 && d>0&&d<4)
let shad=shadow?{w:'c',c:'d',d:'e',o:'r',r:'b',q:'l'}:{}
line(h,j,k,l,3,'k');line(k,l,a,b-6,2,'k')
line(h,j,k,l,2,shadow?'d':'c');line(k,l,a,b-6,1,shadow?'e':'d')
line(h,j,k,l,1,shadow?'c':'w')
line(k,l,a,b-7,0,shadow?'d':'c')
paint(a-3,b-6,boots[d],shad)
if(lift&&d==4)paint(a-2,b-2,`quuq
kllk`)
}
let arm=s=>{
let t=(i+(s==1?0:4))%8
let f=walk?[-4,-3,-.5,2.5,4,3,.5,-2.5][t]:0
let [a,b]=pos(s,f*1.33+.75,8,y+4-R(Math.abs(f)*.34),.26)
let [m,n]=pos(s,f*.72,7,y-3,.19)
let [h,j]=pos(s,0,5,y-5,.18)
let shadow=s==-1&&d>0&&d<4
line(h,j,m,n,3,'k');line(m,n,a,b,2,'k')
line(m,n,a,b,1,shadow?'f':'s')
paint(a-2,b-1,`.kykk
kquuk
klllk
.kkk`,shadow?{u:'l',y:'g'}:{})
paint(m-4,n-4,`...kkk
..kaook
.kaooook
.koowwok
koowowwok
koowwoork
.krooorrk
.krrbbkk
..kkkk`,shadow?{o:'r',a:'o',r:'b',w:'d'}:{})
}
if(d!==0&&d!==4)arm(-1)
let reverse=walk&&((d==1&&[4,5].includes(i))||(d==3&&[0,1].includes(i)))
if(reverse){leg(1);leg(-1)}else {leg(-1);leg(1)}
paint(x-6,y-11,`..kkkkkkkk
.kppppppppk
kppppppppppk
.kkkkkkkkkk`)
if(d<=2){
let off=[0,1,1][d]
paint(x-7+off,y-10,`..kkkkkkkkkk
.kvpvkkfskpvk
.kPppvkkkvppk
..kkPkqqqkPkk
..kaokvvvkook
..kookvqqkoak
..krokqqqkork
..kbrkssskrbk
..kkkllllkkk
..kqqkyyykqqk
..kllkykykllk
..kddkyyykcck
..kcwwwwwwcck`)
if(d>0)paint(x-7,y-6,`.kkk
kroo
kroo
kbrk
kllk
kygk
korb
korbk
krbbk
.kkk`)
}else{
paint(x-7-(d==3?1:0),y-10,`..kkkkkkkkkk
.kpvvvvvvvppk
.kPpppppppPPk
..kkoooaookk
.kroowwwwoork
.kroowooowwrk
.krowwowwwork
.krowwwwoorrk
.krroooorrrbk
..kbbrrrbbbk
..kllkggkllk
..kqqkllkqqk
..kdccdcdcdk`)
}
if(d===0||d===4)arm(-1)
arm(1)
let res=Buffer.alloc(sw*sh*4)
for(let v=0;v<sh;v++)for(let u=0;u<sw;u++){
let p=pal[grid[v>>2][u>>2]]
if(p)p.copy(res,(v*sw+u)*4)
}
let head=heads[!walk&&i===6&&d===0?5:d], ox=R(96-head.w/2)+[0,3,5,3,0][d],oy=4*4+1+bob*4+(walk?[0,1,1,0][phase]:[0,-2,-3,-1,1,-1,0,0][i])
for(let z=0;z<head.b.length;z+=4){
let u=(z/4)%head.w,v=Math.floor(z/(head.w*4))
if(head.b[z+3]>127)res.writeUInt32LE(head.b.readUInt32LE(z),4*((oy+v)*sw+ox+u))
}
return res
}
function flip(b){let a=Buffer.alloc(b.length)
for(let y=0;y<sh;y++)for(let x=0;x<sw;x++)a.writeUInt32LE(b.readUInt32LE((y*sw+x)*4),(y*sw+sw-1-x)*4)
return a}
let atlas=Buffer.alloc(sw*sh*4*128)
for(let row=0;row<16;row++)for(let i=0;i<8;i++){
let d=row%8
let frame=d>4?flip(all[(row-d+8-d)*8+(row>=8?(i+4)%8:i)]):render(d,i,row>=8)
all.push(frame)
for(let v=0;v<sh;v++)frame.copy(atlas,4*((row*sh+v)*sw*8+i*sw),v*sw*4,(v+1)*sw*4)
}
cp.execFileSync("magick",["-size","1536x3584","-depth","8","rgba:-","-strip","PNG32:"+process.argv[2]],{input:atlas})
