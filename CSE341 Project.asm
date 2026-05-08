.MODEL SMALL
.STACK 100H

.DATA

msgTitle db 13,10,'--- Indoor Gaming Booking System ---$'

mainMenu db 13,10,'1. User Menu',13,10,'2. Admin Menu',13,10,'3. Exit',13,10,'Enter choice: $'
userMenu db 13,10,'--- User Menu ---',13,10,'1. Show Slots',13,10,'2. Book Slot',13,10,'3. Confirm Booking',13,10,'4. Back',13,10,'Enter choice: $'
adminMenu db 13,10,'--- Admin Menu ---',13,10,'1. Show Slots',13,10,'2. Cancel Booking',13,10,'3. Check No-show Auto Cancel',13,10,'4. Back',13,10,'Enter choice: $'

msgSlots db 13,10,'Available Slots:',13,10,'$'

slot1 db '1. 10:00 - 11:00  $'
slot2 db '2. 11:00 - 12:00  $'
slot3 db '3. 12:00 - 1:00   $'
slot4 db '4. 1:00 - 2:00    $'
slot5 db '5. 2:00 - 3:00    $'
slot6 db '6. 3:00 - 4:00    $'
slot7 db '7. 4:00 - 5:00    $'

availableMsg db 'Available$'
bookedMsg db 'Booked$'
confirmedMsg db 'Confirmed$'
nameSep db ' - $'
newLine db 13,10,'$'
statusSep db ' | $'
dateOpen db '(D-$'
dateClose db ')$'

; 21 entries = 7 slots * 3 days
slotStatus db 21 dup(0)
bookingDates db 21 dup(0)
memberCount db 21 dup(0)
bookingNames db 441 dup('$')     ; 21 bookings * 21 chars each
bookingCountByDate db 3 dup(0)   ; max 3 bookings per day offset

bookPrompt db 13,10,'Enter slot number to book (1-7): $'
namePrompt db 13,10,'Enter player/group name (max 20 chars): $'
nameSaved db 13,10,'Name saved.$'
bookSuccess db 13,10,'Slot booked successfully!$'
alreadyBooked db 13,10,'This slot is already booked for that day!$'
limitMsg db 13,10,'Booking limit reached for that day (Max 3)!$'

confirmPrompt db 13,10,'Enter slot number to confirm for current day (1-7): $'
confirmSuccess db 13,10,'Booking confirmed!$'
notBookedConfirm db 13,10,'No booking found for current day!$'
alreadyConfirmed db 13,10,'Already confirmed!$'

cancelPrompt db 13,10,'Enter slot number to cancel (1-7): $'
cancelSuccess db 13,10,'Booking cancelled successfully!$'
notBookedMsg db 13,10,'This slot is not booked for that day!$'

invalidMsg db 13,10,'Invalid choice!$'

typePrompt db 13,10,'Booking type: 1. Individual  2. Group : $'
memberPrompt db 13,10,'Enter group member count (1-9): $'
memberText db ' (members: $'
closeBracket db ')$'

currentHour db 0
currentMinute db 0
hourPrompt db 13,10,'Enter current hour (10-17): $'
minutePrompt db 13,10,'Enter current minute (00-59): $'
autoCancelMsg db 13,10,'No-show check completed.$'
invalidTimeMsg db 13,10,'Invalid time entered!$'

systemDay db 0
bookingDay db 0
dateDiff db 0
dateFlag db 0

systemDayPrompt db 13,10,'Enter system current day (01-31): $'
datePrompt2 db 13,10,'Enter booking day (01-31): $'
dateInvalid db 13,10,'Invalid date!$'
dateNotAllowed db 13,10,'Booking allowed only within 2 days!$'
dateOK db 13,10,'Date accepted.$'

tempSlot db 0
tempOffset db 0
foundBooking db 0

.CODE

MAIN PROC

    MOV AX, @DATA
    MOV DS, AX

    CALL INPUT_SYSTEM_DAY

    LEA DX, msgTitle
    CALL PRINT_STRING

MAIN_MENU:
    LEA DX, mainMenu
    CALL PRINT_STRING

    MOV AH, 1
    INT 21H

    CMP AL, '1'
    JE USER_SELECTED

    CMP AL, '2'
    JE ADMIN_SELECTED

    CMP AL, '3'
    JE EXIT_PROGRAM

    LEA DX, invalidMsg
    CALL PRINT_STRING
    JMP MAIN_MENU

