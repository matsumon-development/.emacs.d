;;; keybind-manage.el --- 全キーバインド定義 -*- lexical-binding: t; -*-

;;; Commentary:

;; 全キーバインド定義を集約する。各パッケージの設定側にはキーを書かず、
;; ここへまとめる(何を有効化するか と どのキーで呼ぶか を分離する)。
;; conf/*.el で定義した関数・キーマップを参照するため、load順の都合で最後に読み込む。

;;; Code:

;;ファイル操作系
;; アイコン付き補完(nerd-icons-ivy-rich)は counsel 系コマンドにのみ表示変換を
;; 登録するため、素の find-file ではアイコンが出ない。counsel-find-file を使う。
(bind-key "SPC f f" 'counsel-find-file evil-normal-state-map)
(bind-key "SPC f s" 'save-buffer evil-normal-state-map)
(bind-key "SPC f r" 'counsel-recentf evil-normal-state-map)
(bind-key "SPC f c" 'copy-file evil-normal-state-map)


;;取り消し
;; emacs-mac は Command キーを Meta として扱うため、macOSの癖で Cmd+Z(=M-z)を押すと
;; 既定の zap-to-char(次に打った文字まで一気に削除)の入力待ちになり、事故の元になる。
;; zap-to-char は使っていないので、Cmd+Z をmacOSと同じ「取り消し」にする。
;; evil-undo-system は未設定(Emacs標準のundo)なので、normal の u と同じ動きになる。
(global-set-key (kbd "M-z") #'undo)


;;終了
(bind-key "SPC q R" 'restart-emacs evil-normal-state-map)
(bind-key "SPC q q" 'kill-emacs evil-normal-state-map)


;;バッファー系
(bind-key "SPC b d" 'kill-current-buffer evil-normal-state-map)
(bind-key "SPC b x" 'kill-buffer-and-window evil-normal-state-map)
(bind-key "SPC b b" 'switch-to-buffer evil-normal-state-map)
(bind-key "SPC b n" 'next-buffer evil-normal-state-map)
(bind-key "SPC b p" 'switch-to-prev-buffer evil-normal-state-map)


;;ディレイド
;; dired-modeはevil-set-initial-stateでemacs-stateに固定している(package-manage.el)ため、
;; evilに邪魔されず素のdired-mode-mapへのbind-keyがそのまま効く。
(with-eval-after-load 'dired
  (bind-key "C-b" 'switch-to-buffer dired-mode-map)
  (bind-key "RET" 'dired-find-alternate-file dired-mode-map)
  (bind-key "a"   'dired-find-file dired-mode-map)
  (bind-key "q"   'my/dired-quit-window dired-mode-map)
  (bind-key "i"   'dired-subtree-insert dired-mode-map)
  (bind-key "I"   'dired-subtree-remove dired-mode-map)
  ;; Finder/rangerのように、h=親ディレクトリへ、l=開く、で1ペインのまま素早く移動する
  ;; (lはネイティブでは dired-do-redisplay だが、Finder的な移動を優先する)
  (bind-key "h" 'dired-up-directory dired-mode-map)
  (bind-key "l" 'dired-find-alternate-file dired-mode-map)
  ;; 現在diredで開いているフォルダをカレントディレクトリとして、vtermでターミナルを開く
  ;; (dired-do-touchを上書きするが、Finder代替の運用ではタッチよりターミナル起動を優先する)
  (bind-key "T" 'my/run-vterm-current-dir dired-mode-map)
  ;; フルパスをクリップボードへ。素の w は相対パス(dired-copy-filename-as-kill)なので、
  ;; 絶対パス専用に大文字を割り当てる(Yのdired-do-relsymlinkは使っていない)。
  (bind-key "Y" 'my/dired-copy-full-path dired-mode-map)
  ;; プレビューの入切(既定はON。本体は conf/basic.el)。
  ;; Pのdired-do-printは使っていないので置き換える。
  (bind-key "P" 'my/dired-preview-mode dired-mode-map)
  ;; r: カーソル行のファイルをリネーム(元の名前が入力欄に入る。本体は conf/mylisp.el)。
  ;; 素の R(dired-do-rename)は移動先を聞く作りで、名前の一部だけ直す用途に向かない。
  ;; まとめて直したいときは C-x C-q(wdired)でバッファ上を直接編集する。
  (bind-key "r" 'my/rename-file-dwim dired-mode-map)
  (when (eq system-type 'darwin)
    (bind-key "O" 'dired-open-with-default-app dired-mode-map)
    (bind-key "F" 'dired-reveal-in-finder dired-mode-map))
  (when (and window-system (eq system-type 'windows-nt))
    (bind-key "F"
              '(lambda ()
                 (interactive)
                 (shell-command-to-string (format "start RUNDLL32.EXE shell32.dll,OpenAs_RunDLL %s" (file-name-nondirectory (dired-get-file-for-visit)))))
              dired-mode-map)))


;;Magit
(bind-key "SPC g s"  'magit-status evil-normal-state-map)
(with-eval-after-load 'magit
  (bind-key "q"  'kill-current-buffer magit-status-mode-map)
  (bind-key "q"  'kill-current-buffer magit-log-mode-map)
  (bind-key "q"  'kill-current-buffer magit-diff-mode-map)
  (bind-key "q"  'kill-current-buffer magit-process-mode-map))

;;eaf-git
(bind-key "SPC e g s"  'eaf-open-git evil-normal-state-map)


;;window系
(bind-key "SPC w d" 'delete-window evil-normal-state-map)
(bind-key "SPC w w" 'other-window evil-normal-state-map)
(bind-key "SPC w -" 'split-window-below evil-normal-state-map)
(bind-key "SPC w /" 'split-window-right evil-normal-state-map)

;;移動系
(bind-key "C-h" 'delete-backward-char)

;;-----------------------------------------------------------
;; 編集操作(行移動 / マルチカーソル / シンボル)
;;-----------------------------------------------------------
;; 行・選択範囲をAlt+↑/↓で入れ替える(VSCodeと同じ操作感)。
;; どのステートでも同じキーで使いたいので、ステート別マップではなくglobal-mapに置く。
(bind-key "M-<up>"   'move-text-up)
(bind-key "M-<down>" 'move-text-down)

;; マルチカーソル(evil-mc)。normal/visualステートで
;;   C-n … カーソル下と同じ単語の次の出現にカーソルを追加(VSCodeのCtrl+D)
;;   C-p … 前の出現に追加 / C-t … 現在の候補を飛ばして次へ
;;   gr m … 全出現に一括で立てる、gr q … 全カーソルを解除
;; キー自体はevil-mc-modeのキーマップが持つので、ここではwhich-keyの表示だけ補う。
(which-key-add-key-based-replacements "g r" "multi-cursor")

;; カーソル下のシンボル操作(symbol-overlay)。ハイライト表示は自動だが、
;; 固定・ジャンプ・バッファ内一括リネームはコマンドで呼ぶ。
(which-key-add-key-based-replacements "SPC s" "symbol")
(bind-key "SPC s h" 'symbol-overlay-put evil-normal-state-map)
(bind-key "SPC s n" 'symbol-overlay-jump-next evil-normal-state-map)
(bind-key "SPC s p" 'symbol-overlay-jump-prev evil-normal-state-map)
(bind-key "SPC s r" 'symbol-overlay-rename evil-normal-state-map)
(bind-key "SPC s q" 'symbol-overlay-remove-all evil-normal-state-map)
(which-key-add-key-based-replacements "SPC s h" "toggle-highlight")
(which-key-add-key-based-replacements "SPC s n" "jump-next")
(which-key-add-key-based-replacements "SPC s p" "jump-prev")
(which-key-add-key-based-replacements "SPC s r" "rename-in-buffer")
(which-key-add-key-based-replacements "SPC s q" "remove-all")

;; コード整形。保存時はapheleiaが自動で走るが、保存せずに整えたいとき用。
(which-key-add-key-based-replacements "SPC c" "code")
(bind-key "SPC c f" 'apheleia-format-buffer evil-normal-state-map)
(which-key-add-key-based-replacements "SPC c f" "format-buffer")

;;シェル
(bind-key "SPC !" 'shell-command evil-normal-state-map)

;;関数呼び出し
;; Visualにも同じキーを置く。選択範囲を渡すコマンド(gptel-rewrite等)を
;; 選択したまま呼べるようにするため(M-xでも呼べるが、指をNormalと揃える)。
(bind-key "SPC SPC" 'execute-extended-command evil-normal-state-map)
(bind-key "SPC SPC" 'execute-extended-command evil-visual-state-map)


;;tab-bar-mode
(cond ((>= emacs-major-version 27)
       (bind-key "C-; C-c" 'tab-new global-map)
       (bind-key "C-; c" 'tab-new global-map)
       (bind-key "C-; n" 'tab-next global-map)
       (bind-key "C-; C-n" 'tab-next global-map)
       (bind-key "C-<tab>" 'tab-next global-map)
       (bind-key "C-; k" 'tab-close global-map)
       (bind-key "C-; C-k" 'tab-close global-map)
       (bind-key "C-; C-f" 'find-file-other-tab global-map)
       (bind-key "C-; f" 'find-file-other-tab global-map)))


;; ウィンドウのテーマのサイクル (c = cycle)
(bind-key "SPC t c" 'theme-cycle evil-normal-state-map)
(which-key-add-key-based-replacements "SPC t c" "cycle-theme")

;; ウィンドウの透過の切り替え
(which-key-add-key-based-replacements "SPC t t" "transparency-config")
(bind-key "SPC t t t" 'cycle-transparency evil-normal-state-map)

(bind-key "SPC t t ESC"
          '(lambda(lev)
             (interactive "sTransparent Level:" )
             (cl-typecase (string-to-number lev)
               ((number 1 100)
                (set-frame-parameter nil 'alpha (string-to-number lev)))
               (t (message "Input Error: 1~100の範囲で指定してください"))
               ))
          evil-normal-state-map)
(which-key-add-key-based-replacements "SPC t t ESC" "set-transparency-level")


;;rainbow-modeの切り替え (r = rainbow)
;; 以前は SPC t c で、上の theme-cycle と衝突していた。bind-keyは後勝ちなので
;; theme-cycle が呼べなくなっていたため、こちらを SPC t r へ移動した。
(bind-key "SPC t r" 'rainbow-mode evil-normal-state-map)
(which-key-add-key-based-replacements "SPC t r" "toggle-rainbow-mode")

;;行の折り返しON/OFF
(bind-key "SPC t x t" 'toggle-truncate-lines evil-normal-state-map)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;自作
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(bind-key "SPC f R" 'my/rename-file-dwim evil-normal-state-map)
(which-key-add-key-based-replacements "SPC f R" "rename file")

;;-----------------------------------------------------------
;; ファイルのショートカット
;;-----------------------------------------------------------
(bind-key "SPC f e d"
          '(lambda()
             (interactive)
             (switch-to-buffer
              (find-file-noselect "~/.emacs.d/conf/basic.el")))
          evil-normal-state-map)
(which-key-add-key-based-replacements "SPC f e d" "open-basic-config")

(bind-key "SPC f e p"
          '(lambda()
             (interactive)
             (switch-to-buffer
              (find-file-noselect "~/.emacs.d/conf/package-manage.el")))
          evil-normal-state-map)
(which-key-add-key-based-replacements "SPC f e p" "open-pakage-manage-config")


(bind-key "SPC f e k"
          '(lambda()
             (interactive)
             (switch-to-buffer
              (find-file-noselect "~/.emacs.d/conf/keybind-manage.el")))
          evil-normal-state-map)
(which-key-add-key-based-replacements "SPC f e k" "open-keybind-manage-config")

(bind-key "SPC f e l"
          '(lambda()
             (interactive)
             (switch-to-buffer
              (find-file-noselect "~/.emacs.d/conf/language.el")))
          evil-normal-state-map)
(which-key-add-key-based-replacements "SPC f e l" "open-language-config")

(bind-key "SPC f e a"
          '(lambda()
             (interactive)
             (switch-to-buffer
              (find-file-noselect "~/.emacs.d/conf/ai-agent.el")))
          evil-normal-state-map)
(which-key-add-key-based-replacements "SPC f e a" "open-aiagent-config")

;;-----------------------------------------------------------
;; その他
;;-----------------------------------------------------------



;; 今のバッファのファイルのフルパスをクリップボードへ(本体は conf/mylisp.el)。
;; 以前は C-c C-c p だったが、C-c C-<英字> はメジャーモード用に予約された領域で、
;; org/markdown/python/sh などは C-c C-c を自前で使うため、それらのバッファでは
;; 発火しないうえに、モード側のコマンドが動いてしまっていた。
;; ファイル系は SPC f 配下にまとまっているので、そちらへ移す(p = path)。
(bind-key "SPC f p" 'my/copy-buffer-file-path evil-normal-state-map)
(which-key-add-key-based-replacements "SPC f p" "copy-file-path")

;;-----------------------------------------------------------
;; ファイルツリー (treemacs)
;; パッケージ設定は conf/package-manage.el 側。ここではキーバインドのみ。
;;-----------------------------------------------------------
;; SPC f t: ツリーの表示/非表示。neotree から treemacs へ一本化した際、
;; 以前と同じ打鍵で使えるようキーは据え置いた。
(bind-key "SPC f t" 'treemacs evil-normal-state-map)
(which-key-add-key-based-replacements "SPC f t" "toggle-file-tree")
;; diredからも同じ感覚で開けるようにする(dired-mode-mapはemacs-state固定なので素で効く)
(with-eval-after-load 'dired
  (bind-key "C-f t" 'treemacs dired-mode-map))
;; treemacs付属の C-x t 系。use-packageの:bindから移設した(キーはここへ集約する方針)。
(bind-key "M-0"       'treemacs-select-window       global-map)
(bind-key "C-x t 1"   'treemacs-delete-other-windows global-map)
(bind-key "C-x t t"   'treemacs                      global-map)
(bind-key "C-x t d"   'treemacs-select-directory     global-map)
(bind-key "C-x t B"   'treemacs-bookmark             global-map)
(bind-key "C-x t C-t" 'treemacs-find-file            global-map)
(bind-key "C-x t M-t" 'treemacs-find-tag             global-map)

;;-----------------------------------------------------------
;; Markdown / Org プレビュー (grip-mode)
;; パッケージ設定は conf/language.el 側。ここではキーバインドのみ。
;;-----------------------------------------------------------
;; SPC m p: プレビューのトグル。grip-modeはマイナーモードなので、
;; もう一度押すとプレビュー用プロセスとバッファごと止まる。
;; markdown/org 以外のバッファでは意味がないが、evilのSPC系は
;; evil-normal-state-mapに集約する方針なのでグローバルに置く。
(which-key-add-key-based-replacements "SPC m" "markdown/org")
(bind-key "SPC m p" 'grip-mode evil-normal-state-map)
(which-key-add-key-based-replacements "SPC m p" "toggle-preview")

;; SPC m i: クリップボードの画像をorgファイルと同じディレクトリに保存して貼り付ける
;; (コマンド本体は conf/language.el)。org-mode以外ではコマンド側でエラーになる。
(bind-key "SPC m i" 'my/org-insert-clipboard-image evil-normal-state-map)
(which-key-add-key-based-replacements "SPC m i" "insert-clipboard-image")
;; 文章を書いている途中(insertステート)でも手を止めずに貼れるよう、org-mode-mapにも置く。
;; C-c C-i は org-ctrl-c-tab が使っているため、空いている C-c i にする。
(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c i") #'my/org-insert-clipboard-image))

;; カーソル位置(またはその行)の画像の表示サイズを変える(コマンド本体は conf/language.el)。
;;   SPC m + / SPC m - … 1段階ずつ拡大/縮小。押した直後は + / - の連打で続けて調整できる
;;   SPC m w           … 幅(px)を直接指定。空入力なら指定を消して既定の幅に戻す
;; org側の #+ATTR_ORG: :width を書き換えるだけなので、画像ファイルには手を触れない。
(bind-key "SPC m +" 'my/org-image-enlarge evil-normal-state-map)
(bind-key "SPC m -" 'my/org-image-shrink evil-normal-state-map)
(bind-key "SPC m w" 'my/org-image-set-width evil-normal-state-map)
(which-key-add-key-based-replacements "SPC m +" "image-enlarge")
(which-key-add-key-based-replacements "SPC m -" "image-shrink")
(which-key-add-key-based-replacements "SPC m w" "image-set-width")
;; 書いている途中でも押せるよう、org-mode-mapにも置く(C-c + / C-c - はorgのtable系が使用済み)。
(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c w") #'my/org-image-set-width))

;; org-modeのnormalステートの p は、クリップボードに画像があれば画像の貼り付けにする
;; (無ければ通常のペースト。コマンド本体は conf/language.el)。
;; evil-normal-state-map ではなく org-mode-map 側に置いて、org以外の p は変えない。
(with-eval-after-load 'evil
  (with-eval-after-load 'org
    (evil-define-key 'normal org-mode-map "p" #'my/org-paste-dwim)))

;; Typst(設定本体は conf/language.el)。SPC m を「書いている文書のプレビュー・書き出し」
;; として Markdown/Org と揃え、typst-ts-mode-map 側に置いて他のモードの SPC m は変えない。
;;   SPC m p … ライブプレビューの開始/停止(ブラウザに表示。Markdown の grip と同じ位置)
;;   SPC m c … PDFへコンパイル(LaTeXに埋め込むならこれ。ベクターのまま読める)
;;   SPC m s … SVGへ書き出し(Web等に貼る用。本体は conf/language.el)
;;   SPC m i … PNGへ書き出し(i = image。ベクターを扱えない貼り先用)
(with-eval-after-load 'evil
  (with-eval-after-load 'typst-ts-mode
    (evil-define-key 'normal typst-ts-mode-map
      (kbd "SPC m p") #'typst-preview-mode
      (kbd "SPC m c") #'typst-ts-compile
      (kbd "SPC m s") #'my/typst-export-svg
      (kbd "SPC m i") #'my/typst-export-png)))
(which-key-add-major-mode-key-based-replacements 'typst-ts-mode
  "SPC m p" "live-preview" "SPC m c" "compile-pdf"
  "SPC m s" "export-svg" "SPC m i" "export-png")

;;-----------------------------------------------------------
;; vterm
;;-----------------------------------------------------------
;; 現在のファイルバッファのディレクトリで、通常のターミナルを開く（定義はconf/package-manage.el）
(bind-key "SPC v s" 'my/run-vterm-current-dir evil-normal-state-map)

;;-----------------------------------------------------------
;; AI Agents (claude / agy / bob)
;; コマンド本体は conf/ai-agent.el 側。ここではキーバインドのみ。
;;-----------------------------------------------------------
(which-key-add-key-based-replacements "SPC a" "AI Agents")
(bind-key "SPC a g" 'my/run-agy evil-normal-state-map)
;; SPC a c: claude を vterm と tmux(外部Ghostty)のどちらで起動するか選ぶ。
(bind-key "SPC a c" 'my/run-claude-code-choose evil-normal-state-map)
(bind-key "SPC a b" 'my/run-bob evil-normal-state-map)
;; SPC a f: 今ウィンドウに表示中のAIエージェントを別フレームへ切り出す /
;; SPC a w: 別フレームから元のフレームの分割へ戻す。
;; どのエージェントかは表示中のバッファから自動判定するので、エージェントごとに
;; キーを分けず、1つのキーで扱える(コマンド本体は conf/ai-agent.el)。
(bind-key "SPC a f" 'my/ai-agent-pop-displayed-to-frame evil-normal-state-map)
(bind-key "SPC a w" 'my/ai-agent-dock-displayed-to-window evil-normal-state-map)
;; SPC a q: 表示中のAIエージェントのウィンドウを閉じる(バッファは残す) /
;; SPC a C-q: ウィンドウを閉じたうえでバッファも削除する。
;; エージェント以外のウィンドウにいるまま、別ウィンドウのエージェントを片付ける用途
;; (エージェントのバッファ内なら Normal ステートの q でも閉じられる)。
(bind-key "SPC a q" 'my/ai-agent-quit-displayed-window evil-normal-state-map)
(bind-key "SPC a C-q" 'my/ai-agent-kill-displayed-buffer evil-normal-state-map)
(bind-key "SPC a a" 'my/run-ai-tool-prompt evil-normal-state-map)
;; SPC a i: vtermの入力欄は打ちづらいので、プロンプトを通常バッファで編集する
;; 専用ウィンドウを開く。C-c C-c で送信してバッファ・ウィンドウを閉じる
;; (本体は conf/ai-agent.el / my/ai-agent-compose)。
(bind-key "SPC a i" 'my/ai-agent-compose evil-normal-state-map)
(which-key-add-key-based-replacements "SPC a i" "compose-prompt")
;; SPC a s: 現在のプロジェクトのClaude Codeセッション全文を専用バッファで表示。
;; claudeはvtermに過去分が残らないので、~/.claude/projectsのトランスクリプトから復元する。
(bind-key "SPC a s" 'my/claude-code-show-session evil-normal-state-map)
(which-key-add-key-based-replacements "SPC a f" "pop-to-frame")
(which-key-add-key-based-replacements "SPC a w" "back-to-window")
(which-key-add-key-based-replacements "SPC a s" "claude-session")
(which-key-add-key-based-replacements "SPC a q" "quit-window")
(which-key-add-key-based-replacements "SPC a C-q" "kill-buffer-and-window")

;;-----------------------------------------------------------
;; gptel (エディタ一体型LLM)
;; 設定本体は conf/ai-agent.el の第6章。ここではキーバインドのみ。
;;-----------------------------------------------------------
;; SPC a 直下は vterm版エージェント(claude/agy/bob)で埋まっているため、
;; gptelは SPC a l 配下にまとめる(l = LLM)。
;; leaderは「入口」だけに絞り、バッファに入ってからの送信・中断は
;; composeバッファと同じ C-c C-c / C-c C-k に揃える(下の gptel-mode-map)。
(which-key-add-key-based-replacements "SPC a l" "gptel(LLM)")
;; SPC a l l / SPC a l n はどちらも「開いているチャット + 最近の履歴10件」から選ぶ
;; (本体は conf/ai-agent.el)。違いはRETだけ押したときの既定:
;;   l … 最近使ったチャットへ戻る(候補に無い名前を打つと、その名前で新規作成)
;;   n … 新しいチャットを別名で作る(並行して聞く用)
(bind-key "SPC a l l" 'my/gptel-switch-session evil-normal-state-map)
(bind-key "SPC a l n" 'my/gptel-new-session evil-normal-state-map)
(which-key-add-key-based-replacements "SPC a l n" "new-chat-buffer")
(bind-key "SPC a l m" 'gptel-menu evil-normal-state-map)
(bind-key "SPC a l a" 'gptel-add evil-normal-state-map)
(bind-key "SPC a l f" 'gptel-add-file evil-normal-state-map)
;; gptelバッファの外(コードバッファ等)から投げたリクエストを止める用。
;; gptelバッファ内なら C-c C-k で足りる。
(bind-key "SPC a l k" 'gptel-abort evil-normal-state-map)
(which-key-add-key-based-replacements "SPC a l l" "chat-buffer")
(which-key-add-key-based-replacements "SPC a l m" "menu")
(which-key-add-key-based-replacements "SPC a l a" "add-context")
(which-key-add-key-based-replacements "SPC a l f" "add-file-context")
(which-key-add-key-based-replacements "SPC a l k" "abort")

;; 選択範囲が前提のものはVisualステートに置く(gptel-rewriteはリージョン必須)。
(bind-key "SPC a l r" 'gptel-rewrite evil-visual-state-map)
(bind-key "SPC a l s" 'gptel-send evil-visual-state-map)
(bind-key "SPC a l a" 'gptel-add evil-visual-state-map)
;; 選択範囲を最初のプロンプトにして新しいチャットバッファを開く
(bind-key "SPC a l n" 'my/gptel-new-session evil-visual-state-map)
(which-key-add-key-based-replacements "SPC a l r" "rewrite-region")
;; SPC a l w: whisperで入れた書き起こしを校正する(本体は conf/ai-agent.el)。
;; 素の rewrite(SPC a l r)と違い、指示を毎回打たずに済むよう専用コマンドにしている。
(bind-key "SPC a l w" 'my/gptel-fix-transcript evil-visual-state-map)
(which-key-add-key-based-replacements "SPC a l w" "fix-transcript")

;; SPC ?: コマンド名もキーもど忘れしたとき、やりたいことを日本語で入れて候補を出す
;; (本体は conf/ai-agent.el / my/ai-command-lookup)。ヘルプ的な用途なので
;; gptel配下ではなくトップレベルの ? に置き、思い出せないときすぐ押せるようにする。
(bind-key "SPC ?" 'my/ai-command-lookup evil-normal-state-map)
(which-key-add-key-based-replacements "SPC ?" "ai-command-lookup")

;; 入力用子フレーム内のキー。打っている最中に押すので insert ステートでも効かせる。
;; 候補一覧の子フレームは表示専用(選択はミニバッファの補完)なので、キーは要らない。
(with-eval-after-load 'evil
  (evil-define-key '(normal insert) my/ai-command-lookup-input-mode-map
    (kbd "C-c C-c") #'my/ai-command-lookup-submit
    (kbd "C-c C-k") #'my/ai-command-lookup-abort))
(which-key-add-key-based-replacements "SPC a l s" "send-region")

;; gptelチャットバッファ内のキーバインド。
;;   C-c C-c … カーソルを最終行へ移してから送信(途中までしか送られない事故を防ぐ。
;;             本体は conf/ai-agent.el の my/gptel-send-from-end)
;;   C-c C-k … 生成中のリクエストを中断
;; gptel本体は C-c RET を送信に割り当てているが、composeバッファ(C-c C-c=送信)と
;; 指を揃えたいので C-c C-c を主キーにする(本体の C-c RET もそのまま残る)。
;; gptel-mode-map は遅延ロード後に定義されるため with-eval-after-load で包む。
;; なお gptel-rewrite の結果オーバーレイ(C-c C-a 適用 / C-c C-k 破棄 / C-c C-r 再送信 等)は
;; overlay の keymap プロパティで、Emacsのキー探索順がevil(emulation-mode-map-alists)より
;; 先になるため、evilのままで効く。ここでの追加束縛は不要。
(with-eval-after-load 'gptel
  (evil-define-key '(normal insert) gptel-mode-map
    (kbd "C-c C-c") #'my/gptel-send-from-end
    (kbd "C-c C-k") #'gptel-abort))

;;-----------------------------------------------------------
;; AIのJSONストリーム受信
;; 設定本体は conf/ai-client.el。ここではキーバインドのみ。
;;-----------------------------------------------------------
;; SPC a 直下は vterm版エージェント(claude/agy/bob)で埋まっているため、
;; SPC a j 配下にまとめる(j = JSONストリーム)。
;; gptel(SPC a l)とは用途が別で、こちらは「エージェントの動きをイベントとして
;; 受けて描く」側。入口だけをleaderに置き、バッファ内の操作は下の mode-map へ。
(which-key-add-key-based-replacements "SPC a j" "ai-stream(JSON)")
(bind-key "SPC a j c" 'my/ai-stream-claude evil-normal-state-map)
(bind-key "SPC a j g" 'my/ai-stream-gemini evil-normal-state-map)
;; SPC a j m: 独自のOpenAI互換API(MY_LLM_*)。SSE対応モデルが限られるので、
;; 非対応のモデルを選んだ場合は起動前にエラーで弾かれる(本体側で判定)。
(bind-key "SPC a j m" 'my/ai-stream-myllm evil-normal-state-map)
(bind-key "SPC a j k" 'my/ai-stream-abort evil-normal-state-map)
(which-key-add-key-based-replacements "SPC a j c" "claude")
(which-key-add-key-based-replacements "SPC a j g" "gemini")
(which-key-add-key-based-replacements "SPC a j m" "myllm")
(which-key-add-key-based-replacements "SPC a j k" "abort")

;; 描画バッファ内のキー。
;;   TAB     … 思考(thinking)の開閉(既定では畳んである)
;;   C-c C-k … 実行中のストリームを中止(gptel・composeバッファと指を揃える)
;; special-mode派生でevilのnormal-stateになるが、TAB は normal で
;; evil-jump-forward に束縛済みのため、mode-mapに置くだけでは効かない。
;; evil-define-key で上書きする。
(with-eval-after-load 'evil
  (evil-define-key 'normal my/ai-stream-mode-map
    (kbd "TAB") #'my/ai-stream-toggle-thinking
    (kbd "C-c C-k") #'my/ai-stream-abort))

;; 各AIエージェントのバッファ内キーバインド。
;;   q        … ウィンドウを閉じる(バッファ・プロセスは残す。normal-stateのみ)
;;   C-c C-w … 別フレームから元のフレームの分割ウィンドウへ戻す
;;             (別フレーム側のバッファでそのまま押せるよう emacs/normal 両方に束縛)
;; エージェントのバッファはemacs-stateなので(conf/package-manage.el)、ESCや
;; C-h(backspace, vterm-mode-map側で束縛)はevilに横取りされず端末へ直接届く。
;; そのためESC送信用の代替キーや、insert-state束縛の上書きは不要。
;; ai-agent.el の my/ai-agents レジストリに登録された全モードマップへ一括束縛するので、
;; エージェントを増やしても、ここを触らずに自動で対応できる。
(with-eval-after-load 'evil
  (dolist (agent my/ai-agents)
    (let ((mode-map (symbol-value (plist-get (cdr agent) :mode-map))))
      (evil-define-key 'normal mode-map "q" #'my/ai-tool-quit-window)
      (evil-define-key '(emacs normal) mode-map
        (kbd "C-c C-w") #'my/ai-agent-back-to-window))))

;; プロンプト編集バッファ(compose)内のキーバインド。
;;   C-c C-c … 送信してバッファ・ウィンドウを閉じる(normal/insert両方で)
;;   C-c C-i … クリップボードの画像をPNG保存し、そのパスを挿入(送信でclaudeが画像を読む)
;;   C-c C-k … 送信せず中止して閉じる
;;   q        … normalステートで中止して閉じる
;;   p        … normalステートで、クリップボードに画像があればそのパスを添付(無ければ通常のペースト)
(with-eval-after-load 'evil
  (evil-define-key '(normal insert) my/ai-compose-mode-map
    (kbd "C-c C-c") #'my/ai-agent-compose-send
    (kbd "C-c C-i") #'my/ai-compose-insert-image
    (kbd "C-c C-k") #'my/ai-agent-compose-abort)
  (evil-define-key 'normal my/ai-compose-mode-map
    "q" #'my/ai-agent-compose-abort
    "p" #'my/ai-compose-paste-dwim))

;;-----------------------------------------------------------
;; whisper (音声入力)
;;-----------------------------------------------------------
;; C-S-o(Ctrl+Shift+o)で録音開始/終了をトグルする。oは「音」、右手で打てる。
;; whisper-run 自体が「録音してなければ開始／録音中なら停止して文字起こし」のトグルなので、
;; 同じキーをもう一度押せば終了になる。
(bind-key "C-S-o" 'whisper-run)

;; Visualステートの選択テキストをAIへ送る。
;;   c            … ai-compose(編集バッファ)へ集める(本体 my/send-visual-selection-to-compose)。
;;                  既に開いていればカーソル行の下に挿入、無ければ開いて先頭の空行の下に挿入する。
;;   SPC a s s    … デフォルトのAIツール(SPC a a で切替)のプロンプトへ直接送る
;;   SPC a s c/g/b … claude / agy / bob のプロンプトへ直接送る
;;   SPC a s t    … vtermを使わず、外部ターミナルのtmuxペイン(my/ai-tmux-target)へ送る
(which-key-add-key-based-replacements "SPC a s" "send-selection-to-ai")
(bind-key "SPC a s s" 'my/send-visual-selection-to-ai evil-visual-state-map)
(bind-key "SPC a s c"
          (lambda () (interactive) (my/send-visual-selection-to-ai "claude"))
          evil-visual-state-map)
(bind-key "SPC a s g"
          (lambda () (interactive) (my/send-visual-selection-to-ai "agy"))
          evil-visual-state-map)
(bind-key "SPC a s b"
          (lambda () (interactive) (my/send-visual-selection-to-ai "bob"))
          evil-visual-state-map)
(bind-key "SPC a s t" 'my/send-visual-selection-to-tmux evil-visual-state-map)
;; Visualステートの c は ai-compose 編集バッファへ集める(Evil標準のchangeを上書き)。
;; プロンプトへ直接送りたいときは上の SPC a s 系を使う。
(bind-key "c" 'my/send-visual-selection-to-compose evil-visual-state-map)

;;-----------------------------------------------------------
;; vterm
;;-----------------------------------------------------------
;; Shift+Enterで送信せずに改行だけ入れる（claude codeなどの複数行入力用）。
;; 改行を送るたびにウィンドウを少しずつ広げ（my/vterm-window-max-ratioを上限）、
;; 通常のEnterで送信したら初期サイズに戻す。
;; vterm-mode-mapはvtermパッケージが実際にロードされるまで存在しないため、
;; with-eval-after-loadで遅延させる。
(with-eval-after-load 'vterm
  (defvar-local my/vterm-input-line-count 0
    "Shift+Enterで増やした、未送信の入力行数（改行数）。")

  (defun my/vterm--target-height ()
    "現在の入力行数を反映した、vtermウィンドウのあるべき高さ(行数)を返す。"
    (let* ((frame-h (frame-height))
           (base (max 1 (round (* frame-h my/vterm-window-ratio))))
           (max-h (round (* frame-h my/vterm-window-max-ratio))))
      (min max-h (+ base my/vterm-input-line-count))))

  (defun my/vterm-resize-to-fit-input ()
    "入力行数に応じてvtermウィンドウの高さを調整する。
上下分割(below/above)のときだけ有効。左右分割は既に全高なので対象外。"
    (let ((win (get-buffer-window)))
      (when (and (window-live-p win) (not (window-full-height-p win)))
        (ignore-errors
          (window-resize win (- (my/vterm--target-height) (window-total-height win)))))))

  (defun my/vterm-send-newline ()
    "vtermのプロンプトで、行を確定せずに改行だけを送る(\\+Enter相当)。
入力の改行が増えるたびにウィンドウを広げる。"
    (interactive)
    (vterm-send-string "\\")
    (vterm-send-return)
    (setq my/vterm-input-line-count (1+ my/vterm-input-line-count))
    (my/vterm-resize-to-fit-input))

  (defun my/vterm-submit-and-shrink ()
    "通常のEnterで送信し、入力行数カウントをリセットしてウィンドウを初期サイズに戻す。"
    (interactive)
    (setq my/vterm-input-line-count 0)
    (call-interactively #'vterm-send-return)
    (my/vterm-resize-to-fit-input))

  (define-key vterm-mode-map (kbd "S-<return>") #'my/vterm-send-newline)
  (define-key vterm-mode-map [return] #'my/vterm-submit-and-shrink)
  (define-key vterm-mode-map (kbd "RET") #'my/vterm-submit-and-shrink)

  ;; C-hでカーソル前の1文字を削除(backspace)する。vterm-send-backspaceは
  ;; 端末のBackspace(ASCII DEL)を送るので、シェルでもTUIでも後方削除になる。
  ;; C-dは端末側の意味(前方削除/EOF)のまま素通しさせる。
  ;; プレーン端末はemacs-stateなので、この素のvterm-mode-map束縛で効く
  ;; (C-hのhelpプレフィックスもvterm内でのみ上書きされる)。
  (define-key vterm-mode-map (kbd "C-h") #'vterm-send-backspace))


;;-----------------------------------------------------------
;; メール (mu4e)
;;-----------------------------------------------------------
;; SPC m は Markdown/Org のプレビュー・画像操作で埋まっているため、メールは
;; 大文字の SPC M に割り当てる。mu4e は mu 未導入の環境では有効にならない
;; (conf/mail.el 側で判定)ので、そのときはコマンド未定義エラーになる。
;; バッファ内の操作(移動・アーカイブ・返信等)は evil-collection の
;; mu4e サポートに任せる(有効化は conf/mail.el)。
(which-key-add-key-based-replacements "SPC M" "mail(mu4e)")
(bind-key "SPC M m" 'mu4e evil-normal-state-map)
(bind-key "SPC M c" 'mu4e-compose-new evil-normal-state-map)
(bind-key "SPC M s" 'mu4e-search evil-normal-state-map)
(bind-key "SPC M u" 'mu4e-update-mail-and-index evil-normal-state-map)
(which-key-add-key-based-replacements "SPC M m" "mu4e")
(which-key-add-key-based-replacements "SPC M c" "compose-new")
(which-key-add-key-based-replacements "SPC M s" "search")
(which-key-add-key-based-replacements "SPC M u" "fetch-and-index")
