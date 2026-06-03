DECLARE SUB drawBox (board AS ANY, startpoint AS ANY, endpoint AS ANY)
TYPE screenpoint
    'an object to hold screen row/col
    row AS INTEGER
    col AS INTEGER
END TYPE

DECLARE SUB bpoint2coord (bp AS ANY, row, col)
DECLARE FUNCTION bpoint2coords! (bp AS ANY, row AS INTEGER, col AS INTEGER)
DECLARE SUB drawPlayerBoats ()
DECLARE SUB setupDemo (playerBoats, computerBoats)

DECLARE SUB initializeBoats ()
DECLARE SUB drawPlayerDock ()

DECLARE SUB drawboard ()
DECLARE SUB initializeBoards ()
DECLARE SUB initializePoints ()

TYPE board
    boardName AS STRING * 64
    startcol AS INTEGER ' screen col to start drawing
    startrow AS INTEGER ' screen row to start drawin
    title AS STRING * 64
END TYPE

TYPE boardpoint
    'object to hold ship parts
    myboard AS board
    row AS INTEGER
    col AS INTEGER
END TYPE

TYPE boat
    shipType AS STRING * 17
    length AS INTEGER
    startpoint AS boardpoint
    startrow AS INTEGER
    startcol AS INTEGER
    endrow   AS INTEGER
    endcol   AS INTEGER
    endpoint AS boardpoint
    hits AS INTEGER
    placed AS INTEGER
    sunk AS INTEGER
END TYPE

DECLARE FUNCTION point2coords! (board AS board, r!, c!)
DECLARE SUB drawBoardG (thisBoard AS board, linec!, titleColor AS INTEGER)
DECLARE SUB drawCells (thisBoard AS board)

DECLARE SUB placeBoat (board AS board, boat AS boat, startrow!, startcol!, endrow!, endcol!)
DIM SHARED playerBoats(0 TO 4) AS boat
DIM SHARED computerBoats(0 TO 4) AS boat
REM DIM SHARED gameBoards(0 TO 4) AS board
DIM SHARED pboard AS board
DIM SHARED cboard AS board
DIM boardName$(64)

CALL initializeBoats
initializeBoards

startrow = 4

SCREEN 12
WIDTH 80, 60
CLS
COLOR 3
LOCATE 1, 31
PRINT "WELCOME TO"
LOCATE 2, 30
PRINT "BATTLEBOATS!";

CALL setupDemo(playerBoats, computerBoats)
curboat = 0

DO WHILE 1
    'make player board
    CALL drawBoardG(pboard, 2, 2)
    'make enemy board
    
    CALL drawBoardG(cboard, 12, 12)
    CALL drawCells(pboard)
    CALL drawCells(cboard)
    CALL drawPlayerBoats
    CALL drawPlayerDock
    LOCATE 50, 1
     INPUT "Enter q to exit", res$
     IF res$ = "q" THEN
      END
     END IF

     playerBoats(curboat).hits = playerBoats(curboat).hits + 1
     IF playerBoats(curboat).hits >= playerBoats(curboat).length THEN
          curboat = curboat + 1
     END IF
           

LOOP

SUB bpoint2coord (bp AS boardpoint, row, col)
    'changes a boardpoint to cursor coordinates
    row = bp.myboard.startrow + 1 + bp.row * 3
    col = bp.myboard.startcol - 1 + bp.col * 3
    'LOCATE 50, 1
    'PRINT row; col
    'LOCATE row, col
    'PRINT "X"
END SUB

FUNCTION bpoint2coords (bp AS boardpoint, row AS INTEGER, col AS INTEGER)
    'converts a boardpoint to screen coords
    startcol = bp.myboard.startcol + bp.col + 2
    startrow = bp.myboard.startrow + bp.col + 4
    LOCATE startrow, startcol
    p = screenpoint
    row = startrow
    col = startcol
    bpoint2coords = p

END FUNCTION

SUB drawboard
    NW = 201
    NE = 187
    SW = 200
    SE = 188
    TOP = 209
    bot = 207
    RIGHT = 182
    LEFT = 199
    MID = 197
    SHD = 176
    rows = 16
    cols = 40
    spacing = 0
    FOR i = 1 TO rows
        ' place a dot every \spacing% cols for each row
        FOR j = 1 TO cols
            IF i = 1 AND j = 1 THEN
                char = NW
            END IF
            IF i = 1 AND j <> 1 THEN
                char = TOP
            END IF
            IF i = 1 AND j = cols THEN
              char = NE
            END IF
            IF i > 1 AND i < rows THEN
                IF j = 1 THEN
                    char = LEFT
                END IF
                IF j > 1 AND j < cols THEN
                    char = MID
                END IF
                IF j = cols THEN
                    char = RIGHT
                END IF
            END IF
            IF i = rows THEN
                'bottom row
                IF j = 1 THEN
                    char = SW
                END IF
                IF j > 1 AND j < cols THEN
                    char = bot
                END IF
                IF j = cols THEN
                    char = SE
                END IF
            END IF
           
            PRINT CHR$(char);
            FOR k = 1 TO spacing
                PRINT " ";
            NEXT k
        NEXT j
        'end row
        PRINT
   
    NEXT i
    ' print shadow
    FOR i = 2 TO cols + 1
        PRINT CHR$(SHD);
    NEXT

