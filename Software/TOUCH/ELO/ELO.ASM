; DVRFUNC.ASM - Sample interface with ELODEV 1.6 - the Elo device driver
;
; Copyright (C) 1989, 1990, 1994 Elo TouchSystems, Inc.
;	105 Randolph Road
;	Oak Ridge, TN  37830
;
; Written by Michael Sigona
;
; Revision History:
;
; Notes:
;	These code fragments should assist those communicating with ELODEV
;	from assembly language.
;
;	Assemble with /ML flag. Use after linking, convert to .COM file with
;		EXE2BIN DVRFUNC DVRFUNC.COM
;
;	This program runs like TOUCHES.EXE included with ELODEV.

_TEXT	segment para public 'CODE'

	org	100h

	assume cs:_TEXT,ds:_TEXT,es:_TEXT,ss:_TEXT

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; ELODEV interrupt constants
FIRSTVECT	equ	60H
VECTSTOCHECK	equ	6			; check int's 60-66

; Bit definitions for Mode
BUFFERED	equ	01h
UNTOUCH		equ	02h
STREAM		equ	04h
XLATED		equ	08h
ZONED		equ	10h
VALID		equ	20h
CHANGE		equ	40h

; Bit definitions for BoundsFlag
B_LEFT		equ	01h
B_RIGHT		equ	02h
B_TOP		equ	04h
B_BOTTOM	equ	08h
B_SOFT		equ	10h
B_HARD		equ	20h

cr		equ	0dh
lf		equ	0ah

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

Start:	jmp	Begin

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

eloid		db	'ELODEV'		; for finding ELODEV
eloint		db	65h			; int where ELODEV found
ourxlaterange	dw	1,80,1,25,1,15		; for setting XlateRange
buffer1		db	6 dup (0)
		db	','
buffer2		db	6 dup (0)
		db	','
untouchflag	db	?
		db	cr,lf,'$'

dvrinfo struc					; returned by DriverInfo funct
	controller	dw	?
	driverversionmajor dw	?
	driverversionminor dw	?
	mode		dw	?
	buffersize	dw	?
	waittime	dw	?
	baseport	dw	?
	intrpt		dw	?
	comport		dw	?
	baudrate	dw	?
	databits	dw	?
	stopbits	dw	?
	parity		dw	?
	openflag	dw	?
	enableflag	dw	?
	errflag		dw	?
	calibrange	dw	6 dup(?)
	xlaterange	dw	6 dup(?)
	zonetable	dd	?
	userisr		dd	?
	xyswapflag	dw	?
			dw	20 dup(?)	; just in case enlarged later
dvrinfo ends
infodata dvrinfo	<>

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; make sure ELODEV is OK
Begin:	call	FindELODEV
	jc	Error			; ax already has error #

	lea	dx,signon		; sign-on message
	mov	ah,9
	int	21H

	mov	ax,1			; OpenTouch
	call	intr

	mov	ax,5			; SetMode to Stream, Xlated, Untouch
	mov	bx,STREAM OR XLATED OR UNTOUCH
	call	intr

	mov	ax,15			; SetXlateRange
	mov	bx,offset ourxlaterange
	call	intr

	mov	ax,3			; EnableTouch interrupts
	call	intr

TLoop:	mov	ah,1			; abort on keypress
	int	16h
	jne	Done

	mov	ax,8			; GetTouch
	call	intr
	or	ax,ax			; any data?
	je	TLoop			;  no

	mov	ax,bx			;  yes - get X coord
	lea	bx,buffer1
	call	bintoascii
	mov	ax,cx			; Y coord
	lea	bx,buffer2
	call	bintoascii
	or	dx,dx			; untouch flag
	jne	showut
	mov	untouchflag,'T'
	jmp	short show
showut:	mov	untouchflag,'U'
show:	lea	dx,buffer1		; output coordinates
	mov	ah,09h
	int	21h

	jmp	short TLoop

Done:	xor	ah,ah			; flush keystroke
	int	16h

	mov	ax,2			; CloseTouch
	call	intr

	mov	ax,4c00h		; terminate program
	int	21h

