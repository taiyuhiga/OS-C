# 05_func_puts Makefile

# ツール
AS = nasm
QEMU = qemu-system-x86_64
BOCHS = bochs

# ターゲット
TARGET = boot.img
SRC = boot.s
LST = boot.lst

# ビルドルール
all: $(TARGET)

$(TARGET): $(SRC) ../include/macro.s ../modules/real/puts.s
	$(AS) -f bin $(SRC) -o $(TARGET) -l $(LST)

# 実行
run: $(TARGET)
	$(QEMU) -drive format=raw,file=$(TARGET)

# Bochs実行
run-bochs: $(TARGET)
	$(BOCHS) -f bochsrc.bxrc -q

# クリーン
clean:
	rm -f $(TARGET) $(LST) bochsout.txt

.PHONY: all run run-bochs clean