[BITS 16]
[ORG 0x9000]

; 定数定義
SCREEN_WIDTH equ 640
SCREEN_HEIGHT equ 480
VRAM_BASE equ 0xA000
CENTER_X equ 320
CENTER_Y equ 240
STAR_RADIUS equ 200          ; 対角線の半分（400px / 2）

; カーネルの開始
kernel_start:
    ; セグメントレジスタの設定
    mov ax, VRAM_BASE
    mov es, ax
    
    ; 画面をクリア
    call clear_screen
    
    ; 六芒星の頂点座標を計算
    call calc_vertices
    
    ; レベル3: 六芒星を塗りつぶし（XOR方式）
    call fill_hexagram
    
    ; レベル1: 六芒星の線画を描画（塗りつぶし後に再描画）
    call draw_hexagram_lines
    
    ; レベル2: 外接円を描画（塗りつぶし後に再描画）
    call draw_circle
    
    ; 無限ループ
main_loop:
    jmp main_loop

; 画面クリア関数
clear_screen:
    pusha
    xor di, di
    mov cx, (SCREEN_WIDTH * SCREEN_HEIGHT) / 8  ; 4ビット/ピクセルなので8ピクセル/バイト
    xor al, al
    rep stosb
    popa
    ret

; VRAMにピクセルを設定する関数
; 入力: BX = X座標, DX = Y座標, AL = 色
set_pixel:
    pusha
    
    ; 座標チェック
    cmp bx, SCREEN_WIDTH
    jae .exit
    cmp dx, SCREEN_HEIGHT
    jae .exit
    
    ; VGA 640x480x16色モードの簡易描画
    ; 各ピクセルは1ビット、8ピクセル/バイト
    mov ax, dx          ; Y座標
    mov cx, 80          ; 640 / 8 = 80バイト/行
    mul cx              ; AX = Y * 80
    
    mov cx, bx          ; X座標
    shr cx, 3           ; CX = X / 8 (バイトオフセット)
    add ax, cx          ; AX = Y * 80 + X / 8
    mov di, ax          ; DI = VRAMオフセット
    
    ; ビット位置計算
    mov cx, bx
    and cx, 7           ; CX = X % 8 (ビット位置)
    mov al, 0x80        ; 最上位ビット
    shr al, cl          ; 対応ビット位置にシフト
    
    ; ピクセルを設定（白色）
    or [es:di], al
    
.exit:
    popa
    ret

; XORで1ピクセル反転（1bpp想定）
; 入力: BX = X座標, DX = Y座標
toggle_pixel:
    pusha
    
    ; 座標チェック
    cmp bx, SCREEN_WIDTH
    jae .exit
    cmp dx, SCREEN_HEIGHT
    jae .exit

    ; VRAMオフセット計算
    mov ax, dx          ; Y座標
    mov cx, 80          ; 640 / 8 = 80バイト/行
    mul cx              ; AX = Y * 80
    
    mov cx, bx          ; X座標
    shr cx, 3           ; CX = X / 8 (バイトオフセット)
    add ax, cx          ; AX = Y * 80 + X / 8
    mov di, ax          ; DI = VRAMオフセット

    ; ビット位置計算
    mov cx, bx
    and cx, 7           ; CX = X % 8 (ビット位置)
    mov al, 0x80        ; 最上位ビット
    shr al, cl          ; 対応ビット位置にシフト
    
    ; ピクセルを反転（XOR）
    xor [es:di], al
    
.exit:
    popa
    ret

; 水平スパンをXORで塗る
; 入力: BX = x1, SI = x2, DX = y
draw_hline_xor:
    pusha
    
    ; x1 <= x2 になるように交換
    cmp bx, si
    jle .x_ok
    xchg bx, si
    
.x_ok:
    ; 画面境界にクリップ
    cmp bx, 0
    jge .x1_ok
    mov bx, 0
.x1_ok:
    cmp si, SCREEN_WIDTH-1
    jle .x2_ok
    mov si, SCREEN_WIDTH-1
.x2_ok:
    cmp bx, si
    jg .done
    
    ; x1からx2まで描画
.hloop:
    cmp bx, si
    jg .done
    call toggle_pixel      ; BX, DXを使用
    inc bx
    jmp .hloop
    
.done:
    popa
    ret

