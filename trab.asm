;nasm -f elf64 trab.asm 
;gcc -m64 -no-pie trab.o -o trab.x

section .note.GNU-stack noexec nowrite progbits ;informa ao linker para desativar permissões de execução na pilha
extern fprintf, fopen, fclose, printf, scanf, atof

section .data
    formato_do_scanf: db "%lf %c %lf", 0
    formato_do_print: db "float1: %lf, char: %c, float2: %lf", 10, 0
    mode: db 'a', 0
    string_: db '%lf %c %lf = %lf', 10, 0
    msg_erro: db '%lf %c %lf = funcionalidade não disponível', 10, 0
    arquivo_saida: db "saida.txt", 0
    _zero: dq 0.0

section .bss
    float1: resq 1
    float2: resq 1
    char: resb 1
    aux : resb 1
    resultado : resq 1
    arquivo resb 16
    
section .text
    global main

ler_argumentos:
    push rbp
    mov rbp, rsp
    push rax
    push rbx
    push rdi
    push rsi

    mov rbx, rsi

    mov rdi, [rbx + 8]
    call atof
    movsd [float1], xmm0

    mov rax, [rbx + 16]
    mov al, [rax]
    mov [char], al

    mov rdi, [rbx + 24]
    call atof
    movsd [float2], xmm0

    pop rsi
    pop rdi
    pop rbx
    pop rax

    mov rsp, rbp
    pop rbp
    ret

main:
    push rbp
    mov rbp, rsp

    cmp rdi, 1
    jne ver_argumentos

    mov rdi, formato_do_scanf
    lea rsi, [float1]
    lea rdx, [char]
    lea rcx, [float2]
    call scanf
    jmp apos_leitura

ver_argumentos:
    cmp rdi, 4
    jne fim

    call ler_argumentos

apos_leitura:
    mov rdi, arquivo_saida
    mov rsi, mode
    call fopen
    mov [arquivo], rax

    movsd xmm0, [float1]
    movsd xmm1, [float2]

    xor rax, rax

    mov al, [char]
    cmp al, 'a'
    je switchAdicao
    cmp al, 's'
    je switchSubtracao
    cmp al, 'm'
    je switchMultiplicacao
    cmp al, 'd'
    je switchDivisao

switchAdicao:
    call adicao
    mov rdi, [arquivo]
    call escrevesolucaoOK
    jmp fim

switchSubtracao:
    call subtracao
    mov rdi, [arquivo]
    call escrevesolucaoOK
    jmp fim

switchMultiplicacao:
    call multiplicacao
    mov rdi, [arquivo]
    call escrevesolucaoOK
    jmp fim

switchDivisao:
    mov r9b, "/"
    mov [aux], r9b

    movsd xmm3, [_zero]
    comisd xmm1, xmm3
    je Erro

    call divisao
    mov rdi, [arquivo]
    call escrevesolucaoOK
    jmp fim

fim:
    mov eax, 60
    xor edi, edi
    syscall

adicao:
    push rbp
    mov rbp, rsp

    vaddsd xmm2, xmm0, xmm1

    mov r9b, "+"
    mov [aux], r9b

    movsd [resultado], xmm2

    mov rsp, rbp
    pop rbp
    ret

subtracao:
    push rbp
    mov rbp, rsp

    vsubsd xmm2, xmm0, xmm1

    mov r9b, "-"
    mov [aux], r9b

    movsd [resultado], xmm2

    mov rsp, rbp
    pop rbp
    ret

multiplicacao:
    push rbp
    mov rbp, rsp

    vmulsd xmm2, xmm0, xmm1

    mov r9b, "*"
    mov [aux], r9b

    movsd [resultado], xmm2

    mov rsp, rbp
    pop rbp
    ret

divisao:
    push rbp
    mov rbp, rsp

    vdivsd xmm2, xmm0, xmm1

    movsd [resultado], xmm2

    mov rsp, rbp
    pop rbp
    ret

escrevesolucaoOK:
    push rbp
    mov rbp, rsp

    lea rsi, [string_]
    movsd xmm0, [float1]
    mov rdx, [aux]
    movsd xmm1, [float2]
    movsd xmm2, [resultado]
    call fprintf

    mov rdi, [arquivo]
    call fclose

    mov rsp, rbp
    pop rbp
    ret

escrevesolucaoNOTOK:
    push rbp
    mov rbp, rsp

    mov rdi, [arquivo]
    lea rsi, [msg_erro]
    movsd xmm0, [float1]
    mov rdx, [aux]
    movsd xmm1, [float2]
    call fprintf

    mov rdi, [arquivo]
    call fclose

    mov rsp, rbp
    pop rbp
    ret

Erro:
    mov rdi, [arquivo]
    call escrevesolucaoNOTOK

