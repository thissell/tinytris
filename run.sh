#!/bin/bash
set -e

nasm -f bin tetris.asm -o tetris.bin
qemu-system-i386 -drive format=raw,file=tetris.bin
