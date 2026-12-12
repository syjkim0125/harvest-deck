const {createCanvas,loadImage}=require('@napi-rs/canvas')
const {spawn}=require('node:child_process')
async function render(){
  const image=await loadImage(process.argv[2]), w=192,h=272
  const cn=createCanvas(w*3,h*2),g=cn.getContext("2d")
  const ff=spawn("ffmpeg",["-v","error","-y","-f","rawvideo","-pix_fmt","rgba","-s","576x544","-framerate","20","-i","-","-filter_complex","split[u][v];[u]palettegen=stats_mode=diff[p];[v][p]paletteuse=dither=bayer:bayer_scale=4","-loop","0",process.argv[3]],{stdio:["pipe","inherit","inherit"]})
  for(let n=0;n<48;n++){
    g.fillStyle='#273e50'
    g.fillRect(0,0,576,544)
    for(let row=0;row<6;row++){
      const action=row%3,x=w*action,y=row>=3?h:0,frame=Math.floor(n*[1,4,5][action]/6)%8
      g.beginPath()
      g.ellipse(x+96,y+249,47,10,0,0,2*Math.PI)
      g.fillStyle='#17283b'
      g.fill()
      g.drawImage(image,frame*w,row*h,w,h,x,y,w,h)
    }
    if(!ff.stdin.write(cn.data()))await new Promise(done=>ff.stdin.once("drain",done))
  }
  ff.stdin.end()
}
render()
