	.CR 8051	; Wybierz zestaw instrukcji 8051
	.TF CA-DSM51.hex,INT	; Wyjściowy plik (Intel Hex)
    .LF CA-DSM51.LST
	.OR $8000	; Adres w DUAL PORT RAM


; DISPLAY CA80 ON DISPLAY MCS51
; VIA DUAL PORT RAM	
CYF0	.eq $FFF7
SEK	.eq $FFED	; <0, 59> sekundy
DNIM	.eq $FFF1	; <1 ... > dni miesiaca

A2HEX		.EQ	024Eh	; 
;programowy bufor wyswietlacz 8-pozycyjnego (DL1...DL8)

DL1		.eq	78h	;komorka ze znakiem wyswietlanym na DL1
DL2		.eq	79h	;j/w lecz na DL2
DL3		.eq	7Ah	;j/w lecz na DL3
DL4		.eq	7Bh	;j/w lecz na DL4
DL5		.eq	7Ch	;j/w lecz na DL5
DL6		.eq	7Dh	;j/w lecz na DL6
DL7		.eq	7Eh	;j/w lecz na DL7
DL8		.eq	7Fh	;j/w lecz na DL8
;---------------------------------------------------------------------------
;Komorka przechowujaca kod ostatnio wcisnietego klawisza - tzw.bufor
;klawiatury, uwaga: po zwolnieniu klawisza nie jest automatycznie zerowana !

KLAWISZ		.eq	76h			; bufor kodu nacisnietego klawisza

B       	.EQ	0F0h    	; REJESTR B

CA_51:
	MOV	A,KLAWISZ			; CZYTAJ BUF. KLAW
	CJNE	A,#43h,NCZAS    ; 'C' - CZAS      
	MOV 	A,#40h
	LCALL   SEPAR
	MOV	DPTR,#SEK			; adres sekund na DPTR
	LCALL   TIME
	SJMP	CA_51
NCZAS:	
	CJNE	A,#44h,NDATA    ; 'D' -DATA
	MOV 	A,#48h
	LCALL   SEPAR
	MOV	DPTR,#DNIM			; adres dni na DPTR	
	LCALL   TIME
	SJMP	CA_51	
NDATA:  
	MOV	DPTR,#CYF0			; adres cyfry na DPTR
	MOV	R0,#7Fh             ; DL8 CYFRY LICZONE OD LEWEJ (W CA80 OD PRAWEJ)
	MOV	R7,#8               ; 8 CYFR
REPEAT:	
	MOVX	A,@DPTR
	MOV	@R0,A
	INC	DPTR
	DEC	R0
	DJNZ R7,REPEAT
	SJMP	CA_51

TIME:   
	MOV 	B,#7
	MOVX	A,@DPTR
	LCALL   A2HEX
	INC		DPTR
	MOV 	B,#4
	MOVX	A,@DPTR
	LCALL   A2HEX
	INC		DPTR
	MOV 	B,#1
	MOVX	A,@DPTR
	LCALL   A2HEX
	RET

SEPAR:	
	MOV	DL3,A
	MOV	DL6,A
	RET
