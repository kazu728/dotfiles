---
name: workspace
description: Git worktree と Herdr workspace をリポジトリ単位で作成・再利用・点検・片付けし、頼まれれば担当のエージェントに作業を渡す。Herdr で作業場所を作るとき、issue・PR の URL やブランチ名から作業場所を用意するとき、「この issue を新しいセッションでやって」「worktree を作って Claude にこれを頼んで」と作業の受け渡しを頼まれたとき、作業の続きや「〜を閉じて」を頼まれたとき、「今ある worktree と workspace はどういう状態？」「消したら困る？」「困らないなら消して」と頼まれたときに使う。
---

# 作業場所

Herdr の接続・操作には `herdr` スキルを使う。`HERDR_ENV=1` でなければ点検だけを Git で行い、Herdr 側は未確認と伝える。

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
2. `herdr worktree list --cwd <repo>` で、そのブランチの checkout と `open_workspace_id` を探す。
3. 状態に応じて開く。`--branch` は必ず指定する。
   - checkout と workspace がある: そのまま再利用する。
   - checkout だけある: `herdr worktree open --cwd <repo> --path <checkout>`
   - ローカルにブランチがある: `herdr worktree create --cwd <repo> --branch <ブランチ>`
   - リモートにだけある: `git fetch origin <ブランチ>` のあと `herdr worktree create --cwd <repo> --branch <ブランチ> --base origin/<ブランチ>`。`--base` を省くと、リモートのコミットを含まない同名のブランチが HEAD から作られる。
   - どこにもない: `git fetch origin` のあと、リモートの既定ブランチを `--base` に指定して作る。issue や依頼が別の起点を指すときだけ確認する。
4. 一覧を取り直し、checkout のパス・ブランチ・workspace ID を確かめる。Herdr は、主 checkout の workspace がなければ一緒に作る。増えていたら、それも伝える。受け渡しのない依頼なら、ここで終わる。作業場所が別なので、このセッションでは作業を始めない。

## 作業の受け渡し

担当のエージェントに、頼まれた作業をそのまま渡す。このセッションは作業の中身に立ち入らない。

1. [担当のエージェントを探す](#担当のエージェントを探す)。いれば作業場所を作らず、手順4でそのエージェントに渡す。新しいセッションでと明示されていれば、渡さずに、担当がいることを伝えて止める。いなければ[作成・再利用](#作成再利用)で作業場所を用意し、起動先のペインを決める。
2. エージェント名をブランチ名から作る。
3. 起動する。種類の指定がなければ Claude Code にし、スマホから見られるよう Remote Control を有効にする。ほかの種類を指定されたら `--kind` を変え、`--` 以降は付けない。

   ```sh
   herdr agent start "$name" --kind claude --pane "$pane_id" -- --remote-control "$name"
   ```

   `agent_not_ready` が返ったら、`herdr agent read "$name" --source visible` で画面を確かめ、答えずにユーザーに伝えて止める。
4. 担当に名前がなければ、`$name` の代わりにペイン ID を使う。依頼のうち作業を頼む部分を、言い換えず、要約せず、補足を足さずに渡す。issue・PR の URL が依頼にあれば添える。このセッションが考えた指示を送るときは、先頭に「仲介のセッションから（ユーザーの発言ではない）：」と付ける。

   ```sh
   herdr agent prompt "$name" "$request"
   herdr agent wait "$name" --until working --until blocked --timeout 15000
   ```

   `blocked` や時間切れ、`agent_blocked` なら、`agent read` で画面を確かめて伝え、送り直さない。
5. 開始を確かめたら、停止をバックグラウンドで見張る。バックグラウンドの終了通知を受け取れない環境では見張らず、そのことを次の手順で伝える。

   ```sh
   herdr agent wait "$name"
   ```

   通知が来たら `agent read` で画面を読み、終わったのか、判断待ちなのかをユーザーに伝える。まだ途中なら見張り直す。
6. 新しく起動したか、すでにいた担当に渡したかと、workspace ID、エージェント名を伝える。すでに作業中だった担当に渡したら、そのことも伝える。

## 担当のエージェントを探す

`herdr agent list` から、頼まれた作業をすでに担当しているエージェントを探す。このセッションで渡した相手、checkout のブランチ、エージェント名、画面のタイトルを、issue・PR の番号や作業の内容と照らす。worktree でない workspace にいるエージェントも候補に含める。同じリポジトリにいるだけのエージェントと、このセッション自身（`$HERDR_PANE_ID`）は担当ではない。1つに決まらなければ、候補を示して確認する。

## 閉じる

作業場所を Herdr から閉じる。checkout とブランチは残す。

1. [担当のエージェントを探す](#担当のエージェントを探す)。担当がいなければ、作業のブランチの checkout を開いている workspace を探す。
2. `herdr pane list --workspace <id>` で、その workspace のペインを調べる。すべてその作業のものなら workspace を、ほかの作業のペインもあれば、その作業のペインだけを閉じる対象にする。このセッションのペインは閉じない。
3. 対象のペインを `herdr pane process-info --pane <id>` で調べ、エージェントがいれば `herdr agent read` で画面も読む。作業中か判断待ちのエージェント、エディタ、サーバーなどがあれば、閉じると止まるものを伝えて確認する。
4. `herdr workspace close <id>` か `herdr pane close <id>` で閉じ、閉じたものと、残した checkout のパスを伝える。主 checkout の workspace は、worktree の workspace が残っていると閉じられない。ほかの作業も閉じてしまうため、`--group` は付けない。

## 点検

1. `herdr worktree list --cwd <repo>` で候補を集める。Herdr が使えなければ `git worktree list --porcelain` を使う。`open_workspace_id` が示すのは worktree として開いた workspace だけなので、`herdr workspace create` で開いた workspace は `herdr workspace list` と `herdr pane list --workspace <id>` の `cwd` で探す。
2. 各候補で `git -C <checkout> status --short --branch --untracked-files=all` を実行する。`HEAD` が基準ブランチに含まれるか、リモートに同じコミットがあるかを確かめる。squash merge では、PR のマージ状況、マージ先、PR の head と worktree の `HEAD` の一致を確認する。マージ済みの PR があっても、その後のローカルコミットを見落とさない。
3. `git -C <checkout> ls-files --others --ignored --exclude-standard --directory` で、削除すると消える無視対象を調べる。`.env` のような設定は、必要に応じて `cmp -s` で残すコピーとの一致を確認する。秘密の値は表示しない。
4. `herdr pane list` と `herdr pane process-info --pane <id>` で、作業中のエージェント・エディタ・サーバーなどを確認する。
5. 候補ごとに、消すと困るかどうかと理由を報告する。困るかどうかは、失う変更やファイル、止まる作業があるかで決める。ブランチの作業が終わったかどうかでは決めない。主 checkout と使用中の workspace は残す対象とする。

## 片付け

1. 点検で、未保存の作業も必要なファイルも失わず、稼働中の作業も止めないと確かめた対象だけを片付ける。判断できない対象は理由を添えて残す。
2. 対象に応じて使い分ける。ブランチは削除しない。
   - worktree として開いた workspace と checkout: `herdr worktree remove --workspace <id>`。workspace も閉じられる。
   - workspace だけ: `herdr workspace close <id>`
   - workspace のない checkout: `git worktree remove <path>`
   - worktree として開いていない workspace が checkout を指している: その workspace を閉じてから、checkout を上のどれかで消す。
3. 削除を拒否されたら `--force` を付けず、理由を調べて点検からやり直す。
