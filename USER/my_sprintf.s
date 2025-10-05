
    .syntax unified
    .cpu cortex-m3
    .fpu softvfp
    .thumb

    .thumb_func
    .global my_htoa32
	.global my_itoa
	.global my_utoa
	.global LCD_WriteData
	.global LCD_WriteReg
	.global FILL_AREA
	.global LCD_OpenWin
    .global TAKE_SCAN_LINE
    .global LCD_Put_Pixel
    .global Set_Many_Plots

    .global take_val



	.type   my_htoa32, %function
    .type   my_itoa, %function
	.type   my_utoa, %function
	.type   LCD_WriteData, %function
	.type   LCD_WriteReg, %function
    .type   FILL_AREA, %function
    .type   LCD_OpenWin, %function
    .type   TAKE_SCAN_LINE, %function
    .type   LCD_Put_Pixel, %function
    .type   Set_Many_Plots, %function


    .type   take_val, %function


    .text
//----------------

//======================================================
// HEX 32BIT value convert to string
//====================================
// INPUT:
//    R0, =  ; POINTER TO OUTPUT char DATA BUFFER
//    R1, =  ; VALUE TO HEXADECIMAL CONVERT
//---
// output: no output, data in buffer are output
//=======================================================
//=========================
my_htoa32:

        MOV    R3, 0x7830     // "0x"
        STRH   R3, [R0]       // STORE "0x" TO BUFFER
        MOVS   R3, 2          // output data 2 bytes after start buffer
//--
LP01:
        LSRS   R2, R1, #28    // R2 = OUR DATA TO STRING CONVERT 1 BYTE = NYBBLE 0..F
        LSLS   R1, R1, #4     // R1 * 16 = R1 << 4
        ADDS   R2, R2, #0x30  // CONVERT TO NUMBER
        CMP    R2, #0x3A
        BCC.N  LP01A          // if data < than 0x3a don't  add #7
        ADDS   R2,R2, 0x07    // CONVER TO LETTER
LP01A:
        STRH   R2, [R0, R3]   // STRH store byte and zero terminated
        ADDS   R3, R3, #1
        CMP    R3, #10
        BNE.N  LP01
//---
        BX     LR
//=============================================================
//========================================================
// DECIMAL CONVERSION OF ANY SIGNED VALUE UP TO 32 BIT
//========================================================
       // INPUT:
       //    R0, =  ; POINTER TO OUTPUT char DATA BUFFER
       //    R1, =  ; VALUE TO DECIMAL CONVERT


       // OUTPUT: R0 = LENGTH OF PRODUCED STRING BYTES
//========================================================
my_itoa:
      CMP   R1, 0       // IS OUR VALUE NEGATIVE?
      BGE.N my_utoa     // IF IS POSSITIVE GO TO my_sprintf
      PUSH  {LR}        // PC address go back to the main function

      MOVS  R2, '-'
      STRB  R2, [R0]    // STORE "-" SIGN AT THE START TEXT BUFFER
      ADDS  R0, R0, #1  // MOVE UP 1 BYTE POINTER TO OUTBUFFER

      NEG   R1, R1      // CHANGE VALUE TO POSSITIVE NUMBER
      BL    my_utoa     // CONVERT VALUE TO DECIMAL STRING

                        // now in R0 is datalength from my_sprintf
      ADDS  R0, R0, #1  // INCREASSE LENGTH OF STRING MORE 1 BYTE OF SIGN "-"
      POP   {PC}        // GO BACK TO THE MAIN FUNCTION
//======================================================

//========================================================
// DECIMAL CONVERSION OF ANY UNSIGNED VALUE UP TO 32 BIT
//========================================================
       // INPUT:
       //    R0, =  ; POINTER TO OUTPUT char DATA BUFFER
       //    R1, =  ; VALUE TO DECIMAL CONVERT


       // OUTPUT: R0 = LENGTH OF PRODUCED BYTES OF STRING