USER_SELECTED:

USER_MENU_LOOP:
    LEA DX, userMenu
    CALL PRINT_STRING

    MOV AH, 1
    INT 21H

    CMP AL, '1'
    JE USER_SHOW

    CMP AL, '2'
    JE USER_BOOK

    CMP AL, '3'
    JE USER_CONFIRM

    CMP AL, '4'
    JE MAIN_MENU

    LEA DX, invalidMsg
    CALL PRINT_STRING
    JMP USER_MENU_LOOP

USER_SHOW:
    CALL SHOW_SLOTS
    JMP USER_MENU_LOOP

USER_BOOK:
    CALL BOOK_SLOT
    JMP USER_MENU_LOOP

USER_CONFIRM:
    CALL CONFIRM_BOOKING
    JMP USER_MENU_LOOP

ADMIN_SELECTED:

ADMIN_MENU_LOOP:
    LEA DX, adminMenu
    CALL PRINT_STRING

    MOV AH, 1
    INT 21H

    CMP AL, '1'
    JE ADMIN_SHOW

    CMP AL, '2'
    JE ADMIN_CANCEL

    CMP AL, '3'
    JE ADMIN_NOSHOW

    CMP AL, '4'
    JE MAIN_MENU

    LEA DX, invalidMsg
    CALL PRINT_STRING
    JMP ADMIN_MENU_LOOP

ADMIN_SHOW:
    CALL SHOW_SLOTS
    JMP ADMIN_MENU_LOOP

ADMIN_CANCEL:
    CALL CANCEL_BOOKING
    JMP ADMIN_MENU_LOOP

ADMIN_NOSHOW:
    CALL CHECK_NOSHOW
    JMP ADMIN_MENU_LOOP

EXIT_PROGRAM:
    MOV AX, 4C00H
    INT 21H

MAIN ENDP


PRINT_STRING PROC
    MOV AH, 9
    INT 21H
    RET
PRINT_STRING ENDP


SHOW_SLOTS PROC

    LEA DX, msgSlots
    CALL PRINT_STRING

    LEA DX, slot1
    CALL PRINT_STRING
    MOV SI, 0
    CALL PRINT_SLOT_BOOKINGS

    LEA DX, slot2
    CALL PRINT_STRING
    MOV SI, 1
    CALL PRINT_SLOT_BOOKINGS

    LEA DX, slot3
    CALL PRINT_STRING
    MOV SI, 2
    CALL PRINT_SLOT_BOOKINGS

    LEA DX, slot4
    CALL PRINT_STRING
    MOV SI, 3
    CALL PRINT_SLOT_BOOKINGS

    LEA DX, slot5
    CALL PRINT_STRING
    MOV SI, 4
    CALL PRINT_SLOT_BOOKINGS

    LEA DX, slot6
    CALL PRINT_STRING
    MOV SI, 5
    CALL PRINT_SLOT_BOOKINGS

    LEA DX, slot7
    CALL PRINT_STRING
    MOV SI, 6
    CALL PRINT_SLOT_BOOKINGS

    RET

SHOW_SLOTS ENDP


PRINT_SLOT_BOOKINGS PROC

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV AX, SI
    MOV tempSlot, AL
    MOV tempOffset, 0
    MOV foundBooking, 0
    MOV CX, 3

PSB_LOOP:
    MOV AL, tempOffset
    MOV BL, 7
    MUL BL

    MOV BL, tempSlot
    MOV BH, 0
    ADD AX, BX

    MOV DI, AX

    CMP slotStatus[DI], 0
    JE PSB_NEXT

    MOV foundBooking, 1
    MOV SI, DI
    CALL PRINT_BOOKING_DETAIL

PSB_NEXT:
    INC tempOffset
    LOOP PSB_LOOP

    CMP foundBooking, 0
    JNE PSB_DONE

    LEA DX, availableMsg
    CALL PRINT_STRING

PSB_DONE:
    LEA DX, newLine
    CALL PRINT_STRING

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET

PRINT_SLOT_BOOKINGS ENDP