Error:	mov	dx,ax			; output error message
	mov	ah,09h
	int	21h
	mov	ax,4c01h		; terminate program with return code
	int	21h

signon		db	'Touch the screen for coordinates. '
		db	'Press any key to quit.',cr,lf,lf,'$'

NoELODEV	db	'ELODEV not installed.',cr,lf,'$'
WrongELODEV	db	'ELODEV not version 1.6 or greater.',cr,lf,'$'
ELODEVNotCalib	db	'ELODEV not calibrated.',cr,lf,'$'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	PUBLIC	FindELODEV
FindELODEV	PROC	NEAR
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	es
	cld
	mov	cx,VECTSTOCHECK 	;# of vectors to check
	xor	ax,ax
	mov	es,ax
	mov	bx,FIRSTVECT*4		; offset of 1st vector to check
j1:
	lea	si,eloid
	push	es
	les	di,es:[bx]
	inc	di			; "ELODEV" string at +2
	inc	di
	push	cx
	mov	cx,6			; scan 6 bytes
	repe	cmpsb			; look for match
	pop	cx
	jz	j2			; jump on match
	pop	es
	add	bx,4			; next vector offset
	loop	j1			; back to look in next slot
	lea	ax,NoELODEV		; indicate 'not found' msg
	add	sp,0eh			; clean up stack for return
	stc
	ret
j2:
	pop	ax			; clean up stack from looping
	mov	ax,VECTSTOCHECK		; set interrupt variable
	sub	al,cl			; this tells how many we checked
	add	al,60h			; elodev int +1
	mov	eloint,al

	mov	bx,offset infodata
	xor	ax,ax			; DriverInfo function
	call	intr
	mov	ah,byte ptr infodata.driverversionmajor
	mov	al,byte ptr infodata.driverversionminor
	cmp	ax,104h
	jae	j3
	lea	ax,WrongELODEV		; ELODEV not current version
jx:	add	sp,0eh			; clean up stack for return
	stc
	ret
j3:
	mov	ax,infodata.calibrange
	or	ax,infodata.calibrange+2
	or	ax,infodata.calibrange+4
	or	ax,infodata.calibrange+6
	or	ax,infodata.calibrange+8
	or	ax,infodata.calibrange+0ah
	jne	j4
	lea	ax,ELODEVNotCalib	; ELODEV not calibrated
	jmp	short jx
j4:
	pop	es
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
FindELODEV	ENDP

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

; Call ELODEV at interrupt eloint. This is self modifying code.
; Too bad there isn't a "INT AX" or "INT eloint" instruction.
intr	proc	near
	assume cs:_TEXT,ds:_TEXT,es:nothing,ss:nothing
	push	ax
	mov	al,eloint
	mov	byte ptr cs: i1+1,al
	pop	ax
	jmp	short i1		; purge the prefetch queue
i1:	int	60			; modified instruction
	ret
intr		ENDP

bintoascii proc	near
; Convert signed value in AX to ascii in 6 character buffer at BX.
	assume	cs:_TEXT,ds:_TEXT,es:nothing,ss:nothing
	push	dx
	push	si
	push	cx
	push	ax
	mov	cx,6
fill:	mov	byte ptr [bx],'0'	; clear area
	inc	bx
	loop	fill
	mov	si,10
	or	ax,ax			; is it negative?
	jns	divloop
	neg	ax			;  yes - make positive
divloop:xor	dx,dx			; clear for divide
	div	si			; divide by 10
	add	dx,'0'			; make remainder into ascii
	dec	bx			; back up through buffer
	mov	[bx],dl			; put char in buffer
	or	ax,ax			; all done?
	jnz	divloop			;  no
	pop	ax			;  yes - restore value
	or	ax,ax			; negative?
	jns	nomore
	dec	bx			;  yes - add sign
	mov	byte ptr [bx],'-'
nomore:	pop	cx
	pop	si
	pop	dx
	ret

bintoascii endp

_TEXT	ends

	End	Start

