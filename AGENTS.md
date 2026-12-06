# dotfiles

- `nix fmt` は引数なしだと標準入力を待って止まる。整形は対象の `.nix` ファイルを渡すか、`make check` に任せる。
- flake は git が追跡していないファイルを読まない。新しいファイルは `git add` してから `make check` する。追跡していないままだと、check はそのファイルを見ずに通る。
- public なリポジトリなので、コード・設定名・コメントに勤務先などの固有名詞を書かない。VM 名などは private / work のような抽象名にする。
