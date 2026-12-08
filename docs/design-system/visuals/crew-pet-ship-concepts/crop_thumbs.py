import sys
from PIL import Image
R=sys.argv[1]; O=sys.argv[2]
C={
'c1-pilot':[('c1',(555,30,750,485))],
'c2-scout-wren':[('c2',(555,30,750,485))],
'c3-assault-dax':[('c3',(540,30,760,470))],
'c4-engineer-mio':[('c4',(555,30,750,485))],
'c5-medic-haru':[('c5',(555,30,750,485))],
'c6-negotiator-sage':[('c6',(550,30,760,485))],
'set01-pets-momo-bram-luma':[('momo',(30,150,440,620)),('bram',(450,140,990,610)),('luma',(1000,130,1440,670))],
'set02-ships-sparrow-mastodon-halo':[('sparrow',(20,200,420,600)),('mastodon',(420,130,1000,570)),('halo',(920,180,1440,580))],
'set03-pets-tiko-pipkin-nyx':[('tiko',(10,140,460,620)),('pipkin',(500,140,940,620)),('nyx',(930,140,1448,600))],
'set04-ships-needle-hearth-crescent':[('needle',(0,200,500,560)),('hearth',(430,130,960,555)),('crescent',(900,150,1448,560))],
'set05-dark-lumiel-moston-kaen-aetherwhale-voltcaravan-oraclering':[('lumiel',(20,170,360,450)),('moston',(580,180,905,450)),('kaen',(1130,180,1460,450)),('aetherwhale',(0,490,590,780)),('voltcaravan',(580,500,1100,780)),('oraclering',(1090,490,1672,780))],
'set06-dark-lumis-niol-morpin-nomad-oseon-arka':[('lumis',(30,170,300,420)),('niol',(450,170,720,430)),('morpin',(870,160,1130,430)),('nomad',(20,490,500,735)),('oseon',(520,490,1020,735)),('arka',(1030,490,1510,735))],
'set07-dark-unlabeled-frog-robodog-wingcat-whale-cargo-ring':[('frog',(130,170,560,460)),('robodog',(560,120,1130,470)),('wingcat',(1120,90,1560,460)),('whale7',(150,540,600,840)),('cargo7',(560,560,1110,840)),('ring7',(1110,520,1672,840))],
'set08-warm-unlabeled-goggle-beast-griffin-robocat-airship-cargo-moth':[('gogglebeast',(250,80,650,410)),('griffin',(650,60,1080,410)),('robocat',(1080,90,1460,410)),('airship',(0,420,540,850)),('cargo8',(500,490,1110,800)),('moth',(1090,450,1672,820))],
'set09-dark-beep3-lumip-nexer-soleia-gravrig-vaylis':[('beep3',(20,150,330,420)),('lumip',(600,140,870,420)),('nexer',(1100,150,1440,420)),('soleia',(0,480,580,770)),('gravrig',(560,480,1130,760)),('vaylis',(1140,470,1672,760))],
'set10-dark-skip-glim-teragon-serenity-dreadmine-biodome':[('skip',(40,170,370,450)),('glim',(600,170,880,450)),('teragon',(1120,170,1440,450)),('serenity',(0,495,570,760)),('dreadmine',(580,480,1120,760)),('biodome',(1110,460,1672,745))],
'set11-warm-moku-neo-kalen-caravan01':[('moku',(0,140,390,420)),('neo',(590,140,900,440)),('kalen',(1130,140,1460,450)),('caravan01',(250,430,1170,900))],
'set12-warm-hoa-tork-nebl-lighthouse-drifter':[('hoa',(30,180,290,540)),('tork',(300,180,540,540)),('nebl',(550,180,790,540)),('lighthouse',(800,180,1460,610))],
}
for f,items in C.items():
    im=Image.open(f'{R}/{f}.png').convert('RGB')
    for n,b in items:
        c=im.crop(b); w=360 if c.width>c.height*1.3 else 240
        if c.width>w: c=c.resize((w,round(c.height*w/c.width)),Image.LANCZOS)
        c.save(f'{O}/{n}.webp',quality=82)
