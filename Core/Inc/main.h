/* USER CODE BEGIN Header */
/**
  ******************************************************************************
  * @file           : main.h
  * @brief          : Header for main.c file.
  *                   This file contains the common defines of the application.
  ******************************************************************************
  * @attention
  *
  * Copyright (c) 2025 STMicroelectronics.
  * All rights reserved.
  *
  * This software is licensed under terms that can be found in the LICENSE file
  * in the root directory of this software component.
  * If no LICENSE file comes with this software, it is provided AS-IS.
  *
  ******************************************************************************
  */
/* USER CODE END Header */

/* Define to prevent recursive inclusion -------------------------------------*/
#ifndef __MAIN_H
#define __MAIN_H

#ifdef __cplusplus
extern "C" {
#endif

/* Includes ------------------------------------------------------------------*/
#include "stm32f4xx_hal.h"

/* Private includes ----------------------------------------------------------*/
/* USER CODE BEGIN Includes */
#include "types_h.h"
/* USER CODE END Includes */

/* Exported types ------------------------------------------------------------*/
/* USER CODE BEGIN ET */

/* USER CODE END ET */

/* Exported constants --------------------------------------------------------*/
/* USER CODE BEGIN EC */

/* USER CODE END EC */

/* Exported macro ------------------------------------------------------------*/
/* USER CODE BEGIN EM */

/* USER CODE END EM */

void HAL_TIM_MspPostInit(TIM_HandleTypeDef *htim);

/* Exported functions prototypes ---------------------------------------------*/
void Error_Handler(void);

/* USER CODE BEGIN EFP */
extern uint32_t my_utoa(uint8_t * buf, uint32_t data);
extern uint32_t my_itoa(uint8_t * buf, uint32_t data);
extern void my_htoa32(uint8_t * buf, uint32_t data);
/* USER CODE END EFP */

/* Private defines -----------------------------------------------------------*/
#define RD_Pin GPIO_PIN_0
#define RD_GPIO_Port GPIOA
#define RS_Pin GPIO_PIN_1
#define RS_GPIO_Port GPIOA
#define WR_Pin GPIO_PIN_2
#define WR_GPIO_Port GPIOA
#define CS_Pin GPIO_PIN_3
#define CS_GPIO_Port GPIOA
#define T_PEN_Pin GPIO_PIN_4
#define T_PEN_GPIO_Port GPIOA
#define T_CLK_Pin GPIO_PIN_5
#define T_CLK_GPIO_Port GPIOA
#define T_MISO_Pin GPIO_PIN_6
#define T_MISO_GPIO_Port GPIOA
#define T_MOSI_Pin GPIO_PIN_7
#define T_MOSI_GPIO_Port GPIOA
#define DB00_Pin GPIO_PIN_0
#define DB00_GPIO_Port GPIOB
#define DB01_Pin GPIO_PIN_1
#define DB01_GPIO_Port GPIOB
#define DB02_Pin GPIO_PIN_2
#define DB02_GPIO_Port GPIOB
#define DB10_Pin GPIO_PIN_10
#define DB10_GPIO_Port GPIOB
#define DB11_Pin GPIO_PIN_11
#define DB11_GPIO_Port GPIOB
#define DB12_Pin GPIO_PIN_12
#define DB12_GPIO_Port GPIOB
#define DB12B13_Pin GPIO_PIN_13
#define DB12B13_GPIO_Port GPIOB
#define DB14_Pin GPIO_PIN_14
#define DB14_GPIO_Port GPIOB
#define DB15_Pin GPIO_PIN_15
#define DB15_GPIO_Port GPIOB
#define T_CS_Pin GPIO_PIN_8
#define T_CS_GPIO_Port GPIOA
#define DB03_Pin GPIO_PIN_3
#define DB03_GPIO_Port GPIOB
#define DB04_Pin GPIO_PIN_4
#define DB04_GPIO_Port GPIOB
#define DB05_Pin GPIO_PIN_5
#define DB05_GPIO_Port GPIOB
#define DB06_Pin GPIO_PIN_6
#define DB06_GPIO_Port GPIOB
#define DB07_Pin GPIO_PIN_7
#define DB07_GPIO_Port GPIOB
#define DB08_Pin GPIO_PIN_8
#define DB08_GPIO_Port GPIOB
#define DB09_Pin GPIO_PIN_9
#define DB09_GPIO_Port GPIOB

/* USER CODE BEGIN Private defines */

/* USER CODE END Private defines */

#ifdef __cplusplus
}
#endif

#endif /* __MAIN_H */