; 六芒星の頂点座標を計算（描画なし）
calc_vertices:
    pusha
    
    ; 六芒星の6つの頂点を計算 (参考画像に合わせて-90°回転)
    ; 頂点1: -90° (上)
    mov bx, CENTER_X                    ; x = center_x
    mov dx, CENTER_Y
    sub dx, STAR_RADIUS                 ; y = center_y - radius
    mov [vertex1_x], bx
    mov [vertex1_y], dx
    
    ; 頂点2: -30° (右上)
    mov bx, CENTER_X
    add bx, 173                         ; STAR_RADIUS * cos(-30°) = 200 * 0.866 ≈ 173
    mov dx, CENTER_Y
    sub dx, 100                         ; STAR_RADIUS * sin(-30°) = 200 * (-0.5) = -100
    mov [vertex2_x], bx
    mov [vertex2_y], dx
    
    ; 頂点3: 30° (右下)
    mov bx, CENTER_X
    add bx, 173                         ; STAR_RADIUS * cos(30°) = 200 * 0.866 ≈ 173
    mov dx, CENTER_Y
    add dx, 100                         ; STAR_RADIUS * sin(30°) = 200 * 0.5 = 100
    mov [vertex3_x], bx
    mov [vertex3_y], dx
    
    ; 頂点4: 90° (下)
    mov bx, CENTER_X                    ; x = center_x
    mov dx, CENTER_Y
    add dx, STAR_RADIUS                 ; y = center_y + radius
    mov [vertex4_x], bx
    mov [vertex4_y], dx
    
    ; 頂点5: 150° (左下)
    mov bx, CENTER_X
    sub bx, 173                         ; STAR_RADIUS * cos(150°) = 200 * (-0.866) ≈ -173
    mov dx, CENTER_Y
    add dx, 100                         ; STAR_RADIUS * sin(150°) = 200 * 0.5 = 100
    mov [vertex5_x], bx
    mov [vertex5_y], dx
    
    ; 頂点6: 210° (左上)
    mov bx, CENTER_X
    sub bx, 173                         ; STAR_RADIUS * cos(210°) = 200 * (-0.866) ≈ -173
    mov dx, CENTER_Y
    sub dx, 100                         ; STAR_RADIUS * sin(210°) = 200 * (-0.5) = -100
    mov [vertex6_x], bx
    mov [vertex6_y], dx
    
    popa
    ret

; 線を描画する関数（改良ブレゼンハムアルゴリズム）
; 入力: BX = X1, DX = Y1, SI = X2, DI = Y2
draw_line:
    pusha
    
    ; 開始点と終了点を設定
    mov [.x0], bx
    mov [.y0], dx
    mov [.x1], si
    mov [.y1], di
    
    ; dx = abs(x1 - x0)
    mov ax, si
    sub ax, bx
    test ax, ax
    jns .dx_pos
    neg ax
.dx_pos:
    mov [.dx], ax
    
    ; dy = abs(y1 - y0)
    mov ax, di
    sub ax, dx
    test ax, ax
    jns .dy_pos
    neg ax
.dy_pos:
    mov [.dy], ax
    
    ; sx = x0 < x1 ? 1 : -1
    mov ax, 1
    cmp bx, si
    jl .sx_set
    mov ax, -1
.sx_set:
    mov [.sx], ax
    
    ; sy = y0 < y1 ? 1 : -1
    mov ax, 1
    cmp dx, di
    jl .sy_set
    mov ax, -1
.sy_set:
    mov [.sy], ax
    
    ; err = dx - dy
    mov ax, [.dx]
    sub ax, [.dy]
    mov [.err], ax
    
    ; x = x0, y = y0
    mov ax, [.x0]
    mov [.x], ax
    mov ax, [.y0]
    mov [.y], ax
    
.line_loop:
    ; ピクセルを描画
    mov bx, [.x]
    mov dx, [.y]
    mov al, 0x0F
    call set_pixel
    
    ; 終点に到達したか？
    mov ax, [.x]
    cmp ax, [.x1]
    jne .continue
    mov ax, [.y]
    cmp ax, [.y1]
    je .exit
    
.continue:
    ; e2 = 2 * err
    mov ax, [.err]
    shl ax, 1
    mov [.e2], ax
    
    ; if (e2 > -dy)
    mov bx, [.dy]
    neg bx
    cmp ax, bx
    jle .skip_x
    ; err -= dy
    mov ax, [.err]
    sub ax, [.dy]
    mov [.err], ax
    ; x += sx
    mov ax, [.x]
    add ax, [.sx]
    mov [.x], ax
    
