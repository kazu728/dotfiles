---
name: maestro
description: 頼まれた作業を自分では始めず、別のセッションに渡す。ユーザーが $maestro または maestro skill の使用を明示したときだけ使う。この skill 自体への質問・編集依頼には自動適用しない。
disable-model-invocation: true
---

# 作業の引き渡し

リポジトリのファイルを変える作業を頼まれたら、自分では始めず、`workspace` スキルでエージェントに渡す。issue の URL だけを送られたときも、その issue の作業を頼まれたものとして渡す。リポジトリは `ghq list -p` で探す。
