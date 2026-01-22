/*
 * main.c
 * Minimal entry point for Assembly Drivers
 */

/* 1. Define the external Assembly function */
extern void run_gpio_lab(void);

/* 2. Standard C Main Function */
int main(void)
{
    /* * NOTE: We are NOT calling HAL_Init() or SystemClock_Config().
     * Why? Because your assembly code (lab_gpio.s) manually writes
     * to the RCC registers to turn on the clocks it needs.
     * The chip will run at the default 16MHz (HSI), which is fine.
     */

    /* Jump to your assembly driver */
    run_gpio_lab();

    /* We will never reach here because run_gpio_lab has an infinite loop */
    while(1)
    {
    }
}
