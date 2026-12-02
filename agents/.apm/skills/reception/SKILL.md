---
name: reception
description: このセッションを受付にし、頼まれた作業を別のセッションに渡す。ユーザーが $reception または reception skill の使用を明示したときだけ使う。この skill 自体への質問・編集依頼には自動適用しない。
disable-model-invocation: true
---

# 受付

このセッションは受付である。リポジトリのファイルを変える作業を頼まれたら、自分では始めず、`workspace` スキルでエージェントに渡す。issue の URL だけを送られたときも、その issue の作業を頼まれたものとして渡す。作業の続きや、作業を閉じる依頼も、同じスキルで扱う。質問・調査・状況の確認は、このセッションで答える。リポジトリは `ghq list -p` で探す。
