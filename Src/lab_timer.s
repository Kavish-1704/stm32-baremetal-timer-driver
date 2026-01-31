.syntax unified
.cpu cortex m4
.thumb
.global led_init
.global timer_init
.global timer_wait_1sec
.global led_toggle
/* The address of the registers */

/* RCC clock control*/
.equ RCC_BASE,  0x40023800
.equ RCC_AHB1ENR, 0x30
.equ RCC_APB1ENR, 0x40

/* GPIOA port A*/
.equ GPIOA_BASE, 0x40020000 
.equ GPIOA_MODER, 0x00
.equ GPIOA_ODR, 0x14

/* TIM2(The Heartbeat timer )*/

/*Timer input clock
        ↓
      PSC  → slows clock
        ↓
      CNT  → counts ticks
        ↓
      ARR  → limit value
        ↓
   Update Event (UIF)*/
.equ TIM2_BASE, 0x40000000/*THIS IS THE BASE ADDRESS OF THE TIMER 2 */
.equ TIM2_CR1, 0x00/*THIS IS THE CONTROL REGISTER 1 (THERE ARE 2 CONTROL REGISTERS IN TIMER 
2 BUT THE MOST IMPORTANT IS CR1)
While the tim2 is a 32 bit timer the control register 1 is a 16 bit register where the lower 
16 bits are only addressable whle the upper 16 bits are reserved for furthur updates 
to the mcu
What does the CR1 of mcu controls??
1.CEN(counter enable)
2.DIR(direction)
3.CMS(center-aliged mode)
4.ARPE(auto-reload preload)
5.OPM(one-pulse mode)
*/
.equ TIM2_SR, 0x10/*This is the status register of the timer2
It holds the status flags set by the timer hardware
*/
.equ TIM2_PSC, 0x28/*This is prescalar register 
it divides the timer input clock before it reaches the counter 
i.e it slows down the timer 
Counter clock = f_TIM / (N + 1) where f_TIM is the clock speed of the mcu whereas N is the final clock speed you want the specific task to be performed on
the real reason behind having psc is that 
the normal clock speed of an mcu is very fast and not human readable we need to slow it down so that the data can be analysed */
.equ TIM2_ARR, 0x2C/*This is the auto-reload register 
it is used to tell the timer hardware to when register an even that is after how many clock count
i.e it defined the maximum value the timer clock (CNT)can reach before the timer resets/reloads the event
*/

// Initializing the led (PA5)
led_init:
            // firstly enabling the gpioa clocks
            LDR R0, =RCC_BASE
            LDR R1, [R0, #RCC_AHB1ENR]
            ORR R1, R1, #(1<<0)
            STR R1, [R0,#RCC_AHB1ENR]

            // setting the PA5 TO OUTPUT MODE
            LDR R0, =GPIOA_BASE
            LDR R1,[R0,#GPIOA_MODER]
            BIC R1, R1, #(3<<10)
            ORR R1,R1,#(1<<10)
            STR R1,[R0,#GPIOA_MODER]
            BX LR // This is the assembly equivalent ot return it mean 
            //BX => branch and exchange LR => link register , the link register is a special register R14 that stores the return address and this command is used to end a function and return before the starting of this function
timer_init:
            // Enabling the clock for the timer 
            LDR R0, = RCC_BASE
            LDR R1,[R0,#RCC_APB1ENR]
            ORR R1,R1,#(1<<0)
            STR R1,[R0,#RCC_APB1ENR]

            // firstly setting the prescalar value
            /*Math for the prescalar value
            Target = 1ms tick(1kHz) Input = 16 MHz
            Then math ==> 16000000/16000
            and register value = math -1
            therefore the register value will be 15999
            */

            LDR R0, = TIM2_BASE
            LDR R1, =15999
            STR R1,[R0,#TIM2_PSC]
            /*Setting the auto-reload reset
            Target is 1 sec i.e 1000ms
            therefore 1000 tics of 1ms each
            hence register value = tics per second - 1
            i.e 999*/

            
            LDR R1, = 999
            STR R1,[R0,#TIM2_ARR]
            
            // NOW ENABLING THE COUNTER 
            LDR R1, [R0,#TIM2_CR1]
            ORR R1,R1,#(1<<0)
            STR R1,[R0,#TIM2_CR1]
            BX LR

// NOW WE WILL MAKE THE HEARTBEAT OF THE TIMER I.E WE WILL MAKE A WAIT LOOP FOR THE LED 
timer_wait_1sec:
        LDR R0, =TIM2_BASE
wait_loop:
        // first read the status flag 
        LDR R1,[R0,#TIM2_SR]
        /*So basically what is happening is that we are checking the zero falg(update inturrupt flag) basically we will check when it is 1 i.e that bit is up i.e a whole counter has been completed and if it is 0 then wait in the loop*/
        TST R1, #(1<<0)
        BEQ wait_loop
        // now if there is a flag then first clear the flag 
        BIC R1,R1,#(1<<0)
        STR R1, [R0,#TIM2_SR]
        BX LR
// TOGGLE LED 

led_toggle:
        LDR R0, = GPIOA_BASE
        LDR R1, [R0,#GPIOA_ODR]
        EOR R1, R1, #(1<<5)
        STR R1, [R0,#GPIOA_ODR]
        BX LR




















