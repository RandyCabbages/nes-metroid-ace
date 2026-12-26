; NIGHT SWARM, our own shooter, loaded into Metroid through the controllers
px = $50
sx = $70
sy = $71
sdir = $72
stim = $73
alive = $74
shx = $75
shy = $76
div = $79
dvx = $7A
dvy = $7B
anim = $7C
bx = $80
by = $82
lives = $84
inv = $85
wave = $86
ex = $88
ey = $89
ei = $8A
oi = $8B
dead = $8C
.org $69AC
; second loader: keeps taking one byte per frame, P1 xor P2, into $7000 and up. Y arrives as 0
ext: jsr $C434
 jsr $C442
 lda $14
 eor $15
st: sta $7000,y
 iny
 bne ext
 inc st+2
 lda st+2
 cmp #PAGEEND
 bne ext
 jmp start
.tiles
.text

; wait for the game's frame interrupt: it sets 1A to 1
sync: lda #2
 sta $1A
w1: lda $1A
 lsr a
 bcc w1
 rts
.org $7000
start: lda #0
 sta $2000
 sta $2001
 sta $4015
 sta $64
 sta dead
 lda #$A5
 sta $5E
 sta $5F
 lda $2002
 lda #$1F
 sta $2006
 lda #$80
 sta $2006
 ldx #0
t1: lda tiles,x
 sta $2007
 inx
 cpx #112
 bne t1
 lda #0
t2: sta $2007
 inx
 cpx #128
 bne t2
 lda #$3F
 sta $2006
 ldx #0
 stx $2006
p1: lda pal,x
 sta $2007
 inx
 cpx #32
 bne p1
 lda #9
 sta $4015
 lda #5
 sta $1E
 lda #1
 sta $1A
 sta $0602
 lda #$12
 sta $0603
 lda #0
 sta $0680
 lda #$98
 sta $2000
 jsr hide
 jsr field
 ldx #tTitle
 jsr qtxt
 jmp press
new: jsr field
 lda #0
 sta $5B
 sta $5C
 sta $5D
 sta wave
 sta inv
 sta dead
 lda #3
 sta lives
 lda #120
 sta px
 jsr spawn
loop: jsr frame
 lda alive
 bne l1
 lda wave
 cmp #5
 bcs l0
 inc wave
l0: jsr spawn
l1: lda $14
 and #1
 beq m1
 lda px
 cmp #222
 bcs m1
 adc #2
 sta px
m1: lda $14
 and #2
 beq m2
 lda px
 cmp #18
 bcc m2
 sbc #2
 sta px
m2: lda $14
 and #$80
 beq m3
 lda shy
 bne m3
 lda px
 clc
 adc #4
 sta shx
 lda #204
 sta shy
 lda #$82
 sta $4000
 lda #$9A
 sta $4001
 lda #$50
 sta $4002
 lda #$08
 sta $4003
m3: lda shy
 beq m4
 sec
 sbc #4
 cmp #28
 bcs m3b
 lda #0
m3b: sta shy
m4: dec stim
 bne m6
 lda alive
 lsr a
 lsr a
 clc
 adc #2
 sta stim
 inc anim
 lda sx
 clc
 adc sdir
 sta sx
 cmp #16
 bcc flip
 cmp #104
 bcc m6
flip: lda #0
 sec
 sbc sdir
 sta sdir
 lda sy
 clc
 adc #6
 sta sy
 cmp #148
 bcc m6
 jmp over
m6: lda div
 bmi nodive
 inc dvy
 inc dvy
 lda dvx
 cmp px
 bcs dl
 inc dvx
 inc dvx
dl: dec dvx
 lda dvy
 cmp #224
 bcc dv2
 lda #$FF
 sta div
 bne m7
dv2: and #$3E
 cmp #$20
 bne m7
 lda dvx
 sta ex
 lda dvy
 sta ey
 jsr bomb
 jmp m7
nodive: jsr rnd
 lda $5E
 and #$3F
 bne m7
 jsr pick
 bcs m7
 jsr pos
 stx div
 lda ex
 sta dvx
 lda ey
 sta dvy
m7: jsr rnd
 lda $5E
 cmp #4
 bcs m8
 jsr pick
 bcs m8
 jsr pos
 jsr bomb
m8: ldx #1
k1: lda by,x
 beq k3
 clc
 adc #3
 cmp #224
 bcc k2
 lda #0
k2: sta by,x
 sta ey
 lda bx,x
 sta ex
 jsr hurt
 bcs k3
 lda #0
 sta by,x
k3: dex
 bpl k1
 lda div
 bmi draw
 lda dvx
 sta ex
 lda dvy
 sta ey
 jsr hurt
 bcs draw
 lda #$FF
 sta div
draw: ldy #32
 ldx #0
e1: lda $7B00,x
 beq gone
 jsr pos
 lda shy
 beq e3
 sec
 sbc ey
 clc
 adc #6
 cmp #13
 bcs e3
 lda shx
 sec
 sbc ex
 clc
 adc #6
 cmp #13
 bcs e3
 lda #0
 sta $7B00,x
 sta shy
 dec alive
 stx ei
 sty oi
 cpx div
 bne h1
 lda #$FF
 sta div
 jsr score
 jsr score
h1: jsr score
 ldx ei
 ldy oi
gone: lda #$F8
 sta $0200,y
 jmp e4
e3: lda ey
 sta $0200,y
 txa
 eor anim
 and #1
 clc
 adc #$FA
 sta $0201,y
 lda #2
 cpx div
 beq e5
 lda #3
 cpx #12
 bcs e5
 lda #0
e5: sta $0202,y
 lda ex
 sta $0203,y
