CC = arm-none-eabi-gcc
OBJCOPY = arm-none-eabi-objcopy
FLASHINTERFASE = openocd
FLASHERCONFIG = "C:/ProgramData/chocolatey/lib/openocd/tools/install/share/openocd/scripts/interface/stlink.cfg"
TARGETCONFIG = "C:/ProgramData/chocolatey/lib/openocd/tools/install/share/openocd/scripts/target/stm32f4x.cfg"

# Флаги компиляции
CFLAGS = -g -O0 -Wall
CFLAGS += -mthumb -mcpu=cortex-m4 -mfloat-abi=hard -mfpu=fpv4-sp-d16
# CFLAGS += -I ./inc -I ./lib/inc -I ./lib/STM32F4xx_StdPeriph_Driver/inc -I ./src
CFLAGS += -MMD -MP  # Генерация зависимостей
CFLAGS += -nostdlib -ffreestanding

LDFLAGS = -T ./STM32F429NIHX_FLASH.ld
LDFLAGS += -Wl,-Map=$(BUILD_DIR)/$(TARGET).map

# Директории
SRC_DIR := src
BUILD_DIR := build
OBJ_DIR := $(BUILD_DIR)/obj

# Исходные файлы
C_SRCS := $(wildcard $(SRC_DIR)/*.c)
ASM_SRCS := $(wildcard $(SRC_DIR)/*.S)

# Объектные файлы (правильное преобразование путей)
C_OBJS := $(patsubst $(SRC_DIR)/%.c,$(OBJ_DIR)/%.o,$(C_SRCS))
ASM_OBJS := $(patsubst $(SRC_DIR)/%.s,$(OBJ_DIR)/%.o,$(ASM_SRCS))
OBJS := $(C_OBJS) $(ASM_OBJS)

# Имя выходного файла
TARGET = CORE4X9I_gcc_test

.PHONY: all clean burn

# Основная цель
all: $(BUILD_DIR)/$(TARGET).bin

# Создание elf-файла
$(BUILD_DIR)/$(TARGET).elf: $(OBJS)
	$(CC) $(CFLAGS) $(LDFLAGS) $^ -o $@

# Правило для компиляции C-файлов
$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c | $(OBJ_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Правило для ассемблерных файлов
$(OBJ_DIR)/%.o: $(SRC_DIR)/%.s | $(OBJ_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Создание bin-файла
$(BUILD_DIR)/$(TARGET).bin: $(BUILD_DIR)/$(TARGET).elf
	$(OBJCOPY) -O binary $< $@

# Windows-совместимое создание директорий
$(OBJ_DIR):
	@if not exist "$(subst /,\,$@)" mkdir "$(subst /,\,$@)"

# Правило создания директорий (Windows-совместимое)
$(BUILD_DIR):
	@if not exist "$(subst /,\,$@)" mkdir "$(subst /,\,$@)"

# Для Windows
RMDIR := rmdir /s /q

clean:
	@if exist "$(BUILD_DIR)" ( \
		del /Q /S "$(BUILD_DIR)\*" >nul 2>&1 & \
		for /D %%d in ("$(BUILD_DIR)\*") do @rmdir /Q /S "%%d" >nul 2>&1 \
	)

burn: $(BUILD_DIR)/$(TARGET).elf
	$(FLASHINTERFASE) -f $(FLASHERCONFIG) -f $(TARGETCONFIG) \
	-c init \
	-c "program $< verify reset exit" \
	-c reset -c exit


# Подключаем сгенерированные зависимости
-include $(wildcard $(SRC_DIR)/*.d)

