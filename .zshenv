# Start configuration added by Zim install {{{
#
# User configuration sourced by all invocations of the shell
#

# Ubuntu runs compinit in /etc/zsh/zshrc before Zim loads its modules.
[[ $OSTYPE == linux* ]] && skip_global_compinit=1

# Define Zim location
: ${ZIM_HOME=${ZDOTDIR:-${HOME}}/.zim}
# }}} End configuration added by Zim install

# Append to inherited paths so child shells respect active virtualenvs.
typeset -U path PATH
_user_bins=(~/.local/bin ~/.pixi/bin ~/.deno/bin)
path+=($_user_bins ~/.cargo/bin ~/.bun/bin ~/.atuin/bin(N))

# Bob uses different data directories across machines.
for env_file in ~/{.local/share,Library/Application\ Support}/bob/env/env.sh(N); do
  source "$env_file"
done
unset env_file

# Interactive shells load Vite+ after Homebrew and compinit in .zshrc.
_vite_plus_env="${XDG_CONFIG_HOME:-$HOME/.config}/vite-plus/env"
[[ -r $_vite_plus_env ]] || _vite_plus_env=~/.vite-plus/env
[[ ! -o interactive && -r $_vite_plus_env ]] && source "$_vite_plus_env"