PRINT_BOOKING_DETAIL PROC

    PUSH AX
    PUSH DX

    LEA DX, statusSep
    CALL PRINT_STRING

    CMP slotStatus[SI], 1
    JE PBD_BOOKED

    LEA DX, confirmedMsg
    CALL PRINT_STRING
    JMP PBD_DATE

PBD_BOOKED:
    LEA DX, bookedMsg
    CALL PRINT_STRING

PBD_DATE:
    LEA DX, dateOpen
    CALL PRINT_STRING

    MOV AL, bookingDates[SI]
    CALL PRINT_2DIGIT

    LEA DX, dateClose
    CALL PRINT_STRING

    CALL PRINT_SLOT_NAME

    POP DX
    POP AX
    RET

PRINT_BOOKING_DETAIL ENDP


PRINT_SLOT_NAME PROC

    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI

    LEA DX, nameSep
    CALL PRINT_STRING

    MOV AX, SI
    MOV BL, 21
    MUL BL

    LEA DX, bookingNames
    ADD DX, AX
    CALL PRINT_STRING

    LEA DX, memberText
    CALL PRINT_STRING

    MOV AL, memberCount[SI]
    ADD AL, 30H
    MOV DL, AL
    MOV AH, 2
    INT 21H

    LEA DX, closeBracket
    CALL PRINT_STRING

    POP SI
    POP DX
    POP BX
    POP AX
    RET

PRINT_SLOT_NAME ENDP


PRINT_2DIGIT PROC

    PUSH AX
    PUSH BX
    PUSH DX

    MOV AH, 0
    MOV BL, 10
    DIV BL

    MOV BH, AH

    MOV DL, AL
    ADD DL, 30H
    MOV AH, 2
    INT 21H

    MOV DL, BH
    ADD DL, 30H
    MOV AH, 2
    INT 21H

    POP DX
    POP BX
    POP AX
    RET

PRINT_2DIGIT ENDP


BOOK_SLOT PROC

    LEA DX, bookPrompt
    CALL PRINT_STRING

    MOV AH, 1
    INT 21H

    SUB AL, 30H

    CMP AL, 1
    JL INVALID_SLOT

    CMP AL, 7
    JG INVALID_SLOT

    DEC AL
    MOV AH, 0
    MOV SI, AX

    CALL CHECK_ADVANCE_DATE

    CMP dateFlag, 1
    JNE BOOK_DONE

    CALL CALC_ENTRY_INDEX

    CMP slotStatus[SI], 0
    JNE ALREADY_BOOKED_LABEL

    MOV BL, dateDiff
    MOV BH, 0

    CMP bookingCountByDate[BX], 3
    JE LIMIT_REACHED

    JMP DO_BOOKING

ALREADY_BOOKED_LABEL:
    LEA DX, alreadyBooked
    CALL PRINT_STRING
    JMP BOOK_DONE

LIMIT_REACHED:
    LEA DX, limitMsg
    CALL PRINT_STRING
    JMP BOOK_DONE

DO_BOOKING:
    MOV AL, bookingDay
    MOV bookingDates[SI], AL

    CALL INPUT_BOOKING_TYPE

    PUSH SI

    MOV AX, SI
    MOV BL, 21
    MUL BL

    LEA SI, bookingNames
    ADD SI, AX

    CALL INPUT_NAME

    POP SI

    MOV slotStatus[SI], 1

    MOV BL, dateDiff
    MOV BH, 0
    INC bookingCountByDate[BX]

    LEA DX, bookSuccess
    CALL PRINT_STRING
    JMP BOOK_DONE

INVALID_SLOT:
    LEA DX, invalidMsg
    CALL PRINT_STRING

BOOK_DONE:
    LEA DX, newLine
    CALL PRINT_STRING
    RET

BOOK_SLOT ENDP


CALC_ENTRY_INDEX PROC

    PUSH AX
    PUSH BX

    MOV AX, SI
    PUSH AX

    MOV AL, dateDiff
    MOV BL, 7
    MUL BL

    POP BX
    ADD AX, BX
    MOV SI, AX

    POP BX
    POP AX
    RET

CALC_ENTRY_INDEX ENDP


INPUT_NAME PROC

    LEA DX, namePrompt
    CALL PRINT_STRING

    MOV CX, 20

NAME_INPUT_LOOP:
    MOV AH, 1
    INT 21H

    CMP AL, 13
    JE NAME_INPUT_DONE

    MOV [SI], AL
    INC SI

    LOOP NAME_INPUT_LOOP

