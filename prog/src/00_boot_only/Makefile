# OS Boot Sector Makefile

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

$(TARGET): $(SRC)
	$(AS) $(SRC) -o $(TARGET) -l $(LST)

# 実行
run: $(TARGET)
	$(QEMU) -drive format=raw,file=$(TARGET)

# デバッグ実行（シリアルコンソール出力）
debug: $(TARGET)
	$(QEMU) -drive format=raw,file=$(TARGET) -serial stdio -nographic

# Bochs実行（PDFと同じエミュレータ）
run-bochs: $(TARGET)
	$(BOCHS) -f ../../env/bochsrc.bxrc -q

# クリーン
clean:
	rm -f $(TARGET) $(LST) bochsout.txt

.PHONY: all run debug run-bochs clean