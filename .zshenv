# Ensure path arrays do not contain duplicates.
typeset -gU path fpath

# Set the list of directories that zsh searches for commands.
path=(
  $HOME/.local/{,s}bin(N)
  /usr/local/{,s}bin(N)
  $path
)

if command -v mise &> /dev/null; then
  eval "$(mise activate zsh --shims)"
fi