.skip_x:
    ; if (e2 < dx)
    mov ax, [.e2]
    cmp ax, [.dx]
    jge .skip_y
    ; err += dx
    mov ax, [.err]
    add ax, [.dx]
    mov [.err], ax
    ; y += sy
    mov ax, [.y]
    add ax, [.sy]
    mov [.y], ax
    
.skip_y:
    jmp .line_loop
    
.exit:
    popa
    ret

.x0: dw 0
.y0: dw 0
.x1: dw 0
.y1: dw 0
.x: dw 0
.y: dw 0
.dx: dw 0
.dy: dw 0
.sx: dw 0
.sy: dw 0
.err: dw 0
.e2: dw 0

; 六芒星の線画を描画
draw_hexagram_lines:
    pusha
    
    ; 頂点座標を計算（重複計算を避けるため、必要な場合のみ）
    call calc_vertices
    
    ; 内側: 六芒星を描画 (2つの三角形)
    ; 第1の三角形を描画 (上向き): 頂点1-3-5-1
    mov bx, [vertex1_x]
    mov dx, [vertex1_y]
    mov si, [vertex3_x]
    mov di, [vertex3_y]
    call draw_line
    
    mov bx, [vertex3_x]
    mov dx, [vertex3_y]
    mov si, [vertex5_x]
    mov di, [vertex5_y]
    call draw_line
    
    mov bx, [vertex5_x]
    mov dx, [vertex5_y]
    mov si, [vertex1_x]
    mov di, [vertex1_y]
    call draw_line
    
    ; 第2の三角形を描画 (下向き): 頂点2-4-6-2
    mov bx, [vertex2_x]
    mov dx, [vertex2_y]
    mov si, [vertex4_x]
    mov di, [vertex4_y]
    call draw_line
    
    mov bx, [vertex4_x]
    mov dx, [vertex4_y]
    mov si, [vertex6_x]
    mov di, [vertex6_y]
    call draw_line
    
    mov bx, [vertex6_x]
    mov dx, [vertex6_y]
    mov si, [vertex2_x]
    mov di, [vertex2_y]
    call draw_line
    
    ; 外側: 正六角形を描画 (外側の頂点を順番に結ぶ: 1→2→3→4→5→6→1)
    ; 頂点1→頂点2
    mov bx, [vertex1_x]
    mov dx, [vertex1_y]
    mov si, [vertex2_x]
    mov di, [vertex2_y]
    call draw_line
    
    ; 頂点2→頂点3
    mov bx, [vertex2_x]
    mov dx, [vertex2_y]
    mov si, [vertex3_x]
    mov di, [vertex3_y]
    call draw_line
    
    ; 頂点3→頂点4
    mov bx, [vertex3_x]
    mov dx, [vertex3_y]
    mov si, [vertex4_x]
    mov di, [vertex4_y]
    call draw_line
    
    ; 頂点4→頂点5
    mov bx, [vertex4_x]
    mov dx, [vertex4_y]
    mov si, [vertex5_x]
    mov di, [vertex5_y]
    call draw_line
    
    ; 頂点5→頂点6
    mov bx, [vertex5_x]
    mov dx, [vertex5_y]
    mov si, [vertex6_x]
    mov di, [vertex6_y]
    call draw_line
    
    ; 頂点6→頂点1 (閉じる)
    mov bx, [vertex6_x]
    mov dx, [vertex6_y]
    mov si, [vertex1_x]
    mov di, [vertex1_y]
    call draw_line
    
    popa
    ret

; 円を描画する関数
draw_circle:
    pusha
    
    mov cx, STAR_RADIUS     ; 半径
    xor si, si              ; X = 0
    mov di, cx              ; Y = 半径
    mov ax, 3
    sub ax, cx
    sub ax, cx              ; D = 3 - 2 * 半径
    mov [.decision], ax
    
