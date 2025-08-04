# 六芒星OS Makefile
ASM = nasm
BOOT_DIR = boot
SRC_DIR = src
BUILD_DIR = build

# ターゲット定義
.PHONY: all clean run

all: $(BUILD_DIR)/boot.img

# ディレクトリ作成
$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

# ブートローダーのビルド
$(BUILD_DIR)/boot.bin: $(BOOT_DIR)/boot.s | $(BUILD_DIR)
	$(ASM) -f bin -o $@ $<

# カーネルのビルド
$(BUILD_DIR)/kernel.bin: $(SRC_DIR)/kernel.s | $(BUILD_DIR)
	$(ASM) -f bin -o $@ $<

# ブートイメージの作成
$(BUILD_DIR)/boot.img: $(BUILD_DIR)/boot.bin $(BUILD_DIR)/kernel.bin
	# 1.44MBフロッピーディスクイメージを作成
	dd if=/dev/zero of=$@ bs=512 count=2880
	# ブートセクタをコピー
	dd if=$(BUILD_DIR)/boot.bin of=$@ bs=512 count=1 conv=notrunc
	# カーネルをセクタ2からコピー
	dd if=$(BUILD_DIR)/kernel.bin of=$@ bs=512 seek=1 conv=notrunc

# QEMUで実行
run: $(BUILD_DIR)/boot.img
	qemu-system-i386 -fda $<

# Bochsで実行（Bochs設定ファイルが必要）
bochs: $(BUILD_DIR)/boot.img
	bochs -f bochsrc.bxrc -q

# クリーンアップ
clean:
	rm -rf $(BUILD_DIR)

# ビルド情報の表示
info:
	@echo "六芒星OS ビルドシステム"
	@echo "========================"
	@echo "使用可能なターゲット："
	@echo "  all    - フルビルド"
	@echo "  run    - QEMUで実行"
	@echo "  bochs  - Bochsで実行"
	@echo "  clean  - ビルドファイルを削除"
	@echo "  info   - この情報を表示" 