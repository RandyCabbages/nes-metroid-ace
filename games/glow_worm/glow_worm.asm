; GLOW WORM, our own snake game, loaded into Metroid through the controllers
; 50/51 head  52/53 cell being touched  54/55 ring head/tail  56 dir 57 next dir  58 timer 59 speed  5A grow  5B-5D score
; 5E/5F random  64 draw queue  7400 board copy  7800/7900 snake ring  7A00 draw queue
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
dlo: .db $01,$FF,$20,$E0
dhi: .db $00,$FF,$00,$FF
pal: .db $0F,$2A,$26,$30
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
 sta $6A
 lda #$A5
 sta $5E
 sta $5F
 lda $2002
 lda #$1F
 sta $2006
 lda #$A0
 sta $2006
 ldx #0
t1: lda tiles,x
 sta $2007
 inx
 cpx #64
 bne t1
 lda #0
t2: sta $2007
 inx
 cpx #96
 bne t2
 lda #$3F
 sta $2006
 lda #0
 sta $2006
 tax
p1: lda pal,x
 sta $2007
 inx
 cpx #4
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
 lda #$90
 sta $2000
 jsr field
 ldx #tTitle
 jsr qtxt
 jmp press
new: jsr field
 lda #0
 sta $54
 sta $55
 sta $56
 sta $57
 sta $5B
 sta $5C
 sta $5D
 lda #3
 sta $5A
 lda #10
 sta $59
 sta $58
 lda #$E8
 sta $50
 sta $52
 sta $7800
 lda #$21
 sta $51
 sta $53
 sta $7900
 lda #$FD
 jsr put
 jsr food
loop: jsr frame
 lda $14
 ldx #0
d1: lsr a
 bcc d2
 pha
 txa
 eor $56
 cmp #1
 beq d3
 stx $57
d3: pla
d2: inx
 cpx #4
 bne d1
 dec $58
 bne loop
 lda $59
 sta $58
 ldx $57
 stx $56
 clc
 lda $50
 adc dlo,x
 sta $52
 sta $68
 lda $51
 adc dhi,x
 sta $53
 sta $69
 jsr get
 cmp #$FF
 beq go
 cmp #$FA
 beq eat
 lda #$06
 sta $400C
 lda #$0A
 sta $400E
 lda #$08
 sta $400F
 ldx #tOver
 jsr qtxt
press: ldx #tPress
 jsr qtxt
wait: jsr frame
 lda $12
 and #$10
 beq wait
 jmp new
eat: jsr score
go: lda $50
 sta $52
 lda $51
 sta $53
 lda #$FC
 jsr put
 lda $68
 sta $50
 sta $52
 lda $69
 sta $51
 sta $53
 lda #$FD
 jsr put
 inc $54
 ldx $54
 lda $50
 sta $7800,x
 lda $51
 sta $7900,x
 lda $5A
 beq tail
 dec $5A
 jmp fd
tail: ldx $55
 lda $7800,x
 sta $52
 lda $7900,x
 sta $53
 lda #$FF
 jsr put
 inc $55
fd: lda $6A
 beq lp
 lda #0
 sta $6A
 jsr food
lp: jmp loop
score: inc $6A
 lda $54
 sec
 sbc $55
 cmp #$F0
 bcs s0
 lda #2
 sta $5A
s0: ldx #2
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
 adc #$51
 sta $52
 lda $5B,x
 jsr put
 ldx $6B
 dex
 bpl s3
 lda $5D
 lsr a
 bcs s4
 lda $59
 cmp #5
 bcc s4
 dec $59
s4: lda #$84
 sta $4000
 lda #$08
 sta $4001
 lda #$60
 sta $4002
 lda #$08
 sta $4003
 rts
food: jsr rnd
 lda $5E
 sta $52
 lda $5F
 and #3
 ora #$20
 sta $53
 jsr get
 cmp #$FF
 bne food
 lda #$FA
put: jsr setp
 sta ($66),y
 pha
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
get: jsr setp
 lda ($66),y
 rts
setp: pha
 lda $52
 sta $66
 lda $53
 clc
 adc #$54
 sta $67
 ldy #0
 pla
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
 lda #$90
 sta $2000
 lda #$0A
 sta $2001
 jmp $C215
field: jsr sync
 lda #0
 sta $2001
 sta $64
 sta $66
 sta $65
 lda #$74
 sta $67
g1: ldy #31
g2: lda $65
 ldx #0
 cmp #30
 bcs g3
 ldx #$FE
 cmp #4
 bcc g3
 cmp #27
 bcs g3
 cpy #2
 bcc g3
 cpy #30
 bcs g3
 ldx #$FB
 cmp #4
 beq g3
 cmp #26
 beq g3
 cpy #2
 beq g3
 cpy #29
 beq g3
 ldx #$FF
g3: txa
 sta ($66),y
 dey
 bpl g2
 lda $66
 clc
 adc #32
 sta $66
 bcc g4
 inc $67
g4: inc $65
 lda $65
 cmp #32
 bne g1
 lda #$20
 sta $2006
 lda #0
 sta $2006
 tay
 lda #$74
 sta $67
c1: lda ($66),y
 sta $2007
 iny
 bne c1
 inc $67
 lda $67
 cmp #$78
 bne c1
 ldx #tScore
 jmp qtxt