.circle_loop:
    ; 8つの対称点を描画
    ; (x, y)
    mov bx, CENTER_X
    add bx, si
    mov dx, CENTER_Y
    add dx, di
    call set_pixel
    
    ; (-x, y)
    mov bx, CENTER_X
    sub bx, si
    mov dx, CENTER_Y
    add dx, di
    call set_pixel
    
    ; (x, -y)
    mov bx, CENTER_X
    add bx, si
    mov dx, CENTER_Y
    sub dx, di
    call set_pixel
    
    ; (-x, -y)
    mov bx, CENTER_X
    sub bx, si
    mov dx, CENTER_Y
    sub dx, di
    call set_pixel
    
    ; (y, x)
    mov bx, CENTER_X
    add bx, di
    mov dx, CENTER_Y
    add dx, si
    call set_pixel
    
    ; (-y, x)
    mov bx, CENTER_X
    sub bx, di
    mov dx, CENTER_Y
    add dx, si
    call set_pixel
    
    ; (y, -x)
    mov bx, CENTER_X
    add bx, di
    mov dx, CENTER_Y
    sub dx, si
    call set_pixel
    
    ; (-y, -x)
    mov bx, CENTER_X
    sub bx, di
    mov dx, CENTER_Y
    sub dx, si
    call set_pixel
    
    ; 次のポイントを計算
    cmp si, di
    jge .circle_done
    
    mov ax, [.decision]
    test ax, ax
    js .decision_negative
    
    ; decision >= 0
    dec di
    mov ax, si
    sub ax, di
    shl ax, 2
    add ax, 10
    add [.decision], ax
    jmp .decision_done
    
.decision_negative:
    ; decision < 0
    mov ax, si
    shl ax, 2
    add ax, 6
    add [.decision], ax
    
.decision_done:
    inc si
    jmp .circle_loop
    
.circle_done:
    popa
    ret

.decision: dw 0

; スパンバッファ（Y座標ごとの左右端）
left_span: times 480 dw 0
right_span: times 480 dw 0

; 三角形のエッジをスパンバッファに記録（ブレゼンハム完全版）
; 入力: BX=x0, DX=y0, SI=x1, DI=y1
edge_to_spans:
    pusha
    ; draw_line と同じ初期化
    mov [.x0], bx
    mov [.y0], dx
    mov [.x1], si
    mov [.y1], di

    ; dx = abs(x1-x0), dy = abs(y1-y0)
    mov ax, si
    sub ax, bx
    test ax, ax
    jns .dx_pos
    neg ax
.dx_pos:
    mov [.dx], ax

    mov ax, di
    sub ax, dx
    test ax, ax
    jns .dy_pos
    neg ax
.dy_pos:
    mov [.dy], ax

    ; sx, sy
    mov ax, 1
    cmp bx, si
    jl .sx_set
    mov ax, -1
.sx_set:
    mov [.sx], ax

    mov ax, 1
    cmp dx, di
    jl .sy_set
    mov ax, -1
.sy_set:
    mov [.sy], ax

    ; err = dx - dy
    mov ax, [.dx]
    sub ax, [.dy]
    mov [.err], ax

    mov ax, [.x0]
    mov [.x], ax
    mov ax, [.y0]
    mov [.y], ax

.e_loop:
    ; この(y)行の left/right を更新（画面外は無視）
    mov ax, [.y]
    cmp ax, 0
    jl .step
    cmp ax, SCREEN_HEIGHT
    jge .step
    mov si, ax
    shl si, 1                   ; y*2 (word index)
    mov bx, [.x]

    ; x を 0..639 にクランプ（念のため）
    cmp bx, 0
    jge .x_ok1
    mov bx, 0
.x_ok1:
    cmp bx, SCREEN_WIDTH-1
    jle .x_ok2
    mov bx, SCREEN_WIDTH-1
.x_ok2:

    ; left[y] = min(left[y], x)
    cmp bx, [left_span + si]
    jge .noL
    mov [left_span + si], bx
.noL:
    ; right[y] = max(right[y], x)
    cmp bx, [right_span + si]
    jle .noR
    mov [right_span + si], bx
.noR:

.step:
    ; 終点？
    mov ax, [.x]
    cmp ax, [.x1]
    jne .cont
    mov ax, [.y]
    cmp ax, [.y1]
    je .done

.cont:
    ; ブレゼンハムの1ステップ
    mov ax, [.err]
    shl ax, 1                   ; e2 = 2*err
    mov [.e2], ax

    mov bx, [.dy]
    neg bx
    cmp ax, bx                  ; if e2 > -dy: err -= dy; x += sx
    jle .skip_x
    mov ax, [.err]
    sub ax, [.dy]
    mov [.err], ax
    mov ax, [.x]
    add ax, [.sx]
    mov [.x], ax
.skip_x:
    mov ax, [.e2]
    cmp ax, [.dx]               ; if e2 < dx:  err += dx; y += sy
    jge .skip_y
    mov ax, [.err]
    add ax, [.dx]
    mov [.err], ax
    mov ax, [.y]
    add ax, [.sy]
    mov [.y], ax
.skip_y:
    jmp .e_loop

.done:
    popa
    ret

