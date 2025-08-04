[BITS 16]
[ORG 0x7C00]

; ブートローダーの開始
start:
    ; セグメントレジスタの初期化
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov sp, 0x7C00

    ; VGAモード 640x480x16色に設定
    mov ax, 0x0012      ; VGAモード 18h (640x480x16色)
    int 0x10

    ; カーネルを0x9000にロード
    mov ax, 0x0000      ; セグメント
    mov es, ax
    mov bx, 0x9000      ; オフセット

    ; カーネルをディスクから読み込み
    mov ah, 0x02        ; ディスク読み込み機能
    mov al, 8           ; 読み込むセクタ数（カーネル用）
    mov ch, 0           ; シリンダ番号
    mov cl, 2           ; セクタ番号（2番目から開始）
    mov dh, 0           ; ヘッド番号
    mov dl, 0           ; ドライブ番号
    int 0x13

    ; カーネルにジャンプ
    jmp 0x0000:0x9000

    ; 無限ループ（エラー時）
hang:
    jmp hang

; ブートセクタの最後（512バイト）
times 510-($-$$) db 0
dw 0xAA55 