.ORIG x3000



AND R0, R0, #0
AND R1, R1, #0
AND R2, R2, #0
AND R3, R3, #0
AND R4, R4, #0
AND R5, R5, #0
AND R6, R6, #0

;Test the square function - WORKING

; ADD R0, R0, #-7
; ST R0, SQUAREINPUT
; JSR SQUARE
; LD R1, SQUARERESULT
; REG

; HALT

getp

LD R6, XOFFSET
ADD R0, R0, R6

LD R6, YOFFSET
ADD R1, R1, R6


LD R6 BLOCK
ADD R3, R3, R6


LD R4, RADIUS

; negate radius to subtract from center
NOT R4, R4
ADD R4, R4, #1  ; -radius

ST R0, CIRCLECENTERX
ADD R0, R0, R4

NOT R4, R4
ADD R4, R4, #1  ; -radius
; y and z are reset differently inside the loops so need to negate radius instead
ST R1, CIRCLECENTERY
ADD R1, R1, R4

ST R2, CIRCLECENTERZ
ADD R2, R2, R4

;squaring radius can be done with negative anyway so doesn't need to be set back to positive

ST R4, SQUAREINPUT
JSR SQUARE
LD R4, SQUARERESULT  ; c^2

; R0 x, R1 y, R2 z, R3 blockID, R4 radius squared

; Test the incircle function

; JSR INCIRCLE
; LD R6, INCIRCLEOUTPUT
; REG

; HALT 


LOOPX
    ; set draw position x
    ADD R0, R0, #1

    AND R6, R6, #0
    ST R6, YINDEX

    LD R6, RADIUS
    ADD R6, R6, R6

    NOT R6, R6
    ADD R6, R6, #1

    ADD R1, R1, R6

    LOOPY
        ; set draw position y
        ADD R1, R1, #1

        ; reset vars
        AND R6, R6, #0
        ST R6, ZINDEX

        LD R6, RADIUS
        ADD R6, R6, R6

        NOT R6, R6
        ADD R6, R6, #1

        ADD R2, R2, R6

        LOOPZ

            ; do sphere checks
            JSR INCIRCLE
            LD R6, INCIRCLEOUTPUT
            ADD R6, R6, #0

            BRp SKIPDRAW

            setb

            ; set draw position z
            SKIPDRAW ADD R2, R2, #1

            ; z loop

            LD R6, ZINDEX
            ADD R6, R6 #1
            ST R6, ZINDEX

            LD R5, RADIUS
            ADD R5, R5, R5


            NOT R6, R6
            ADD R6, R6, #1

            ADD R5, R5, R6

            BRp LOOPZ
        
        ; y loop
        LD R6, YINDEX
        ADD R6, R6 #1
        ST R6, YINDEX

        LD R5, RADIUS
        ADD R5, R5, R5

        NOT R6, R6
        ADD R6, R6, #1

        ADD R5, R5, R6

        BRp LOOPY

    ; x loop
    
    LD R6, XINDEX
    ADD R6, R6 #1
    ST R6, XINDEX

    LD R5, RADIUS
    ADD R5, R5, R5

    NOT R6, R6
    ADD R6, R6, #1

    ADD R5, R5, R6

    BRp LOOPX

HALT

SQUARER0 .FILL #0
SQUARER1 .FILL #0
SQUARER2 .FILL #0
SQUARER3 .FILL #0
SQUARER4 .FILL #0
SQUARER5 .FILL #0
SQUARER6 .FILL #0
SQUARER7 .FILL #0

SQUARESTORE
    ST R0, SQUARER0
    ST R1, SQUARER1
    ST R2, SQUARER2
    ST R3, SQUARER3
    ST R4, SQUARER4
    ST R5, SQUARER5
    ST R6, SQUARER6
RET

SQUARELOAD
    LD R0, SQUARER0
    LD R1, SQUARER1
    LD R2, SQUARER2
    LD R3, SQUARER3
    LD R4, SQUARER4
    LD R5, SQUARER5
    LD R6, SQUARER6
RET

SQUAREINPUT .FILL #0
SQUARERESULT .FILL #0

; works with positive and negative input
SQUARE ; R0 * R0 -> R1
    ; negate R0 to start R1 at -R0
    ST R7, SQUARER7
    JSR SQUARESTORE

    LD R0, SQUAREINPUT

    ; convert R0 to positive
    NEGATE NOT R0, R0
    ADD R0, R0, #1

    BRn NEGATE

    NOT R1, R0
    ADD, R1, R1, #1

    ADD R2, R0, #0 ; set loop index
    SQUARELOOP

        ADD R1, R1, R2
        ADD R1, R1, R2

        ADD R2, R2, #-1
        
        BRp SQUARELOOP

    ST R1, SQUARERESULT

    JSR SQUARELOAD
    LD R7, SQUARER7
RET

INCIRCLER0 .FILL #0
INCIRCLER1 .FILL #0
INCIRCLER2 .FILL #0
INCIRCLER3 .FILL #0
INCIRCLER4 .FILL #0
INCIRCLER5 .FILL #0
INCIRCLER6 .FILL #0
INCIRCLER7 .FILL #0

INCIRCLESTORE
    ST R0, INCIRCLER0
    ST R1, INCIRCLER1
    ST R2, INCIRCLER2
    ST R3, INCIRCLER3
    ST R4, INCIRCLER4
    ST R5, INCIRCLER5
    ST R6, INCIRCLER6
RET

INCIRCLELOAD
    LD R0, INCIRCLER0
    LD R1, INCIRCLER1
    LD R2, INCIRCLER2
    LD R3, INCIRCLER3
    LD R4, INCIRCLER4
    LD R5, INCIRCLER5
    LD R6, INCIRCLER6
RET

INCIRCLEOUTPUT .FILL #0

INCIRCLE ; requires R0 x, R1 y, R2 z, R4 radius^2
    ST R7, INCIRCLER7
    JSR INCIRCLESTORE

    ; get (x - a)^2 set to R0
    LD R5, CIRCLECENTERX
    NOT R5, R5
    ADD R5, R5, #1
    ADD R0, R0, R5
    ST R0, SQUAREINPUT
    JSR SQUARE
    LD R0, SQUARERESULT


    ; get (y - b)^2 set to R1
    LD R5, CIRCLECENTERY
    NOT R5, R5
    ADD R5, R5, #1
    ADD R1, R1, R5
    ST R1, SQUAREINPUT
    JSR SQUARE
    LD R1, SQUARERESULT

    ; get (z - c)^2 set to R2
    LD R5, CIRCLECENTERZ
    NOT R5, R5
    ADD R5, R5, #1
    ADD R2, R2, R5
    ST R2, SQUAREINPUT
    JSR SQUARE
    LD R2, SQUARERESULT
    REG
    ; add them together
    ADD, R0, R0, R1
    ADD, R0, R0, R2
    ; subtract c^2
    NOT R4, R4
    ADD R4, R4, #1

    ADD R0, R0, R4
    
    ST R0, INCIRCLEOUTPUT

    JSR INCIRCLELOAD
    LD R7, INCIRCLER7
RET

CIRCLECENTERX .FILL #0
CIRCLECENTERY .FILL #0
CIRCLECENTERZ .FILL #0

XINDEX .FILL #0
YINDEX .FILL #1
ZINDEX .FILL #2


XOFFSET .FILL #30
YOFFSET .FILL #-10

BLOCK .FILL #41
RADIUS .FILL #20

.END