.x0:  dw 0
.y0:  dw 0
.x1:  dw 0
.y1:  dw 0
.x:   dw 0
.y:   dw 0
.dx:  dw 0
.dy:  dw 0
.sx:  dw 0
.sy:  dw 0
.err: dw 0
.e2:  dw 0

; スパンバッファを使って三角形を塗りつぶし
; 入力: 三角形の3つの頂点座標をvertex1-3から取得
fill_triangle_by_spans:
    pusha
    
    ; スパンバッファを初期化
    push di
    push si
    push cx
    mov di, 0
    mov cx, 480
.init_loop:
    mov word [left_span + di], 32767   ; 大きな値
    mov word [right_span + di], -32768 ; 小さな値
    add di, 2
    loop .init_loop
    pop cx
    pop si
    pop di
    
    ; 3つのエッジを処理
    ; エッジ1: vertex1 -> vertex2
    mov bx, [.tri_x1]
    mov dx, [.tri_y1]
    mov si, [.tri_x2]
    mov di, [.tri_y2]
    call edge_to_spans
    
    ; エッジ2: vertex2 -> vertex3
    mov bx, [.tri_x2]
    mov dx, [.tri_y2]
    mov si, [.tri_x3]
    mov di, [.tri_y3]
    call edge_to_spans
    
    ; エッジ3: vertex3 -> vertex1
    mov bx, [.tri_x3]
    mov dx, [.tri_y3]
    mov si, [.tri_x1]
    mov di, [.tri_y1]
    call edge_to_spans
    
    ; スパンを描画
    mov dx, 0  ; Y座標
    
.span_loop:
    cmp dx, 480
    jge .span_done
    
    mov di, dx
    shl di, 1  ; Y * 2
    mov bx, [left_span + di]
    mov si, [right_span + di]
    
    ; 有効なスパンかチェック
    cmp bx, 32767
    je .next_span
    cmp si, -32768
    je .next_span
    cmp bx, si
    jg .next_span
    
    ; 水平線を描画
    call draw_hline_xor
    
.next_span:
    inc dx
    jmp .span_loop
    
.span_done:
    popa
    ret

.tri_x1: dw 0
.tri_y1: dw 0
.tri_x2: dw 0
.tri_y2: dw 0
.tri_x3: dw 0
.tri_y3: dw 0

; 六芒星の6つの突出部分を塗りつぶし（XOR方式）
fill_hexagram:
    pusha
    
    ; 第1の三角形（上向き: 頂点1-3-5）をXORで塗りつぶし
    mov ax, [vertex1_x]
    mov [fill_triangle_by_spans.tri_x1], ax
    mov ax, [vertex1_y]
    mov [fill_triangle_by_spans.tri_y1], ax
    
    mov ax, [vertex3_x]
    mov [fill_triangle_by_spans.tri_x2], ax
    mov ax, [vertex3_y]
    mov [fill_triangle_by_spans.tri_y2], ax
    
    mov ax, [vertex5_x]
    mov [fill_triangle_by_spans.tri_x3], ax
    mov ax, [vertex5_y]
    mov [fill_triangle_by_spans.tri_y3], ax
    
    call fill_triangle_by_spans
    
    ; 第2の三角形（下向き: 頂点2-4-6）をXORで塗りつぶし
    mov ax, [vertex2_x]
    mov [fill_triangle_by_spans.tri_x1], ax
    mov ax, [vertex2_y]
    mov [fill_triangle_by_spans.tri_y1], ax
    
    mov ax, [vertex4_x]
    mov [fill_triangle_by_spans.tri_x2], ax
    mov ax, [vertex4_y]
    mov [fill_triangle_by_spans.tri_y2], ax
    
    mov ax, [vertex6_x]
    mov [fill_triangle_by_spans.tri_x3], ax
    mov ax, [vertex6_y]
    mov [fill_triangle_by_spans.tri_y3], ax
    
    call fill_triangle_by_spans
    
    ; XORの結果：
    ; - 重なった中央六角形は2回反転＝元に戻る（背景のまま）
    ; - 周りの6個の三角形は1回だけ塗られる（塗りつぶし状態）
    
    popa
    ret



; 頂点座標の保存領域
vertex1_x: dw 0
vertex1_y: dw 0
vertex2_x: dw 0
vertex2_y: dw 0
vertex3_x: dw 0
vertex3_y: dw 0
vertex4_x: dw 0
vertex4_y: dw 0
vertex5_x: dw 0
vertex5_y: dw 0
vertex6_x: dw 0
vertex6_y: dw 0

; カーネルの終わり
times 4096-($-$$) db 0 