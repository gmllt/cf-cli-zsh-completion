# Autocomplétion Zsh pour CF CLI et ses plugins.

_cf_plugin_commands() {
  local cf_binary="$1"

  LC_ALL=C LANG=C "$cf_binary" help -a 2>/dev/null |
    awk '
      /^INSTALLED PLUGIN COMMANDS:$/ {
        plugins = 1
        next
      }

      plugins && /^[^[:space:]]/ {
        exit
      }

      plugins && /^   [^[:space:]]/ {
        print $1
      }
    '
}

_cf_plugin_options() {
  local cf_binary="$1"
  local plugin_command="$2"

  LC_ALL=C LANG=C "$cf_binary" "$plugin_command" -h 2>/dev/null |
    awk '
      /^OPTIONS:$/ {
        options = 1
        next
      }

      options && /^[A-Z][A-Z ]*:$/ {
        exit
      }

      options && /^[[:space:]]+-/ {
        line = $0

        sub(/^[[:space:]]+/, "", line)
        sub(/[[:space:]][[:space:]].*$/, "", line)
        gsub(/,[[:space:]]*/, "\n", line)

        print line
      }
    '
}

_cf_completion() {
  local cf_binary
  local command_name
  local plugin_command
  local is_plugin=0

  local -a cf_arguments
  local -a native_completions
  local -a plugin_commands
  local -a plugin_options
  local -a completions

  cf_binary="${commands[$words[1]]}"
  [[ -n "$cf_binary" ]] || return 1

  cf_arguments=("${words[2,CURRENT]}")

  # Autocomplétion native de CF CLI.
  native_completions=(
    "${(@f)$(
      env GO_FLAGS_COMPLETION=1 \
        "$cf_binary" \
        "${cf_arguments[@]}" \
        2>/dev/null
    )}"
  )

  # Commandes fournies par les plugins installés.
  plugin_commands=(
    "${(@f)$(_cf_plugin_commands "$cf_binary")}"
  )

  completions=("${native_completions[@]}")

  if (( CURRENT == 2 )); then
    # Complétion du nom de commande.
    completions+=("${plugin_commands[@]}")
  elif (( CURRENT >= 3 )); then
    command_name="${words[2]}"

    for plugin_command in "${plugin_commands[@]}"; do
      if [[ "$plugin_command" == "$command_name" ]]; then
        is_plugin=1
        break
      fi
    done

    if (( is_plugin )); then
      plugin_options=(
        "${(@f)$(
          _cf_plugin_options \
            "$cf_binary" \
            "$command_name"
        )}"
      )

      completions+=("${plugin_options[@]}")
    fi
  fi

  # Supprime les doublons.
  typeset -aU completions

  (( ${#completions} )) || return 1

  compadd -- "${completions[@]}"
}

compdef _cf_completion cf
compdef _cf_completion cf7
compdef _cf_completion cf8
