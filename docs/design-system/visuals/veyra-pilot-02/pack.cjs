// Full-scale sprite import for IMG_6754.jpeg. Requires Node 18+ and ImageMagick 7.
const {execFileSync: run}=require('node:child_process')
const fs=require('node:fs')
const assert=require('node:assert/strict')
const input=process.argv[2], output=process.argv[3]
const bytes=fs.readFileSync(input)
assert.equal(require('node:crypto').createHash('sha256').update(bytes).digest('hex'),'f7a7a236064a07f81db5f056d86283152fc0e22ce94b16faac75a6de18245cd4')
const raw=run('magick',[input,'-depth','8','rgba:-'],{maxBuffer:12000000})
const W=192,H=272
// Discard the page margins and labels. Find enclosed white gaps separately so
// bright areas inside the helmet and the trousers retain their original colors.
function take(row,col){
  const x0=col*256+32, top=row*256, w=W, h=row===0?260:256
  let pixels=Buffer.alloc(w*h*4), shade=[]
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    let i=y*w+x, j=((top+y)*1536+x0+x)*4
    raw.copy(pixels,i*4,j,j+4)
    shade[i]=row===1&&y<9?255:Math.min(raw[j],raw[j+1],raw[j+2])
  }
  let matte=new Uint8Array(w*h)
  for(let p=0;p<w*h;p++){
    if(matte[p]||shade[p]<211)continue
    let s=[p],white=0
    matte[p]=1
    for(let i=0;i<s.length;i++){
      let k=s[i]

      if(shade[k]>=249)white++
      for(let n of [k-1,k+1,k-w,k+w])if(!matte[n]&&shade[n]>=211){matte[n]=1;s.push(n)}
    }
    if(p===0 || (Math.floor(p/w)>138 && white>=4 && white/s.length>0.20)){
      for(let n of s)matte[n]=2
    }
  }
  // Fractional coverage only on the exterior fringe. Interior highlights are untouched.
  for(let i=0;i<w*h;i++){
    if(matte[i]===2){pixels.writeUInt32LE(0,i*4);continue}
    if(![i+1,i-1,i+w,i-w].some(j=>matte[j]===2))continue
    const a=Math.min(1,(255-shade[i])/193)
    for(let k=0;k<3;k++)pixels[4*i+k]=Math.max(0,Math.round(255-(255-pixels[4*i+k])/a))
    pixels[4*i+3]=Math.round(255*a)
  }
  return {pixels,w,h}
}
const atlas=Buffer.alloc(6*W*6*H*4)
const topOffset=[0,4,6,3,2,5]
for(let r=0;r<6;r++)for(let c=0;c<6;c++){
  const {pixels,w,h}=take(r,c)
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    let i=(w*y+x)*4
    if(!pixels[i+3])continue
    let u=x,v=y+topOffset[r]
    assert(u>=0&&v>=0&&u<W&&v<H)
    if(r<2)u=W-1-u
    pixels.copy(atlas,4*((r*H+v)*W*6+c*W+u),i,i+4)
  }
}
run('magick',['-size','1152x1632','-depth','8','rgba:-','-strip','PNG32:'+output],{input:atlas})
