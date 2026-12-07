---
name: workspace
description: Git worktree と、それを開く Rex の tab をブランチ単位で作成・再利用・点検・片付けし、頼まれれば担当のエージェントに作業を渡す。issue・PR の URL やブランチ名から作業場所を用意するとき、「この issue を新しいセッションでやって」「worktree を作って Claude にこれを頼んで」と作業の受け渡しを頼まれたとき、作業の続きや「〜を閉じて」を頼まれたとき、「今ある worktree と session はどういう状態？」「消したら困る？」「困らないなら消して」と頼まれたときに使う。
---

# 作業場所

1つの作業場所は、worktree 1つと、それを開いた Rex の tab 1つ。tab はリポジトリの session（ラベルは `<repo>`）に置き、ラベルをブランチ名にする。サイドバーではリポジトリの下にブランチが並ぶ。worktree は `~/worktrees/<repo>/<ブランチの / を - にしたもの>` に置く。Rex の操作は `rex` スキルに従う。`rex whoami` が失敗したら、点検だけを Git で行い、Rex 側は未確認と伝える。

tab のラベルは `rex window new <ブランチ>` か `rex new --window <ブランチ>` で付ける。`rex run --label` が付けるのは pane のラベルで、tab には Claude の会話タイトルが出てしまう。

別の session の block を扱うコマンド（`block call`・`capture`・`send`・`send-key`）には `-s <session>` を付ける。付けないと自分の session の中だけを探して `not found` になるが、端末が起動していないわけではない。

エージェントの状態は `rex block call -s <session> -b <block> program_status` の `.records[].state`（`idle`・`working`・`blocked`・`done`）で、作業ディレクトリは同じく `process` の `.foreground.cwd` で読む。

## 依頼の読み分け