NAME_INPUT_DONE:
    MOV BYTE PTR [SI], '$'

    LEA DX, nameSaved
    CALL PRINT_STRING

    RET

INPUT_NAME ENDP


INPUT_BOOKING_TYPE PROC

    PUSH SI

    LEA DX, typePrompt
    CALL PRINT_STRING

    MOV AH, 1
    INT 21H

    CMP AL, '1'
    JE INDIVIDUAL_TYPE

    CMP AL, '2'
    JE GROUP_TYPE

    LEA DX, invalidMsg
    CALL PRINT_STRING
    MOV AL, 1
    MOV memberCount[SI], AL
    JMP TYPE_DONE

INDIVIDUAL_TYPE:
    MOV AL, 1
    MOV memberCount[SI], AL
    JMP TYPE_DONE

GROUP_TYPE:
    LEA DX, memberPrompt
    CALL PRINT_STRING

    MOV AH, 1
    INT 21H

    SUB AL, 30H

    CMP AL, 1
    JL GROUP_DEFAULT

    CMP AL, 9
    JG GROUP_DEFAULT

    MOV memberCount[SI], AL
    JMP TYPE_DONE

GROUP_DEFAULT:
    MOV AL, 1
    MOV memberCount[SI], AL

TYPE_DONE:
    POP SI
    RET

INPUT_BOOKING_TYPE ENDP


CONFIRM_BOOKING PROC

    LEA DX, confirmPrompt
    CALL PRINT_STRING

    MOV AH, 1
    INT 21H

    SUB AL, 30H

    CMP AL, 1
    JL INVALID_CONFIRM

    CMP AL, 7
    JG INVALID_CONFIRM

    DEC AL
    MOV AH, 0
    MOV SI, AX

    MOV dateDiff, 0
    CALL CALC_ENTRY_INDEX

    CMP slotStatus[SI], 1
    JE DO_CONFIRM

    CMP slotStatus[SI], 2
    JE ALREADY_CONFIRMED_LABEL

    LEA DX, notBookedConfirm
    CALL PRINT_STRING
    JMP CONFIRM_DONE

DO_CONFIRM:
    MOV slotStatus[SI], 2
    LEA DX, confirmSuccess
    CALL PRINT_STRING
    JMP CONFIRM_DONE

ALREADY_CONFIRMED_LABEL:
    LEA DX, alreadyConfirmed
    CALL PRINT_STRING
    JMP CONFIRM_DONE

INVALID_CONFIRM:
    LEA DX, invalidMsg
    CALL PRINT_STRING

CONFIRM_DONE:
    LEA DX, newLine
    CALL PRINT_STRING
    RET

CONFIRM_BOOKING ENDP


CANCEL_BOOKING PROC

    LEA DX, cancelPrompt
    CALL PRINT_STRING

    MOV AH, 1
    INT 21H

    SUB AL, 30H

    CMP AL, 1
    JL INVALID_CANCEL

    CMP AL, 7
    JG INVALID_CANCEL

    DEC AL
    MOV AH, 0
    MOV SI, AX

    CALL CHECK_ADVANCE_DATE

    CMP dateFlag, 1
    JNE CANCEL_DONE

    CALL CALC_ENTRY_INDEX

    CMP slotStatus[SI], 0
    JE NOT_BOOKED_CANCEL

    MOV slotStatus[SI], 0

    MOV BL, dateDiff
    MOV BH, 0

    CMP bookingCountByDate[BX], 0
    JE SKIP_DEC_COUNT

    DEC bookingCountByDate[BX]

SKIP_DEC_COUNT:
    LEA DX, cancelSuccess
    CALL PRINT_STRING
    JMP CANCEL_DONE

NOT_BOOKED_CANCEL:
    LEA DX, notBookedMsg
    CALL PRINT_STRING
    JMP CANCEL_DONE

INVALID_CANCEL:
    LEA DX, invalidMsg
    CALL PRINT_STRING

CANCEL_DONE:
    LEA DX, newLine
    CALL PRINT_STRING
    RET

CANCEL_BOOKING ENDP


