---
name: codex-chrome
description: ブラウザを操作するとき、ほかのブラウザ操作より先に使う。ブラウザでページを開く、画面を確認する、ボタンをクリックする、フォームに入力するなどの依頼が対象。ブラウザの指定がなければユーザーの Chrome を使う。
---

# codex-chrome

「codex-chrome のブラウザ担当として実行」と依頼されたら、[ブラウザ担当の手順](#ブラウザ担当の手順)に進む。

## 親エージェントの手順

Chrome の操作はブラウザ担当に任せる。依頼は「codex-chrome のブラウザ担当として実行」で始め、対象ページやタブ、作業の目的、操作上の制約を渡す。

ブラウザ担当は、Rex のペインで Codex として起動する。状態は `rex block call -b "$block" program_status` の `.records[].state` で読む。

1. 同じタブにペインを作り、ブラウザ担当を起動する。返った `.block_ids[0]` を `$block` として控える。

   ```sh
   test -n "${REX_BLOCK:-}" && rex split -b "$REX_BLOCK" --split=right --focus=false -c "$PWD" --json -- \
     codex -m gpt-6.1-terra -c 'model_reasoning_effort="xhigh"'
   ```

2. 状態が `idle` になるのを30秒まで待ち、依頼を bracketed paste で送る（囲まないと Enter が改行として入る）。`blocked` のままなら、`rex capture -b "$block" --trim | tail -n 30` で画面を確かめ、答えずにユーザーに伝える。

   ```sh
   rex send -b "$block" $'\e[200~'"$request"$'\e[201~' && rex send-key -b "$block" enter
   ```

3. 状態が `done` になったら完了。報告は Codex のログから読む。`rex block call -b "$block" process` の `.foreground.pid` を `lsof -p` で調べると `~/.codex/sessions` の `rollout-*.jsonl` が見つかり、最後の `task_complete` の `last_agent_message` が報告になる。
4. 報告を受け取ったら `rex block close "$block"` でペインを閉じる。`blocked`（承認や質問）で止まった場合はペインを残し、ユーザーに状況を伝える。

1 のコマンドが失敗したら、Codex は[ブラウザ担当の手順](#ブラウザ担当の手順)を行い、Claude Code は Claude in Chrome を使い、Antigravity は `/browser` の実行をユーザーに案内する。

## ブラウザ担当の手順

Codex CLI では `cua_repl` のブラウザ操作が `The browser access host is unavailable` で失敗する（openai/codex#57641）。直るまでは、Chrome プラグイン同梱の公式クライアントを `node_repl` から呼ぶ。

1. `node_repl` の `js` ツールで最初に次を実行する。`cua_repl` は使わない。

   ```js
   const os = await import("node:os");
   const { setupBrowserRuntime } = await import(`${os.homedir()}/.codex/plugins/cache/openai-bundled/chrome/latest/scripts/browser-client.mjs`);
   globalThis.agent = await setupBrowserRuntime();
   const chrome = (await agent.browsers.list()).find((b) => b.family === "chrome");
   globalThis.browser = await agent.browsers.get(chrome.id);
   console.log(await browser.documentation());
   ```

2. 返ったドキュメントに載っている API だけを使い、`browser.tabs.new()` で自分のタブを作って操作する。

## 制約

- サイトへのアクセス承認が拒否されたら、別の手段で同じ結果を得ようとせず、拒否されたことを報告する。
- この手順で Chrome を検出・操作できない場合でも、Computer Use（`cua_repl`・`cua.getApp("Google Chrome")`）には切り替えず、状況を報告する。
