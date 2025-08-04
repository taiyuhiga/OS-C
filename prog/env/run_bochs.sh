#!/bin/bash

# Bochs起動スクリプト
# 使用方法: ./run_bochs.sh

# 設定ファイルのパス
CONFIG_FILE="bochsrc.bxrc"

# イメージファイルの存在確認
IMG_FILE="../src/00_boot_only/boot.img"
if [ ! -f "$IMG_FILE" ]; then
    echo "エラー: ブートイメージファイル '$IMG_FILE' が見つかりません"
    echo "prog/env ディレクトリから実行してください"
    exit 1
fi

# 設定ファイルの存在確認
if [ ! -f "$CONFIG_FILE" ]; then
    echo "エラー: Bochs設定ファイル '$CONFIG_FILE' が見つかりません"
    exit 1
fi

echo "Bochsを起動しています..."
echo "ブートイメージ: $IMG_FILE"
echo ""
echo "PDFと同じように、エラーが出たら 'continue' を選択してください"
echo "終了するには、Bochsウィンドウを閉じるか、コンソールで 'quit' と入力してください"
echo ""

# Bochsを起動
bochs -f "$CONFIG_FILE" -q