//========================================================
my_utoa:

        PUSH {R4,R5,LR}  // store registers


        MOV   R5, #0  // LENGTH OF STRING
        STR   R5, [R0] // CLEAR BUFFER
        STR   R5, [R0, #4]
        STR   R5, [R0, #8]
CALC01:
        //------------------
        //- R4 = R1 DIV 10 -
        //------------------
        LDR   R3, = 0xCCCCCCCD // MAGIC VALUE (!!!)
        UMULL R4,R3,R3,R1      // this three lines looks a bit strange
        LSRS  R4,R3, #3        // but here we gotta divide by 10 (seriously!)
        //----------------------------------------------
        MOVS  R2, R4         // R2 = R1 div by 10 without the rest
        MOVS  R3, #0x0A      // R3 = 10
        MUL   R4, R4, R3     // R4 = R4 * 10

        // mod 10 calculate
        // R4 = R1 mod 10
        SUBS  R4, R1, R4     // CALCULATE THE REST r4 = r1 - r4

        ORR   R4, R4, #0x30  // CHANGE TO ASCII NUMBER VALUE "0..9"
        STRH  R4, [R0,R5]    // store next decimal row and ZERO terminate string
        ADDS  R5, R5, #1     // R5 = length of string
        MOV   R1, R2         // R1 = before stored value in R2 = (R1 div 10)
        CMP   R1, #0         // R1 = 0? (that was last one operation?)
        BNE.N CALC01         // if R1 != 0 then continue CALC01 loop

        PUSH  {R5}           // TEMPORARY STORE LENGTH OF STRING
        SUBS  R5, R5, #1     // SET OFFSET AT THE END OF STRING (BACKWARD POSSITION)

        // R0 = POINTER TO OUTPUT NULL TERMINATED STRING
        // R5 = OFFSET TO THE END OF STRING (BACKWARD POSSITION)
        // R1 = OFFSET TO THE START OF STRING (FORWARD POSSITION) R1 = 0 AT THE END CALC01 ROUTINE
        // R4 = BACKWARD BYTE (BYTE FROM "RIGHT SIDE")
        // R2 = FORWARD  BYTE (BYTE FROM "LEFT  SIDE")
CALC02:
        LDRB  R4, [R0, R5] // GET DATA FROM THE END (FROM RIGT SIDE)
        LDRB  R2, [R0, R1] // GET DATA FROM THE START (LEFT SIDE)
        STRB  R2, [R0, R5] // GET DATA FROM THE "LEFT  SIDE INTO THE RIGHT SIDE"
        STRB  R4, [R0, R1] // GET DATA FROM THE "RIGHT SIDE INTO THE LEFT  SIDE"
        ADDS  R1, R1, #1   // ACTUALIZE STRING FORWARD POSSITION
        SUBS  R5, R5, #1   // ACTUALIZE STRING BACKWARD POSSITION
        CMP   R5, R1       // R5 =< R1 ?
        BEQ.N END_CALC     // if R5 = R1 go to finish
        BGT.N CALC02       // if R5 > R1 continue loop - otherway finish (R5 < R1)

END_CALC:
        // acording declaration this functin is "int" and
        // acordind AAPCS should be returned int value in R0
        // simple "return datalength;" in C
        // OUTPUT: R0 = LENGTH OF PRODUCED BYTES OF STRING R0 = R5

        POP {R0, R4, R5, PC}        // restore registers // ADIOS :)
        // OUTPUT: R0 = LENGTH OF PRODUCED STRING BYTES
//=====================================================

//=====================================================
// INPUT:
// R0 = COLOR TO WRITE  GPIOB->ODR
//
// WRITE DATA FROM R0 TO GPIOB->ODR
// AND SET WR PA2 LINE TO 0
// AND SET WR PA2 LINE TO 1
//
//=====================================================
LCD_WriteData:
//---
       LDR    R1,= 0x40020414 // R1 = GPIOB->ODR POINTER
       STR    R0, [R1]

       // GPIOA->ODR = 0x40020014
       MOVS   R0, #0x00040000
       LDR    R1,= 0x40020018 // 0x40020018 = BSRR PA ADDRESS
       STR    R0, [R1]        // NWE = 0
       MOVS   R0, #4
       NOP
       STR    R0, [R1]        // NWE = 1

       BX     LR
//=====================================================
//=====================================================
// INPUT:
// R0 = register number  GPIOB->ODR
//
// WRITE DATA FROM R0 TO GPIOB->ODR
// AND SET WR PA2 LINE TO 0
// AND SET WR PA2 LINE TO 1
//
//=====================================================
//---
LCD_WriteReg:
//---

       LDR    R1,= 0x40020414 // R1 = GPIOB->ODR POINTER
       STR    R0, [R1]

              // GPIOA->ODR = 0x40020014
       MOVS   R0, #0x00060000
       LDR    R1,= 0x40020018 // BSRR 0x42400284 = BB PA1 ADDRESS
       STR    R0, [R1]

       MOVS   R0, #6
       NOP
       NOP
       NOP
       STR    R0, [R1]

       BX     LR
//=====================================================
// INPUT:
//   R0 = DATA TO WRITE
//   R1 = MANY DATA TO WRITE
//=====================================================
FILL_AREA:

       LDR    R2,= 0x40020414 // R2 = GPIOB->ODR POINTER
       STR    R0, [R2]

       LDR    R2,= 0x40020018 // 0x42400288 = BB PA2 ADDRESS
FA2:
       MOVS   R0, #0x00040000
       STR    R0, [R2]       // NWE = 0
       MOVS   R0, #4
       NOP
       STR    R0, [R2]       // NWE = 1
       SUBS   R1, #1         // decrease counter
       BNE    FA2

       BX LR
//=====================================================

//=====================================================
// LCD_OpenWin(u16 x0, u16 y0, u16 x1, u16 y1);
//    LCD_WriteReg (ILI_CASET); // 0x2A
//    LCD_WriteData (x0 >> 8);
//    LCD_WriteData (x0);
//    LCD_WriteData (x1 >> 8);
//    LCD_WriteData (x1);
//    LCD_WriteReg (ILI_PASET); // 0x2B
//    LCD_WriteData (y0 >> 8);
//    LCD_WriteData (y0);
//    LCD_WriteData (y1 >> 8);
//    LCD_WriteData (y1);
//    LCD_WriteReg (ILI_RAMWR); // 0x2C
//=====================================================
//  INPUT:
//  R0 = X0
//  R1 = Y0
//  R2 = X1
//  R3 = Y1
//
//  USED REGISTERS:
//  R5 = POINTER TO GPIOB->ODR
//  R6 = BB PA2 ADDRESS
//  R7 = VALUE 1 or 0 TO BIT BANDING
//
//=====================================================
LCD_OpenWin:

             PUSH     {R4-R5, LR}
             PUSH     {R0, R1}
             POP      {R4, R5}          // COPY REGISTERS

             MOVS     R0, 0x2A
             BL       LCD_WriteReg     // SEND ILI_CASET

             LSRS     R0, R4, #8       // STORE X0
             BL       LCD_WriteData
             MOVS     R0, R4
             BL       LCD_WriteData

             LSRS     R0, R2, #8        // STORE X1
             BL       LCD_WriteData
             MOVS     R0, R2
             BL       LCD_WriteData

             MOVS     R0, 0x2B
             BL       LCD_WriteReg     // SEND ILI_PASET


             LSRS     R0, R5, #8       // STORE Y0
             BL       LCD_WriteData
             MOVS     R0, R5
             BL       LCD_WriteData


             LSRS     R0, R3, #8     // STORE Y1
             BL       LCD_WriteData
             MOVS     R0, R3
             BL       LCD_WriteData

             MOVS     R0, 0x2C
             BL       LCD_WriteReg  // SEND ILI_RAMWR

             POP      {R4-R5,PC}          // RESTORE USED REGISTERS

///////////////////////////////

//=====================================================
//=====================================================
//  INPUT:
//  R0 = X0
//  R1 = Y0
//  R2 = color
//
//  USED REGISTERS:
//  R3 = r0 copies
//  R4 = r1 copies
//
//=====================================================
LCD_Put_Pixel:

             PUSH     {R4, LR}
             PUSH     {R0, R1}
             POP      {R3, R4}          // COPY REGISTERS

             MOVS     R0, 0x2A
             BL       LCD_WriteReg     // SEND ILI_CASET

             LSRS     R0, R3, #8       // STORE X0
             BL       LCD_WriteData
             MOVS     R0, R3
             BL       LCD_WriteData

             LSRS     R0, R3, #8        // STORE X1 (X1 = X0)
             BL       LCD_WriteData
             MOVS     R0, R3
             BL       LCD_WriteData

             MOVS     R0, 0x2B
             BL       LCD_WriteReg     // SEND ILI_PASET


             LSRS     R0, R4, #8       // STORE Y0
             BL       LCD_WriteData
             MOVS     R0, R4
             BL       LCD_WriteData


             LSRS     R0, R4, #8     // STORE Y1 (Y1 = Y0)
             BL       LCD_WriteData
             MOVS     R0, R4
             BL       LCD_WriteData

             MOVS     R0, 0x2C
             BL       LCD_WriteReg     // SEND ILI_RAMWR

             MOVS     R0, R2           // R0 = COLOR
             BL       LCD_WriteData    // store pixel color

             POP      {R4,PC}          // RESTORE USED REGISTERS
//=====================================================
// INPUT: NO ANY INPUT VALUE JUST READ 3 VALUES
// FROM DATABUS (GPIOB)
//
// USE ONLY 2 REGISTERS R0 AND R1
//
// RETURN:
// IN R0 RETURN READED SCANLINE NUMBER
//
//=====================================================
TAKE_SCAN_LINE:
//---
// DUMMY BYTE READ
//---
//- GPIOA->BSRR = 0x00010000
    LDR     R0, = 0x40020018  // 0x40020018 = GPIOA ADDRESS
    MOVS    R1, #0x00010000   // RD BLINK
    STR     R1, [R0, #0]      // RD = 1
//- my_data = GPIO->ODR - FOR DELAY ONLY
    LDR     R0, = 0x40020018  // 0x40020018 = GPIOA ADDRESS
    MOVS    R1, #0x00010000   // DUMMY CODE FOR DELAY
    NOP
    NOP
//- GPIOA->BSRR = 0x00000001
    LDR     R0, = 0x40020018  // 0x40020018 = GPIOA ADDRESS
    MOVS    R1, #0x00000001   // RD BLINK
    STR     R1, [R0, #0]      // RD = 0
//- my_data = GPIO->ODR - FOR DELAY ONLY
    LDR     R0, = 0x40020018  // 0x40020018 = GPIOA ADDRESS
    MOVS    R1, #0x00010000   // DUMMY CODE FOR DELAY
    NOP
    NOP
//---
// read 1ST scanline value byte highest 2 bits (8:9)
//---
//- GPIOA->BSRR = 0x00010000
	LDR     R0, = 0x40020018  // 0x40020018 = GPIOA ADDRESS
	MOVS    R1, #0x00010000   // RD BLINK
	STR     R1, [R0, #0]      // RD = 0
//- my_data = GPIO->ODR - FOR DELAY ONLY
	LDR     R0, = 0x40020018  // 0x40020018 = GPIOA ADDRESS
	MOVS    R1, #0x00010000   // DELAY
	NOP                       // DELAY
	NOP                       // DELAY
//-  GPIOA->BSRR = 0x00000001
	LDR     R0, = 0x40020018  // 0x40020018 = GPIOA ADDRESS
	MOVS    R1, #0x00000001   // RD BLINK
	STR     R1, [R0, #0]      // RD = 1
//- READ GPIOB->IDR INTO R1 = HIGGHEST 2 BITS OF SCANLINE (8:9)
	LDR     R0, = 0x40020410  // 0x40020410 = GPIOB ADDRESS
	LDR     R1, [R0]          // READ BYTE
	ANDS    R1, 0x03          // MASK LOWES 2BITS WHICH ARE OUR 8:9 BITS O SCANLINE
	LSLS    R1, R1, #8        // PUT THOOSE BITS IN THEIR CORRECT PLACE
	PUSH    {R1}              // SAVE R1
//---

//---
// read 2nd scanline value byte lowest 8 bits (0:7)
//---
//-  GPIOA->BSRR = 0x00010000
	LDR     R0, = 0x40020018  // 0x40020018 = GPIOA ADDRESS
	MOVS    R1, #0x00010000   // RD BLINK
	STR     R1, [R0, #0]      // RD = 0
//- my_data = GPIO->ODR - FOR DELAY ONLY
	LDR     R0, = 0x40020018  // 0x40020018 = GPIOA ADDRESS
	MOVS    R1, #0x00010000   // DELAY ONLY
	NOP                       // LIKE BEFORE
	NOP                       // ...
//-  GPIOA->BSRR = 0x00000001
	LDR     R0, = 0x40020018  // 0x40020018 = GPIOA ADDRESS
	MOVS    R1, #0x00000001   // RD BLINK
	STR     R1, [R0, #0]      // RD = 1
//- READ GPIOB->IDR INTO R1 = LOWEST 8 BITS OF SCANLINE (0:7)
	LDR     R0, = 0x40020410  // 0x40020410 = GPIOB ADDRESS
	LDR     R1, [R0]          // READ BYTE
	ANDS    R1, 0xFF          // 8 BITS READ AND MASK (CLIPPING)
	MOVS    R0, R1            // NOW R0 = BITS [0:7] OF SCANLINE
	POP     {R1}              // R1 = BITS [8:9] OF SCANLINE
	ORRS    R0, R1            // R0 = RETURN PARAMETER SCANLINE NUMBER
//---
    BX      LR                // GO BACK AND RETURN SCANLINE IN R0
//====================================================================================
//  INPUT:
//  R0 = X plots address
//  R1 = Y plots address
//  R2 = many plots to paste
//  R3 = color of plots
//
//  USED REGISTERS:
//  R4 = r0 copies X plots address
//  R5 = r1 copies Y plots address
//  R6 = X plot value
//  R7 = Y plot value
//
//=====================================================
//Set_Many_Plots(uint16_t * plots_X, uint16_t * plots_y, uint32_t ManyPlots, uint16_t color );
Set_Many_Plots:
//---
             PUSH    {R4,R5,R6,R7, LR}
             CMP     R2, #0             // EXISTS ANY PLOTS TO PUT?
             BEQ     MP_END             // IF NO GOTO END
//---
             PUSH     {R0, R1}
             POP      {R4, R5}          // COPY REGISTERS POINTERS TO X/Y PLOTS
             MOVS     R6, #0
             mov      r7, r6
//---
MP2:
             LDRH   R6, [R4]
             LDRH   R7, [R5]
//--------------------------------
// NOW SET THE PLOT
//--------------------------------

             MOVS     R0, 0x2A
             BL       LCD_WriteReg     // SEND ILI_CASET

             LSRS     R0, R6, #8       // STORE X0
             BL       LCD_WriteData
             MOVS     R0, R6
             BL       LCD_WriteData

             LSRS     R0, R6, #8       // STORE X1 (X1 = X0)
             BL       LCD_WriteData
             MOVS     R0, R6
             BL       LCD_WriteData

             MOVS     R0, 0x2B
             BL       LCD_WriteReg     // SEND ILI_PASET


             LSRS     R0, R7, #8       // STORE Y0
             BL       LCD_WriteData
             MOVS     R0, R7
             BL       LCD_WriteData


             LSRS     R0, R7, #8       // STORE Y1 (Y1 = Y0)
             BL       LCD_WriteData
             MOVS     R0, R7
             BL       LCD_WriteData

             MOVS     R0, 0x2C
             BL       LCD_WriteReg     // SEND ILI_RAMWR

             MOVS     R0, R3           // R0 = COLOR
             BL       LCD_WriteData    // store pixel color
//---------------------------------
             ADDS   R4,R4,#2
             ADDS   R5,R5,#2
             SUBS   R2, #1   // DECREASSE PLOT COUNTER
             BNE    MP2
//---
MP_END:      POP    {R4,R5,R6,R7, PC}
//===========================================================
//= UNUSED PROCEDURE FOR RETURN VALUE INTO VARIABLE FROM R0 =
//===========================================================
//-----------------------------------------------------------
take_val:
        BX   LR
//===========================================================