END SUB

SUB drawBoardG (thisBoard AS board, linec, titleColor AS INTEGER)
        REM SUB drawBoardG (startrow, startcol, linec, title AS STRING, titleColor AS INTEGER)

        pad = 8
        pady = 12
        rows = 10
        cols = 10
        rowh = 24
        colw = 24

        startx = thisBoard.startcol * 8
        starty = thisBoard.startrow * 8
        title$ = RTRIM$(thisBoard.title$)

        ' start at 1,1
        'print title
        centeringPoint = LEN(title$) / 2
        LOCATE thisBoard.startrow, thisBoard.startcol + 15 - centeringPoint
        COLOR titleColor
        PRINT title$;
        'print column headers (Numbers)
        LOCATE thisBoard.startrow + 2, thisBoard.startcol + 1
        FOR y = 1 TO cols
            PRINT USING "## "; y;
            REM PRINT CHR$(65 + y);
        NEXT
        'print row headers (Letters)
        FOR x = 1 TO rows
            myrow = thisBoard.startrow + 1 + x * 3
            LOCATE myrow, thisBoard.startcol
            PRINT CHR$(64 + x);
        NEXT
       
        'draw horizontals
        FOR x = 0 TO rows
            'start the line on 2nd col from the left
            thisx = startx
            endx = thisx + cols * colw
            thisy = starty + 16 + 24 * x
            LINE (thisx, thisy)-(endx, thisy)
            REM endx = startx + cols * colw
            REM thisy = rowh * x + starty + pad + 32
            REM LINE (startx, thisy)-(endx, thisy), linec
        NEXT
        'draw verticals
        FOR y = 0 TO cols
                thisx = colw * y + startx
                endy = rows * rowh + starty + 16
                LINE (thisx, starty + 16)-(thisx, endy), linec
             
        NEXT
END SUB

SUB drawBoardT
END SUB

SUB drawBox (board AS board, startpoint AS boardpoint, endpoint AS boardpoint)
    row = 0
    col = 0
    CALL bpoint2coord(startpoint, row, col)
    startrow = row
    startcol = col
    CALL bpoint2coord(endpoint, row, col)
    endrow = row
    endcol = col
       
    'convert to ze pixel
    startx = startcol * 8 - 12
    starty = startrow * 8 - 8
    endx = endcol * 8 + 4
    endy = endrow * 8 + 8
   
    'need to go from startpoint to endpoint -1
    'front pixel needs to be a triangle

    LINE (startx, starty)-(endx, endy), 3, BF

END SUB

SUB drawCells (thisBoard AS board)
    'initial cells draw with empty circle
    startx = 8 * thisBoard.startcol
    starty = 8 * thisBoard.startrow
    FOR i = 0 TO 9
        FOR j = 0 TO 9
            CIRCLE (i * 24 + startx + 12, j * 24 + starty + 28), 4, 1
        NEXT
    NEXT
END SUB

SUB drawPlayerBoats
    starty = pboard.startrow * 8
    startx = pboard.startcol * 8
    REM get the screen coords of A-1
    'startpoint = A1
    row = 0
    col = 0
   
    FOR i = 0 TO 4
        'get the ship's coordinates (if placed)
        IF playerBoats(i).placed THEN
            'draw circle
            row = 0
            col = 0
            CALL bpoint2coord(playerBoats(i).startpoint, row, col)
            CIRCLE (col * 8 - 4, row * 8 - 4), 8, 3
            PAINT (col * 8 - 4, row * 8 - 4), 3

            REM CALL drawBox(pboard, playerBoats(i).startpoint, playerBoats(i).endpoint)
            
        END IF
    NEXT


END SUB

SUB drawPlayerDock
    startrow = 40
    startcol = 2
    LOCATE startrow, startcol
    COLOR 7
    PRINT "Ship             Health"
    FOR i = 0 TO 4
        LOCATE startrow + i + 1, 2
        COLOR 7
        PRINT playerBoats(i).shipType
        LOCATE startrow + i + 1, 19
        health = playerBoats(i).length - playerBoats(i).hits
        IF health < 0 THEN
            health = 0
        END IF
        healthBar$ = STRING$(health, CHR$(178))
        hitBar$ = STRING$(playerBoats(i).hits, CHR$(176))
        IF playerBoats(i).hits = 0 THEN
            COLOR 2
        ELSEIF health = 2 THEN
            COLOR 6
        ELSEIF health = 1 THEN
            COLOR 4
        ELSEIF health < playerBoats(i).length THEN
            COLOR 14

        END IF
        REM PRINT playerBoats(i).hits; : PRINT "/"; : PRINT playerBoats(i).length
        PRINT healthBar$; hitBar$;

    NEXT i
