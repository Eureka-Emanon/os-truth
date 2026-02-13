%include "boot.inc"
;cs=0x07c0 ip=0x0000
SECTION MBR vstart=0x7c00
;使用暂且不使用的寄存器备份另一个寄存器的值
;将即将使用的寄存器压栈是更通用的备份操作
;使用前push，使用后pop
;可参考函数参数的压栈
    mov ax,cs
    mov ds,ax
    mov es,ax
    mov ss,ax
    mov fs,ax
    mov sp,0x7c00
    mov ax,0xb800 ;显存位置
    mov gs,ax
;段寄存器不能被立即数赋值
;保证数据段(DS)、附加段(ES)、栈段(SS)的基址与代码段(CS)完全一致,代码中的变量都通过相同的段基址访问
;cs寄存器的值由bios决定，为0x0000或0x07c0

;INT 0x10 功能号:0x06 功能描述:上卷窗口清屏
;------------------------------------------------------
;输入:
;AH 功能号= 0x06
;AL = 上卷的行数(如果为0，表示全部)
;BH = 上卷行属性
;(CL,CH) = 窗口左上角的(X,Y)位置
;(DL,DH) = 窗口右下角的(X,Y)位置
;无返回值:
    mov ax,0x600
    mov bx,0x700
    mov cx,0         ; 左上角: (0,0)
    mov dx,0x184f    ; 右下角: (80,25)
                     ; VGA文本模式中，一行只能容纳80个字符，共25行
                     ; 下标从0开始，所以0x18=24，0x4f=79
    int 0x10

; 输出背景色绿色，前景色红色，并且跳动的字符串"1 MBR"
    mov byte [gs:0x00],'1'
    mov byte [gs:0x01],0xA4    ; A表示绿色背景闪烁，4表示前景色为红色

    mov byte [gs:0x02],' '
    mov byte [gs:0x03],0xA4

    mov byte [gs:0x04],'M'
    mov byte [gs:0x05],0xA4

    mov byte [gs:0x06],'B'
    mov byte [gs:0x07],0xA4

    mov byte [gs:0x08],'R'
    mov byte [gs:0x09],0xA4

    mov eax,LOADER_START_SECTOR ; 起始扇区lba地址
    mov bx,LOADER_BASE_ADDR     ; 写入的地址
    mov cx,4                    ; 待读入的扇区数
    call rd_disk_m_16           ; 以下读取程序的起始部分（一个扇区）

    jmp LOADER_BASE_ADDR

;-------------------------------------------------------------------------------
;功能:读取硬盘n个扇区
;eax=LBA扇区号
;bx=将数据写入的内存地址
;cx=读入的扇区数
;-------------------------------------------------------------------------------
rd_disk_m_16:
    mov esi,eax    ; 备份eax
    mov di,cx      ; 备份cx
;esi,di常用于备份寄存器
;读写硬盘:
;第1步：设置要读取的扇区数
;in 和 out 这两条用于端口I/O的指令，其源或目的操作数中的端口地址，必须由 dx 寄存器（对于16位端口地址）或一个立即数（对于8位端口地址）来指定

;端口操作，bios中断使用的寄存器，查操作手册

    mov dx,0x1f0

;0x1f0是缓冲用的端口

.go_on_read:
    in ax,dx
    mov [bx],ax
;[bx]:ds*16+bx指向的内存空间
;x86复杂指令集，允许内存操作数直接参与运算
    add bx,2
;bx向后2个字节
    loop .go_on_read
;cx--,直到cx=0
    ret

times 510-($-$$) db 0
db 0x55,0xaa
