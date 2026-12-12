// Bake the poses into a fixed-pivot atlas. Rig landmarks share the first reference coordinate system.
// node motion.cjs packed.png output.png  (requires @napi-rs/canvas)
const fs = require('node:fs')
const {createCanvas,loadImage} = require('@napi-rs/canvas')
const w=192,h=272, cn=createCanvas(8*w,6*h), g=cn.getContext('2d')
const rad=Math.PI/180
async function build() {
  const src=await loadImage(process.argv[2])
  const plain=(r,c,x=0,y=0)=>g.drawImage(src,c*w,r*h,w,h,x,y,w,h)
  function part(r,c,path,x,y,a=0,dx=0,dy=0) {
    const X=v=>Math.round((v-80)*1.09+96)
    const Y=v=>Math.round(v*1.09+4)
    g.save()
    g.translate(X(x)+Math.round(dx*1.09),Y(y)+Math.round(dy*1.09))
    g.rotate(a*rad)
    g.translate(-X(x),-Y(y))
    g.beginPath()
    for(let i=0;i<path.length;i+=2)g.lineTo(X(path[i]),Y(path[i+1]))
    g.closePath()
    g.clip()
    plain(r,c)
    g.restore()
  }
  // Keep soles level during stance, then roll onto the toes during the swing.
  function leg(row,col,thigh,boot,x,y,angle,dy,ax,ay,roll) {
    part(row,col,thigh,x,y,angle,0,dy)
    const u=ax-x,v=ay-y, a=angle*rad
    const dx=u*Math.cos(a)-v*Math.sin(a)-u
    const lift=u*Math.sin(a)+v*Math.cos(a)-v
    part(row,col,boot,ax,ay,roll,dx,lift+dy)
  }
  function front(t){
    const f=[1,.5,0,-.5,-1,-.85,0,.85]
    const lift=[0,0,0,0,0,5,10,5]
    const q=(t+4)%8
    const y=[1,2,-2,-3][t%4], sway=[0,-1,-1,0,0,1,1,0][t]
    const arm=[1,.81,.16,-.56,-1,-.8,-.12,.58][t]
    // Far sleeve, leg with dark thigh strap, near leg with pouch.
    part(1,2,[96,115,103,105,150,114,148,177,122,176,107,149,101,140,98,129],103,116,19-21*arm,0,y)
    leg(1,2,[75,152,97,148,110,151,130,192,110,201,84,203,80,167],
      [87,199,110,191,131,196,139,237,77,237],88,154,16-21*f[q],y-lift[q],103,197,15-17*f[q])
    leg(1,2,[59,145,86,154,80,166,77,181,64,204,34,195,27,185,47,158],
      [33,183,48,193,65,194,70,231,24,233],69,153,-22-25*f[t],y-lift[t],51,195,-8-12*f[t])
    // Jacket and utility belt.
    part(1,2,[55,90,99,86,108,102,101,111,106,134,101,140,103,157,95,158,77,161,63,158,55,155,60,139,57,130,49,116],80,147,0,sway,y)
    part(1,2,[52,103,61,104,70,115,62,126,59,136,49,143,40,169,18,179,15,119],55,116,-26+25*arm,sway,y)
    part(1,2,[0,0,160,0,160,97,100,96,90,102,75,101,56,96,0,93],80,85,0,0,y)
  }
  function rear(t){
    const f=[1,.5,0,-.5,-1,-.85,0,.85],q=(t+4)%8
    const lift=[0,0,0,0,0,7,12,6]
    const y=[1,2,-2,-3][t%4], sway=[0,-1,-1,0,0,1,1,0][t]
    const arm=[1,.81,.16,-.56,-1,-.8,-.12,.58][t]
    part(4,0,[30,109,48,110,53,107,58,111,57,129,51,144,49,177,20,174],53,115,-14-23*arm,2,y)
    leg(4,2,[52,146,73,145,82,160,79,175,70,201,34,191,17,186],
      [34,181,50,191,64,197,65,231,14,233],68,155,-21-21*f[q],y-lift[q],51,193,-10-10*f[q])
    leg(3,0,[73,148,101,149,106,163,107,185,114,203,81,205,79,170],
      [81,196,109,196,130,219,117,237,76,237],91,154,6-21*f[t],y-lift[t]-3,94,201,2-8*f[t])
    part(4,0,[55,87,110,87,108,100,99,109,96,123,100,142,103,148,103,164,93,164,86,158,69,155,55,160,52,144,59,139,54,121],80,142,0,sway,y)
    part(4,0,[94,108,106,107,115,111,145,137,138,178,114,173,111,147,100,143,92,128],103,117,24+23*arm,sway,y)
    part(4,0,[0,0,160,0,160,96,106,99,86,96,65,101,44,94,0,94],80,85,0,0,y)
  }
  for(let r=0;r<6;r++)for(let t=0;t<8;t++){
    g.save()
    g.translate(t*w,r*h)
    g.beginPath()
    g.rect(0,0,w,h)
    g.clip()
    if(r%3===0){
      const y=[0,0,-1,-2,-2,-1,0,0][t]
      g.drawImage(src,0,r*h,w,158,0,y,w,158)
      g.drawImage(src,0,r*h+158,w,h-158,0,158+y,w,h-158-y)
    } else if(r===1)front(t)
    else if(r===4)rear(t)
    else {
      const steps=r===2?[0,1,3,3,4,4,2,2]:[1,0,3,3,2,5,4,4]
      plain(r,steps[t],0,[2,4,1,-3,-5,-1,3,0][t])
    }
    g.restore()
  }
  fs.writeFileSync(process.argv[3],cn.toBuffer('image/png'))
}
build()