END SUB

SUB initializeBoards
    pboard.startcol = 1
    pboard.startrow = 6
    pboard.boardName$ = "Player Board"
    pboard.title$ = "RUBE LONGFELLOW'S FLEET"

    cboard.startcol = 40
    cboard.startrow = 6
    cboard.boardName$ = "Computer Board"
    cboard.title$ = "ENEMY WATERS"
END SUB

SUB initializeBoats
    'setup player boats
    playerBoats(0).shipType = "Aircraft Carrier"
    playerBoats(0).length = 5
    playerBoats(1).shipType = "Battleship"
    playerBoats(1).length = 4
    playerBoats(2).shipType = "Cruiser"
    playerBoats(2).length = 3
    playerBoats(3).shipType = "Destroyer"
    playerBoats(3).length = 2
    playerBoats(4).shipType = "Submarine"
    playerBoats(4).length = 3
    'setup cpu boats
    computerBoats(0).shipType = "Aircraft Carrier"
    computerBoats(0).length = 5
    computerBoats(1).shipType = "Battleship"
    computerBoats(1).length = 4
    computerBoats(2).shipType = "Cruiser"
    computerBoats(2).length = 3
    computerBoats(3).shipType = "Destroyer"
    computerBoats(3).length = 2
    computerBoats(4).shipType = "Submarine"
    computerBoats(4).length = 3
    FOR i = 0 TO 4
        playerBoats(i).hits = 0
        playerBoats(i).sunk = 0
        computerBoats(i).hits = 0
        computerBoats(i).sunk = 0
    NEXT i
END SUB

SUB initializePoints
    rows = 10
    cols = 10
END SUB

SUB oldDrawBoardT
    'grid
    FOR r = 0 TO 10
        IF r < 10 THEN
           'row letter
           REM COLOR 7
           LOCATE toprow + 2 + r * 2, leftcol
           PRINT CHR$(65 + r);
        END IF
       
        'horiz line
        LOCATE toprow + 1 + r * 2, leftcol + 2
        IF r = 0 THEN
            PRINT CHR$(218); STRING$(39, CHR$(196)); CHR$(191)
        ELSEIF r = 10 THEN
            PRINT CHR$(192); STRING$(39, CHR$(196)); CHR$(217)
        ELSE
            PRINT CHR$(195); STRING$(39, CHR$(196)); CHR$(180)
        END IF
    NEXT r
    'verts
    FOR r = 0 TO 9
        FOR c = 0 TO 10
            REM LOCATE toprow + 1 + r * 2, leftCol + 2 + c * 4
            PRINT CHR$(179);
        NEXT c
    NEXT r
END SUB

SUB placeBoat (board AS board, boat AS boat, startrow, startcol, endrow, endcol)
    boat.startpoint.row = startrow
    boat.startpoint.col = startcol
    boat.endpoint.row = endrow
    boat.endpoint.col = endcol
    boat.startpoint.myboard = board
    boat.endpoint.myboard = board
    boat.sunk = 0
    boat.placed = 1
END SUB

FUNCTION point2coords (board AS board, r, c)
    'takes a row / column coordinate on a board, e.g. 1,2
    'and returns the screen row / column in its center
    startcol = board.startcol + 2
    startrow = board.startrow + 4
    p = screenpoint
    p.row = startrow
    p.col = startcol
    LOCATE p.row, p.col
    PRINT "P"
    point2coords = p
END FUNCTION

SUB printis
FOR i = 1 TO 20
  PRINT i;
  FOR j = 1 TO 10
        PRINT j;
  NEXT
  PRINT
 
NEXT
END SUB

SUB setupDemo (playerBoats, computerBoats)
    'setup the player and computer boats for a demo
    'or debug game
    'setup player
    'battle ship...
    'A-1 -> E-1
 
    CALL placeBoat(pboard, playerBoats(0), 1, 1, 5, 1)
    CALL placeBoat(pboard, playerBoats(1), 2, 4, 5, 4)
    CALL placeBoat(pboard, playerBoats(2), 5, 5, 6, 5)
    CALL placeBoat(pboard, playerBoats(3), 7, 7, 7, 9)
    CALL placeBoat(pboard, playerBoats(4), 4, 3, 6, 3)

    CALL placeBoat(cboard, computerBoats(0), 1, 1, 5, 1)
    CALL placeBoat(cboard, computerBoats(1), 2, 4, 5, 4)
    CALL placeBoat(cboard, computerBoats(2), 5, 5, 6, 5)
    CALL placeBoat(cboard, computerBoats(3), 7, 7, 7, 9)
    CALL placeBoat(cboard, computerBoats(4), 4, 3, 6, 3)
END SUB

