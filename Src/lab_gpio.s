/*
* lab_gpio.s
* Bare Metal Driver for STM32F446RE (nucleo)
*/

.syntax unified
.cpu cortex-m4
.fpu softvfp
.thumb

.global run_gpio_lab

/*ADDRESS DEFINITIONS */
.equ RCC_AHB1ENR,   0x40023830/* RCC => reset and clock control >> it enables the clock for peripherals
as also all the gpio ports are connected to the AHB1 peripheral clock and are effectively dead before
*/

/* GPIOA (LED) */
.equ GPIOA_MODER,   0x40020000/* moder tell us which internal circuit is connected
that is
every moder is exactly 2 bits long
so it has 4 configuration for each
00 --> input
01 --> gp output
10 -->alternate function
11 --> analog*/

.equ GPIOA_ODR,     0x40020014  /* Offset 0x14 is Output Data
why does this has a offset
this is because all the gpio ports are identical
so for the sake of simplicity
each has odr idr at the same place no matter how much bits they need
so offset is there */

/* GPIOC (Button) */
.equ GPIOC_MODER,   0x40020800
.equ GPIOC_IDR,     0x40020810  /* Offset 0x10 is Input Data */

.section .text

run_gpio_lab:
    /* Step 1: Enable Clocks */
    LDR R0, =RCC_AHB1ENR
    LDR R1, [R0]
    ORR R1, R1, #(1<<0)  /* Enable Port A */
    ORR R1, R1, #(1<<2)  /* Enable Port C */
    STR R1, [R0]

    /* Step 2: Configure PA5 as Output */
    LDR R0, =GPIOA_MODER
    LDR R1, [R0]
    BIC R1, R1, #(3<<10) /* Clear bits 10-11 */
    ORR R1, R1, #(1<<10) /* Set bit 10 (Output) */
    STR R1, [R0]

    /* Step 3: Configure PC13 as Input */
    LDR R0, =GPIOC_MODER
    LDR R1, [R0]
    BIC R1, R1, #(3<<26) /* Clear bits 26-27 (Input) */
    STR R1, [R0]

loop:
    /* Step 4: Infinite Loop */
    /* READ Button*/
    LDR R0, =GPIOC_IDR   /* Corrected to IDR */
    LDR R1, [R0]
    TST R1, #(1<<13)     /* Test Bit 13 */
    BEQ button_pressed

button_released:
    /* Turn LED OFF */
    LDR R0, =GPIOA_ODR   /* Corrected to ODR */
    LDR R1, [R0]
    BIC R1, R1, #(1<<5)
    STR R1, [R0]
    B loop

button_pressed:
    /* Turn LED ON */
    LDR R0, =GPIOA_ODR
    LDR R1, [R0]
    ORR R1, R1, #(1<<5)  /* Pin 5 ON */
    STR R1, [R0]
    B loop
