import re,sys
import os
D=os.path.dirname(os.path.abspath(__file__))+'/'
AL='0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ'
OP={'lda':dict(i=0xA9,z=0xA5,zx=0xB5,a=0xAD,ax=0xBD,ay=0xB9,iy=0xB1),'sta':dict(z=0x85,zx=0x95,a=0x8D,ax=0x9D,ay=0x99,iy=0x91),
'ldx':dict(i=0xA2,z=0xA6,a=0xAE),'stx':dict(z=0x86,a=0x8E),'ldy':dict(i=0xA0,z=0xA4),'sty':dict(z=0x84,a=0x8C),'adc':dict(i=0x69,z=0x65,ay=0x79,ax=0x7D),'sbc':dict(i=0xE9,z=0xE5),
'cmp':dict(i=0xC9,z=0xC5),'cpx':dict(i=0xE0,z=0xE4),'cpy':dict(i=0xC0,z=0xC4),'and':dict(i=0x29,z=0x25),'ora':dict(i=0x09,z=0x05),'eor':dict(i=0x49,z=0x45),
'inc':dict(z=0xE6,zx=0xF6,a=0xEE),'asl':dict(A=0x0A),'dec':dict(z=0xC6,a=0xCE),'lsr':dict(A=0x4A,z=0x46),'ror':dict(A=0x6A,z=0x66),'bit':dict(z=0x24,a=0x2C),'jmp':dict(a=0x4C),'jsr':dict(a=0x20)}
IM=dict(iny=0xC8,inx=0xE8,dex=0xCA,dey=0x88,pha=0x48,pla=0x68,txa=0x8A,tax=0xAA,tya=0x98,tay=0xA8,clc=0x18,sec=0x38,rts=0x60)
BR=dict(bpl=0x10,bmi=0x30,bcc=0x90,bcs=0xB0,bne=0xD0,beq=0xF0)
def tile(rows):
    lo=[sum((int(c)&1)<<(7-i) for i,c in enumerate(r)) for r in rows];hi=[sum((int(c)>>1)<<(7-i) for i,c in enumerate(r)) for r in rows];return lo+hi
T=tile(['00000000','00000000','00000000','00010000','00000000','00000000','00000000','00000000'])  # star F8
T+=tile(['00011000','00122100','00011000','00122100','00011000','00122100','00011000','00000000']) # falling dust F9
T+=tile(['10000001','11000011','12133121','12133121','01133110','00133100','01100110','00000000']) # moth wings up FA
T+=tile(['00000000','00033000','00133100','01133110','12133121','12133121','11000011','10000001']) # moth wings down FB
T+=tile(['00000003','00000003','00000032','00000132','00100132','01101122','01111122','01001100']) # ship left FC
T+=tile(['30000000','30000000','23000000','23100000','23100100','22110110','22111110','00110010']) # ship right FD
T+=tile(['00033000','00033000','00022000','00022000','00022000','00011000','00000000','00000000']) # shot FE
def txt(row,s):
    a=0x2000+row*32+(32-len(s))//2;return [a>>8,a&255]+[0xFF if c==' ' else AL.index(c) for c in s]+[0x40]
S={};X=[]
for n,parts in (('tScore',(2,'SCORE 000  LIVES 3')),('tTitle',(11,'NIGHT SWARM')),('tPress',(17,'PRESS START')),('tOver',(11,'GAME OVER'))):S[n]=len(X);X+=txt(*parts)
src=open(D+'night_swarm.asm').read()
def run(final):
    pc=0;seg=[];cur=None
    def val(e):
        m=re.fullmatch(r'(\w+)\+(\d+)',e)
        if m:return val(m[1])+int(m[2])
        if e[0]=='$':return int(e[1:],16)
        if e.isdigit():return int(e)
        return S[e] if final or e in S else 0x7000
    def em(*b):
        nonlocal pc
        cur.extend(b);pc+=len(b)
    for l in src.split('\n'):
        l=l.split(';')[0].rstrip()
        m=re.match(r'(\w+) = \$(\w+)$',l)
        if m:S[m[1]]=int(m[2],16);continue
        m=re.match(r'(\w+):\s*(.*)',l)
        if m:S[m[1]]=pc;l=m[2]
        l=l.strip()
        if not l:continue
        o,_,x=l.partition(' ');x=x.strip()
        if o=='.org':pc=int(x[1:],16);cur=bytearray();seg.append((pc,cur));continue
        if o=='.tiles':S['tiles']=pc;em(*T);continue
        if o=='.text':S['txt']=pc;em(*X);continue
        if o=='.db':em(*[val(y) for y in x.split(',')]);continue
        if o in IM:em(IM[o]);continue
        if o in BR:
            d=val(x)-(pc+2)
            if final:assert -128<=d<128,(l,d)
            em(BR[o],d&255);continue
        if x=='a':em(OP[o]['A']);continue
        if x[0]=='#':v=val(x[1:]);assert not final or 0<=v<256,l;em(OP[o]['i'],v&255);continue
        if x[0]=='(':em(OP[o]['iy'],val(x[1:x.index(')')]));continue
        b,_,ix=x.partition(',');v=val(b)
        if v<256:em(OP[o]['z'+ix],v)
        else:
            if 'a'+ix not in OP[o]:raise SystemExit('cannot encode: '+l+' value '+hex(v))
            em(OP[o]['a'+ix],v&255,v>>8)
    return seg
S['PAGEEND']=0x71;run(False);seg=run(False);n=(len(seg[1][1])+255)//256;S['PAGEEND']=0x70+n;seg=run(True)
print('first part',len(seg[0][1]),'of 254, game code',len(seg[1][1]),'pages',n);assert len(seg[0][1])<=254
out=seg[0][1]+bytes(254-len(seg[0][1]))+seg[1][1]+bytes(256*n-len(seg[1][1]))
open(D+'night_swarm.bin','wb').write(out);print('bytes sent',len(out),{k:hex(S[k]) for k in ('start','new','press','over','frame','st')})
