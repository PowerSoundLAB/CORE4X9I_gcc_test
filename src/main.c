/**
 * @file main.c
 * @author Gleb Gavritukhin
 * @brief 
 * @version 0.1
 * @date 2025-07-27
 * 
 * @copyright Copyright (c) 2025
 * 
 */

#include <stdint.h>

// Адреса регистров RCC и GPIO
#define RCC_AHB1ENR   (*(volatile uint32_t*)0x40023830)  // Тактирование GPIO
#define GPIOD_MODER   (*(volatile uint32_t*)0x40020C00)  // Режим пинов (input/output/alt)
#define GPIOD_ODR     (*(volatile uint32_t*)0x40020C14)  // Выходное значение пинов



// Светодиоды на Discovery F4 подключены к порту D (PD12-PD15)
#define LED_ORANGE    (1 << 12)  // PD12
#define LED_RED       (1 << 13)  // PD13
#define LED_GREEN     (1 << 14)  // PD14
#define LED_BLUE      (1 << 15)  // PD15
#define ALL_LEDS      (LED_ORANGE | LED_RED | LED_GREEN | LED_BLUE)

// Задержка (примитивная, для теста)
void delay(uint32_t ms) {
    for (volatile uint32_t i = 0; i < ms * 2000; i++);
}

/**
 * @brief main function
 * 
 * @return int 
 */
int main(void) {
    // // 1. Включаем тактирование порта D
    RCC_AHB1ENR |= (1 << 3);  // Бит 3: GPIODEN

    // // 2. Настраиваем пины PD12-PD15 на выход (01 в MODER)
    GPIOD_MODER &= ~(0xFF << 24);  // Очищаем биты для PD12-PD15
    GPIOD_MODER |= (0x55 << 24);   // 01010101 -> режим Output

    // 3. Мигаем светодиодами
    while (1) {
        GPIOD_ODR ^= ALL_LEDS;  // Инвертируем состояние всех светодиодов
        delay(500);
    }
}