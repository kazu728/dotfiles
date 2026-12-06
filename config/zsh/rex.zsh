# nix-darwin's /etc/zshenv resets PATH to a fixed list, dropping the rex directory Rex prepends.
if [ -n "$REX_BIN_DIR" ]; then
  export PATH="$REX_BIN_DIR:$PATH"
fi
