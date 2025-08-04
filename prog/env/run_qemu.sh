#!/bin/bash

# QEMU起動スクリプト
# 使用方法: ./run_qemu.sh [boot.img のパス]

# デフォルトのイメージファイル
IMG_FILE="${1:-../src/00_boot_only/boot.img}"

# イメージファイルの存在確認
if [ ! -f "$IMG_FILE" ]; then
    echo "エラー: ブートイメージファイル '$IMG_FILE' が見つかりません"
    exit 1
fi

echo "QEMUを起動しています..."
echo "ブートイメージ: $IMG_FILE"
echo ""
echo "終了するには、QEMUウィンドウを閉じるか、Ctrl+A, X を押してください"
echo ""

# QEMUを起動
qemu-system-x86_64 \
    -drive format=raw,file="$IMG_FILE" \
    -m 128M \
    -cpu max \
    -vga std \
    -monitor stdio