e4: iny
 iny
 iny
 iny
 inx
 cpx #24
 bne e1
 ldy #208
 lda inv
 beq v0
 dec inv
 and #4
 beq v0
 ldy #$F8
v0: sty $0200
 sty $0204
 lda #$FC
 sta $0201
 lda #$FD
 sta $0205
 lda #1
 sta $0202
 sta $0206
 lda px
 sta $0203
 clc
 adc #8
 sta $0207
 lda shy
 jsr vis
 sta $0208
 lda #$FE
 sta $0209
 lda shx
 sta $020B
 lda by
 jsr vis
 sta $020C
 lda by+1
 jsr vis
 sta $0210
 lda #$F9
 sta $020D
 sta $0211
 lda bx
 sta $020F
 lda bx+1
 sta $0213
 lda #2
 sta $020A
 sta $020E
 sta $0212
 lda dead
 beq lp
 lda #0
 sta dead
 lda inv
 bne lp
 lda #$04
 sta $400C
 lda #$0C
 sta $400E
 lda #$08
 sta $400F
 dec lives
 jsr dlives
 lda #90
 sta inv
 lda lives
 beq over
lp: jmp loop
over: jsr hide
 ldx #tOver
 jsr qtxt
press: ldx #tPress
 jsr qtxt
wait: jsr frame
 lda $12
 and #$10
 beq wait
 jmp new
vis: bne vi2
 lda #$F8
vi2: rts
; carry clear = the thing at ex,ey touches the ship
hurt: lda ey
 sec
 sbc #202
 cmp #13
 bcs hu
 lda ex
 sec
 sbc px
 clc
 adc #6
 cmp #21
 bcs hu
 inc dead
hu: rts
; carry clear = X is a random living moth
pick: lda $5F
 and #31
 cmp #24
 bcs hu
 tax
 lda $7B00,x
 cmp #1
 bcc pno
 clc
 rts
pno: sec
 rts
pos: cpx div
 bne ps
 lda dvx
 sta ex
 lda dvy
 sta ey
 rts
ps: lda colx,x
 clc
 adc sx
 sta ex
 txa
 eor anim
 and #1
 asl a
 adc rowy,x
 adc sy
 sta ey
 rts
bomb: ldx #1
b1: lda by,x
 beq b2
 dex
 bpl b1
 rts
b2: lda ex
 sta bx,x
 lda ey
 sta by,x
 rts
spawn: ldx #23
 lda #1
sp: sta $7B00,x
 dex
 bpl sp
 stx div
 lda #24
 sta alive
 lda #32
 sta sx
 lda wave
 asl a
 asl a
 asl a
 adc #36
 sta sy
 lda #2
 sta sdir
 sta stim
 lda #0
 sta shy
 sta by
 sta by+1
 rts
hide: lda #$F8
 ldx #0
hi: sta $0200,x
 inx
 bne hi
 rts
dlives: lda #$20
 sta $53
 lda #$58
 sta $52
 lda lives
 jmp put
score: ldx #2
s1: inc $5B,x
 lda $5B,x
 cmp #10
 bcc s2
 lda #0
 sta $5B,x
 dex
 bpl s1
s2: ldx #2
s3: stx $6B
 lda #$20
 sta $53
 txa
 clc
 adc #$4D
 sta $52
 lda $5B,x
 jsr put
 ldx $6B
 dex
 bpl s3
 lda #$04
 sta $400C
 lda #$05
 sta $400E
 lda #$08
 sta $400F
 rts
put: pha
 ldx $64
 lda $53
 sta $7A00,x
 lda $52
 sta $7A01,x
 pla
 sta $7A02,x
 inx
 inx
 inx
 stx $64
 rts
qtxt: lda txt,x
 sta $53
 inx
 lda txt,x
 sta $52
 inx
q1: lda txt,x
 inx
 cmp #$40
 beq q2
 stx $6B
 jsr put
 ldx $6B
 inc $52
 bne q1
q2: rts
rnd: lsr $5F
 ror $5E
 bcc r1
 lda $5F
 eor #$B4
 sta $5F
r1: rts
frame: jsr rnd
 jsr sync
 ldx #0
f2: cpx $64
 beq f3
 lda $7A00,x
 sta $2006
 lda $7A01,x
 sta $2006
 lda $7A02,x
 sta $2007
 inx
 inx
 inx
 bne f2
f3: lda #0
 sta $64
 sta $2005
 sta $2005
 lda #$98
 sta $2000
 lda #$1E
 sta $2001
 jmp $C215
field: jsr sync
 lda #0
 sta $2001
 sta $64
 lda #$20
 sta $2006
 lda #0
 sta $2006
 ldy #30
g1: ldx #32
g2: jsr rnd
 lda $5E
 cmp #$35
 beq gs
 cmp #$9C
 beq gs
 cmp #$E1
 beq gs
 lda #$FF
 bne g3
gs: lda #$F8
g3: sta $2007
 dex
 bne g2
 dey
 bne g1
 ldx #64
 lda #0
g4: sta $2007
 dex
 bne g4
 ldx #tScore
 jmp qtxt
colx: .db 0,24,48,72,96,120,0,24,48,72,96,120,0,24,48,72,96,120,0,24,48,72,96,120
rowy: .db 0,0,0,0,0,0,16,16,16,16,16,16,32,32,32,32,32,32,48,48,48,48,48,48
pal: .db $0F,$30,$2C,$21,$0F,$30,$2C,$21,$0F,$30,$2C,$21,$0F,$30,$2C,$21
 .db $0F,$23,$33,$30,$0F,$10,$27,$30,$0F,$16,$28,$30,$0F,$19,$2A,$30
