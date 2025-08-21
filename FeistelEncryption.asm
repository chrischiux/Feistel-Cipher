//store bit mask for 8th bit in @mask
@128
D=A
@mask
M=D

//create counter to track loop number
@counter
M=1

//comput 4 keys used for rounds of encryption

//get key 0 from ram[1]
@R1
D=M
@key0
M=D

//setup variable for key 1,2,3
@key1
M=0
@key2
M=0
@key3
M=0


//left shift and store as key
(KEYGEN)
    //loop condition
    @counter
    D=M
    @4
    D=D-A
    @KEYCOMPLETE
    D;JEQ

    //apply bitmask to R1 to get 8th bit and store in @msb(most sig bit of 8bit number)
    @mask
    D=M
    @R1
    D=D&M

    //assume 8th bit is 0, store in @msb
    @msb
    M=0

    //check if 8th bit is 0 or 1
    D=D-1
    @ZERO
    D;JLT

    //most sig bit is 1, store in @msb
    @msb
    M=1
    (ZERO)

    //left shift R1
    @R1
    D=M
    M=D+M

    //add back origional 8th bit to R1
    @msb
    D=M
    @R1
    M=D|M

    //remove 9th bit
    @255
    D=A
    @R1
    M=M&D

    //store new key
    @counter
    D=M
    @key0
    D=A+D
    @keyAddress
    M=D
    @R1
    D=M
    @keyAddress
    A=M
    M=D

    //increment counter
    @counter
    M=M+1

    //jump back to start of loop
    @KEYGEN
    0;JMP


(KEYCOMPLETE)

//setup variable for storing Left and Right results
@left0
@left1
@left2
@left3
@left4
@right0
@right1
@right2
@right3
@right4

//split plaintext(R2) and load into left0
@R2
D=M
@255
A=!A
D=D&A
@left0
M=D
//set counter to 8
@8
D=A
@counter
M=D

(LEFTSHIFT)

    //check loop contition
    @counter
    D=M
    @CONTINUE
    D;JEQ

    //load left0 into D reg
    @left0
    D=M
    //assume msb is 1
    @msb
    M=1
    //check if msb is 1, if not then set @msb to 0
    @NOTZERO
    D;JLT
    //set @msb to 0
    @msb
    M=0

    (NOTZERO)
    //left shift by 1 (left0)
    @left0
    D=M
    M=D+M

    //add back overflow bit
    @msb
    D=M
    @left0
    M=D|M

    //decrement counter
    @counter
    M=M-1

    //jump to start of loop
    @LEFTSHIFT
    0;JMP

//split plaintext(R2) and load into right0
(CONTINUE)
@R2
D=M
//apply mask to only get bit 0-7
@255
D=D&A
//store in right0
@right0
M=D

//setup counter for loop
@counter
M=0

//loop to apply Feistel cipher
(CIPHER)
    //check loop condition
    @counter
    D=M
    @5
    D=D-A
    @COMBINE
    D;JEQ

    //get address of current left
    @counter
    D=M
    @left0
    D=D+A
    @currentLeft
    M=D
    //get address of current right
    @counter
    D=M
    @right0
    D=D+A
    @currentRight
    M=D

    //get address of next left
    @counter
    D=M
    @left0
    D=D+A
    D=D+1
    @nextLeft
    M=D

    //get address of next right
    @counter
    D=M
    @right0
    D=D+A
    D=D+1
    @nextRight
    M=D

    //set next left = current right
    @currentRight
    A=M
    D=M
    @nextLeft
    A=M
    M=D

    //apply function to current right and key
    //get current key
    @counter
    D=M
    @key0
    A=D+A
    //negate key
    D=!M
    @255
    D=D&A
    @currentKey
    M=D

    //currentKey OR currentRight, store in orOutput
    @currentRight
    A=M
    D=D|M
    @orOutput
    M=D

    //!(currentKey AND currentRight), store in andOutput
    @currentKey
    D=M
    @currentRight
    A=M
    D=D&M
    @andOutput
    M=!D
    D=!D

    //orOutput AND !andOutput store in functionOutput
    @orOutput
    D=D&M
    @functionOutput
    M=D

    //current left OR functionOutput store in orOutput
    @currentLeft
    A=M
    D=D|M
    @orOutput
    M=D

    //!(current left AND functionOutput) store in andOutput
    @currentLeft
    A=M
    D=M
    @functionOutput
    D=D&M
    @andOutput
    M=!D
    D=!D

    //orOutput AND !andOutput store in next right
    @orOutput
    D=D&M
    @nextRight
    A=M
    M=D

    //increment counter
    @counter
    M=M+1

    //loop back
    @CIPHER
    0;JMP

(COMBINE)
    @counter
    M=0

    (LEFTSHIFT8)
    @left4
    D=M
    M=D+M
    //check loop condition
    @counter
    M=M+1
    D=M
    @8
    D=D-A
    @LEFTSHIFT8
    D;JLT
    //end of loop

    @left4
    D=M

    @right4
    D=D|M
    @R0
    M=D
(END)
    @END
    0;JMP