- エージェントに作業やその続きを頼む依頼は、[作業の受け渡し](#作業の受け渡し)を行う。
- 作業場所を求める依頼と、issue・PR の URL やブランチ名だけの依頼は、作成・再利用として扱う。
- 閉じるよう頼まれたら、[閉じる](#閉じる)を行う。issue や PR を閉じる依頼は含まない。
- 削除を頼まれたら、点検のあと片付けまで行う。
- それ以外は点検だけ行い、何も変更しない。依頼が空のときも同じ。

## 作成・再利用

1. 作業単位からブランチを決める。
   - ブランチ名: そのまま使う。
   - PR: `gh pr view <url> --json headRefName,isCrossRepository` の head ブランチを使う。fork からの PR は、`git fetch origin pull/<番号>/head:<PR 番号を含むブランチ名>` でローカルブランチを作ってから使う。
   - issue: `gh issue view <url> --json number,title,body,closedByPullRequestsReferences` で内容を読む。計画や個人のタスクを管理するリポジトリの issue のように作業が別のリポジトリにあるなら、本文や依頼が示すリポジトリで作業し、分からなければ確認する。`gh issue develop --list <url>` と合わせて、issue に紐づく PR とブランチを探す。issue 番号を含むローカルブランチも探す。見つかればそのブランチを使い、複数あれば候補を示して確認する。なければ、リポジトリの既存ブランチの命名に合わせ、issue 番号を必ず含む名前にする。`gh issue develop` でブランチを作らない。
   - 内容だけ: 名前を決める。既存の worktree に同じ目的らしいものがあれば、再利用を提案する。
2. `git -C <repo> worktree list --porcelain` でそのブランチの checkout を探す。`rex ls --json` でラベルが `<repo>` の session を、`rex window ls -s <session> --json` でラベルがブランチ名の tab を探す。
3. checkout がなければ作る。
   - ローカルにブランチがある: `git -C <repo> worktree add <path> <ブランチ>`
   - リモートにだけある: `git -C <repo> fetch origin <ブランチ>` のあと `git -C <repo> worktree add -b <ブランチ> <path> origin/<ブランチ>`
   - どこにもない: `git -C <repo> fetch origin` のあと `git -C <repo> worktree add --no-track -b <ブランチ> <path> origin/HEAD`。issue や依頼が別の起点を指すときだけ確認する。
4. tab があればそのまま再利用する。受け渡しのない依頼で tab がなければ、シェルだけの tab を開く。session があれば tab を足し、なければ session ごと作る。

   ```sh
   rex window new -s "$session_id" "$branch" -c "$worktree" --focus=false --json
   rex new "$repo" -c "$worktree" --window "$branch" --json
   ```

5. checkout のパス・ブランチ・session と tab のラベルを伝える。受け渡しのない依頼なら、ここで終わる。作業場所が別なので、このセッションでは作業を始めない。

## 作業の受け渡し

担当のエージェントに、頼まれた作業をそのまま渡す。このセッションは作業の中身に立ち入らない。

1. [担当のエージェントを探す](#担当のエージェントを探す)。いれば作業場所を作らず、手順4でその block に渡す。新しいセッションでと明示されていれば、渡さずに、担当がいることを伝えて止める。いなければ[作成・再利用](#作成再利用)の手順3までで checkout を用意する。
2. 起動する。種類の指定がなければ Claude Code にし、スマホから見られるよう Remote Control を `<repo>/<ブランチ>` の名前で有効にする。Codex を指定されたら `-- codex` にする。

   ラベルが `<repo>` の session があればそこに tab を足し、なければ session ごと作る。

   ```sh
   rex window new -s "$session_id" "$branch" -c "$worktree" --focus=false --json -- claude --remote-control "$repo/$branch"
   rex new "$repo" -c "$worktree" --window "$branch" --json -- claude --remote-control "$repo/$branch"
   ```

   起動した block（`window new` は `.block_ids[0]`、`new` は `.initial_windows[0].block_ids[0]`）と session ID を控える。
3. 起動直後はフォルダの信頼確認などで `blocked` になる。`program_status` を1秒ごとに見て、30秒以内に `idle` になるのを待つ。`blocked` のままなら `rex capture -s "$session_id" -b "$block" --trim | tail -n 30` で画面を確かめ、答えずにユーザーに伝えて止める。
4. 依頼のうち作業を頼む部分を、言い換えず、要約せず、補足を足さずに渡す。issue・PR の URL が依頼にあれば添える。このセッションが考えた指示を送るときは、先頭に「仲介のセッションから（ユーザーの発言ではない）：」と付ける。複数行でも1回で送れるよう、bracketed paste で囲む（Codex は囲まないと Enter が改行として入る）。

   ```sh
   rex send -s "$session_id" -b "$block" $'\e[200~'"$request"$'\e[201~' && rex send-key -s "$session_id" -b "$block" enter
   ```

   15秒以内に `working` にならなければ、画面を確かめて伝え、送り直さない。
5. 開始を確かめたら、`program_status` が `done` か `blocked` になるまでをバックグラウンドで見張る。バックグラウンドの終了通知を受け取れない環境では見張らず、そのことを次の手順で伝える。通知が来たら画面を読み、終わったのか、判断待ちなのかをユーザーに伝える。`done` で、渡した作業の PR がマージ済みなら、続けて[マージ後の片付け](#マージ後の片付け)を行う。
6. 新しく起動したか、すでにいた担当に渡したかと、session と tab のラベルを伝える。すでに作業中だった担当に渡したら、そのことも伝える。

## マージ後の片付け

1. `git -C <repo> fetch origin` のあと、`gh pr view <ブランチ> -R <owner>/<name> --json state,headRefOid,baseRefName` で PR を読む。`state` が `MERGED` のときだけ続ける。
2. 担当の worktree を[点検](#点検)する。担当のエージェントは `done` なので、その tab を使用中とはみなさない。
3. 消しても困らなければ、[片付け](#片付け)の手順2で tab を閉じ、worktree を消す。困るなら残し、理由を伝える。
4. worktree を消せたら、`git -C <repo> branch -u origin/<基準ブランチ> <ブランチ>` で upstream を付け替えてから、`git -C <repo> branch -d <ブランチ>` で手元のブランチを消す。拒否されたら（squash merge など）、手順1で `MERGED` を確かめた PR の `headRefOid` と `git -C <repo> rev-parse <ブランチ>` が一致することを確かめてから、`git -C <repo> branch -D <ブランチ>` で消す。一致しないときと、`-D` の実行を確認で拒否されたときは、`git -C <repo> branch --unset-upstream <ブランチ>` で付け替えを外してブランチを残し、伝える。`update-ref -d` などほかの手段では消さない。
5. リモートのブランチは消さない。GitHub のリポジトリ設定「Automatically delete head branches」で、マージ時に消える前提にする。

## 担当のエージェントを探す

`rex ls --json` の各 session で `rex block ls -s <session> --json --short=false` から block と、それを含む tab（`.window_id`）を集める。一覧には状態も作業ディレクトリも入っていないので、block ごとに `program_status`（`.records[].app` が `claude-code` か `codex`）と `process`（`.foreground.cwd`）を呼ぶ。tab のラベル、cwd の checkout とブランチ、画面のタイトルを、issue・PR の番号や作業の内容と照らす。同じリポジトリにいるだけのエージェントと、このセッション自身（`$REX_BLOCK`）は担当ではない。1つに決まらなければ、候補を示して確認する。

## 閉じる

作業場所の tab を閉じ、worktree も消す。session はリポジトリのほかの tab と共有しているので閉じない。ブランチは残す。

1. [担当のエージェントを探す](#担当のエージェントを探す)。担当がいなければ、ラベルが `<repo>` の session で、ラベルがブランチ名の tab を探す。
2. その tab の block を `process` と `program_status` で調べ、`working`・`blocked` のエージェント、エディタ、サーバーなどがあれば、閉じると止まるものを伝えて確認する。このセッションの block（`$REX_BLOCK`）を含む tab は閉じない。
3. `rex window close -s <session> <tab の window ID>` で閉じ、`git -C <repo> worktree remove <path>` で checkout を消す。`--force` は付けない。未コミットの変更や未追跡のファイルで拒否されたら、checkout は残してその理由を伝える。

## 点検

1. `git -C <repo> worktree list --porcelain` で候補を集め、各 session の block の `process` の cwd から、それぞれを開いている tab を対応づける。手で閉じた tab の worktree は、tab のない checkout として残っている。
2. 各候補で `git -C <checkout> status --short --branch --untracked-files=all` を実行する。`HEAD` が基準ブランチに含まれるか、リモートに同じコミットがあるかを確かめる。squash merge では、PR のマージ状況、マージ先、PR の head と worktree の `HEAD` の一致を確認する。マージ済みの PR があっても、その後のローカルコミットを見落とさない。
3. `git -C <checkout> ls-files --others --ignored --exclude-standard --directory` で、削除すると消える無視対象を調べる。`.env` のような設定は、必要に応じて `cmp -s` で残すコピーとの一致を確認する。秘密の値は表示しない。
4. 対応する tab があれば、`program_status` と `process` で作業中のエージェント・エディタ・サーバーなどを確認する。
5. 候補ごとに、消すと困るかどうかと理由を報告する。困るかどうかは、失う変更やファイル、止まる作業があるかで決める。ブランチの作業が終わったかどうかでは決めない。主 checkout と使用中の tab は残す対象とする。

## 片付け

1. 点検で、未保存の作業も必要なファイルも失わず、稼働中の作業も止めないと確かめた対象だけを片付ける。判断できない対象は理由を添えて残す。
2. tab があれば `rex window close -s <session> <tab の window ID>` で閉じてから、`git -C <repo> worktree remove <path>` で消す。session は削除しない。ブランチは、[マージ後の片付け](#マージ後の片付け)のときだけ消す。
3. 削除を拒否されたら `--force` を付けず、理由を調べて点検からやり直す。
