/* * main.c
 * Project: Deterministic Temperature Monitor (Step 1)
 */

#include <stdint.h>

/* Define the external Assembly functions */
extern void led_init(void);
extern void timer_init(void);
extern void timer_wait_1sec(void);
extern void led_toggle(void);

int main(void)
{
    /* 1. Hardware Setup */
    led_init();      // Turn on GPIOA
    timer_init();    // Turn on TIM2 and start counting

    /* 2. The Infinite Loop */
    while(1)
    {
        /* A. Wait for the Timer to say "1 Second has passed" */
        timer_wait_1sec();

        /* B. Do the action */
        led_toggle();
    }
}