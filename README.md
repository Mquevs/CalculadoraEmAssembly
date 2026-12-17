# Calculadora em Ponto Flutuante (NASM x86-64)

Lê dois números em ponto flutuante e um operador, calcula e grava o resultado em `saida.txt`.

**Operadores:** `a` (soma), `s` (subtração), `m` (multiplicação), `d` (divisão). Divisão por zero grava uma mensagem de erro.

## Compilar

```bash
nasm -f elf64 trab.asm
gcc -m64 -no-pie trab.o -o trab.x
```

## Usar

```bash
./trab.x 5.5 a 2.2    # por argumentos
./trab.x              # ou por entrada padrão: 3.0 m 4.0
```

## Saída

Cada operação é acrescentada a `saida.txt`:

```
5.500000 + 2.200000 = 7.700000
```
