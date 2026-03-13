// # Copyright (C) 2025, Advanced Micro Devices, Inc. All rights reserved.
// # SPDX-License-Identifier: MIT

#include <string.h>

#include <zephyr/kernel.h>
#include <zephyr/sys/printk.h>
#include <zephyr/drivers/gpio.h>

#define STACKSIZE 256
#define PRIORITY 7

// Create device tree structures for the gpio being used
static const struct gpio_dt_spec led0_green = GPIO_DT_SPEC_GET(DT_NODELABEL(led0_green), gpios);
static const struct gpio_dt_spec led1_green = GPIO_DT_SPEC_GET(DT_NODELABEL(led1_green), gpios);
static const struct gpio_dt_spec led2_green = GPIO_DT_SPEC_GET(DT_NODELABEL(led2_green), gpios);
static const struct gpio_dt_spec led3_green = GPIO_DT_SPEC_GET(DT_NODELABEL(led3_green), gpios);
static const struct gpio_dt_spec led0_red = GPIO_DT_SPEC_GET(DT_NODELABEL(led0_red), gpios);
static const struct gpio_dt_spec led1_red = GPIO_DT_SPEC_GET(DT_NODELABEL(led1_red), gpios);
static const struct gpio_dt_spec led2_red = GPIO_DT_SPEC_GET(DT_NODELABEL(led2_red), gpios);
static const struct gpio_dt_spec led3_red = GPIO_DT_SPEC_GET(DT_NODELABEL(led3_red), gpios);
static const struct gpio_dt_spec led0_blue = GPIO_DT_SPEC_GET(DT_NODELABEL(led0_blue), gpios);
static const struct gpio_dt_spec led1_blue = GPIO_DT_SPEC_GET(DT_NODELABEL(led1_blue), gpios);
static const struct gpio_dt_spec led2_blue = GPIO_DT_SPEC_GET(DT_NODELABEL(led2_blue), gpios);
static const struct gpio_dt_spec led3_blue = GPIO_DT_SPEC_GET(DT_NODELABEL(led3_blue), gpios);

// reference the structures in an array that we'll walk through
static const struct gpio_dt_spec* leds[] = {
   &led0_green, &led1_green, &led2_green, &led3_green,
   &led0_red,   &led1_red,   &led2_red,   &led3_red,
   &led0_blue,  &led1_blue,  &led2_blue,  &led3_blue,
};

// LED Thread
static void led_thread_main(void *dummy1, void *dummy2, void *dummy3) {
  // configure all gpio as outputs
  for(unsigned ix=0; ix<sizeof(leds)/sizeof(leds[0]); ix++) {
    gpio_pin_configure_dt(leds[ix], GPIO_OUTPUT);
  }

  unsigned active_led = 0;
  while(1) {
    for(unsigned ix=0; ix<sizeof(leds)/sizeof(leds[0]); ix++) {
      // set active led, clear others
      gpio_pin_set_dt(leds[ix], ix==active_led);
    }
    
    k_msleep(150);
    
    // rotate through active LEDs
    if (++active_led >= sizeof(leds)/sizeof(leds[0])) {
      active_led = 0;
    }

    // write something to STDOUT to show its different to the shell console
    puts(__FILE__);
  }
}

// define this thread for later creation
K_THREAD_DEFINE(led_thread, STACKSIZE, led_thread_main, NULL, NULL, NULL, PRIORITY, 0, 0);
