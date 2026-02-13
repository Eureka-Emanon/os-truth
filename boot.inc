;-----------------  loader和 kernel

LOADER_BASE_ADDR  equ 0x900
LOADER_START_SECTOR  equ 0x2

;-----------------  gdt 描述符属性
; 单个位标志
DESC_G_4K    equ     (1 << 23)   ; 粒度位 (G) G=1时，段界限以4KB为单位
DESC_D_32    equ     (1 << 22)   ; 操作数大小位 (D/B)
DESC_L       equ     (0 << 21)   ; 64位代码标志，0表示32位
DESC_AVL     equ     (0 << 20)   ; 可用位

; 段界限字段
DESC_LIMIT_CODE2  equ (0xF << 16)  ; 段界限 bits 16-19
DESC_LIMIT_DATA2  equ DESC_LIMIT_CODE2
DESC_LIMIT_VIDEO2 equ (0x0 << 16)  ; 视频段界限 显存段0x000B8000 ，这里定义显存段描述符段界限的高4位

; 描述符特权级
DESC_P       equ     (1 << 15)   ; 存在位 P=1表示位于内存
; 方案1：使用二进制，清晰表达DPL的位模式
DESC_DPL_0 equ (0b00 << 13)   ; DPL=00b，特权级0
DESC_DPL_1 equ (0b01 << 13)   ; DPL=01b，特权级1
DESC_DPL_2 equ (0b10 << 13)   ; DPL=10b，特权级2
DESC_DPL_3 equ (0b11 << 13)   ; DPL=11b，特权级3

; 系统标志和类型字段
DESC_S_CODE  equ     (1 << 12)   ; 代码/数据段标志 S=1：代码或数据段；S=0：系统段
DESC_S_DATA  equ     DESC_S_CODE
DESC_S_sys   equ     (0 << 12)   ; 系统段标志

DESC_TYPE_CODE equ   (0x8 << 8)  ; 1000b 代码段类型: EXEC, NON-CONFORMING
DESC_TYPE_DATA equ   (0x2 << 8)  ; 0010b 数据段类型: READ/WRITE, EXPAND-UP

; 高4字节组合
DESC_CODE_HIGH4 equ (0x00 << 24) + DESC_G_4K + DESC_D_32 + \
                   DESC_L + DESC_AVL + DESC_LIMIT_CODE2 + \
                   DESC_P + DESC_DPL_0 + DESC_S_CODE + \
                   DESC_TYPE_CODE + 0x00

DESC_DATA_HIGH4 equ (0x00 << 24) + DESC_G_4K + DESC_D_32 + \
                   DESC_L + DESC_AVL + DESC_LIMIT_DATA2 + \
                   DESC_P + DESC_DPL_0 + DESC_S_DATA + \
                   DESC_TYPE_DATA + 0x00

;显存段为0x000B8000   所以高4字节为0x000B
DESC_VIDEO_HIGH4 equ (0x00 << 24) + DESC_G_4K + DESC_D_32 + \
                    DESC_L + DESC_AVL + DESC_LIMIT_VIDEO2 + DESC_P + \
                    DESC_DPL_0 + DESC_S_DATA + DESC_TYPE_DATA + 0x0B
                    


;----------------- 选择子属性----------------
;selctor；15~3位是index,2位是TI（Table Indicator）,0表示使用GDT，1表示使用LDT，1~0位RPL表示请求特权级
RPL0 equ 0x0
RPL1 equ 0x1  
RPL2 equ 0x2
RPL3 equ 0x3
TI_GDT equ 0x0
TI_LDT equ 0x4