CHECK_NOSHOW PROC

    LEA DX, hourPrompt
    CALL PRINT_STRING

    MOV AH, 1
    INT 21H
    SUB AL, 30H
    MOV BL, 10
    MUL BL
    MOV currentHour, AL

    MOV AH, 1
    INT 21H
    SUB AL, 30H
    ADD currentHour, AL

    CMP currentHour, 10
    JL INVALID_TIME

    CMP currentHour, 17
    JG INVALID_TIME

    LEA DX, minutePrompt
    CALL PRINT_STRING

    MOV AH, 1
    INT 21H
    SUB AL, 30H
    MOV BL, 10
    MUL BL
    MOV currentMinute, AL

    MOV AH, 1
    INT 21H
    SUB AL, 30H
    ADD currentMinute, AL

    CMP currentMinute, 59
    JG INVALID_TIME

    MOV SI, 0
    MOV CX, 7

NOSHOW_LOOP:

    CMP slotStatus[SI], 1
    JNE NEXT_NOSHOW_SLOT

    MOV AX, SI
    ADD AL, 10

    CMP currentHour, AL
    JA CANCEL_NOSHOW

    CMP currentHour, AL
    JE CHECK_MINUTE

    JMP NEXT_NOSHOW_SLOT

CHECK_MINUTE:
    CMP currentMinute, 10
    JA CANCEL_NOSHOW
    JMP NEXT_NOSHOW_SLOT

CANCEL_NOSHOW:
    MOV slotStatus[SI], 0

    CMP bookingCountByDate[0], 0
    JE NEXT_NOSHOW_SLOT

    DEC bookingCountByDate[0]

NEXT_NOSHOW_SLOT:
    INC SI
    LOOP NOSHOW_LOOP

    LEA DX, autoCancelMsg
    CALL PRINT_STRING

    LEA DX, newLine
    CALL PRINT_STRING
    RET

INVALID_TIME:
    LEA DX, invalidTimeMsg
    CALL PRINT_STRING

    LEA DX, newLine
    CALL PRINT_STRING
    RET

CHECK_NOSHOW ENDP


CHECK_ADVANCE_DATE PROC

    MOV dateFlag, 0

    LEA DX, datePrompt2
    CALL PRINT_STRING

    MOV AH, 1
    INT 21H
    SUB AL, 30H
    MOV BL, 10
    MUL BL
    MOV bookingDay, AL

    MOV AH, 1
    INT 21H
    SUB AL, 30H
    ADD bookingDay, AL

    CMP bookingDay, 1
    JL INVALID_DATE

    CMP bookingDay, 31
    JG INVALID_DATE

    MOV AL, bookingDay
    CMP AL, systemDay
    JAE SAME_MONTH_CASE

    MOV AL, 31
    SUB AL, systemDay
    ADD AL, bookingDay
    MOV dateDiff, AL
    JMP CHECK_DIFF

SAME_MONTH_CASE:
    MOV AL, bookingDay
    SUB AL, systemDay
    MOV dateDiff, AL

CHECK_DIFF:
    CMP dateDiff, 2
    JG DATE_NOT_ALLOWED

    MOV dateFlag, 1
    LEA DX, dateOK
    CALL PRINT_STRING
    JMP DATE_DONE

DATE_NOT_ALLOWED:
    LEA DX, dateNotAllowed
    CALL PRINT_STRING
    JMP DATE_DONE

INVALID_DATE:
    LEA DX, dateInvalid
    CALL PRINT_STRING

DATE_DONE:
    LEA DX, newLine
    CALL PRINT_STRING
    RET

CHECK_ADVANCE_DATE ENDP


INPUT_SYSTEM_DAY PROC

READ_SYSTEM_DAY:
    LEA DX, systemDayPrompt
    CALL PRINT_STRING

    MOV AH, 1
    INT 21H
    SUB AL, 30H
    MOV BL, 10
    MUL BL
    MOV systemDay, AL

    MOV AH, 1
    INT 21H
    SUB AL, 30H
    ADD systemDay, AL

    CMP systemDay, 1
    JL BAD_SYSTEM_DAY

    CMP systemDay, 31
    JG BAD_SYSTEM_DAY

    RET

BAD_SYSTEM_DAY:
    LEA DX, dateInvalid
    CALL PRINT_STRING
    JMP READ_SYSTEM_DAY

INPUT_SYSTEM_DAY ENDP

END MAIN