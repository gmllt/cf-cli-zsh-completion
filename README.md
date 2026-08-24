# cf-cli-zsh-completion

_Dynamic Zsh completions for the Cloud Foundry CLI and installed CF plugins._

This plugin provides tab completion for `cf`, `cf7`, and `cf8`. It reads completion data from the locally installed Cloud Foundry CLI, so suggestions stay aligned with the CLI version and plugins available on your machine.

## Features

- Completes built-in Cloud Foundry CLI commands and options.
- Discovers commands provided by installed CF plugins.
- Completes options exposed by `cf <plugin-command> --help`.
- Supports the `cf`, `cf7`, and `cf8` executable names.
- Does not maintain a hard-coded list of CF commands.

## Requirements

- [Zsh](https://www.zsh.org/) with its completion system enabled.
- [Cloud Foundry CLI](https://github.com/cloudfoundry/cli) v7 or v8.
- Standard `awk` utilities.

## Installation

### Oh My Zsh

Clone the repository into the Oh My Zsh custom plugins directory:

```sh
git clone https://github.com/gmllt/cf-cli-zsh-completion \
  "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/cf-cli-zsh-completion"
```

Add the plugin to the `plugins` array in `~/.zshrc`:

```zsh
plugins=(
  # Other plugins...
  cf-cli-zsh-completion
)
```

Restart Zsh:

```sh
exec zsh
```

### Manual installation

Clone the repository:

```sh
git clone https://github.com/gmllt/cf-cli-zsh-completion \
  "$HOME/.zsh/cf-cli-zsh-completion"
```

Source the plugin from `~/.zshrc`, after initializing the Zsh completion system:

```zsh
autoload -Uz compinit
compinit

source "$HOME/.zsh/cf-cli-zsh-completion/cf-cli-zsh-completion.plugin.zsh"
```

Then restart Zsh:

```sh
exec zsh
```

## Usage

Press <kbd>Tab</kbd> while entering a Cloud Foundry CLI command:

```console
$ cf <TAB>
$ cf push --<TAB>
$ cf manager-<TAB>
```

The first two examples use completion information exposed by the CF CLI itself. The third also includes commands from installed CF plugins.

## How it works

Built-in completions are obtained through the completion mechanism used internally by the Cloud Foundry CLI:

```sh
GO_FLAGS_COMPLETION=1 cf <arguments>
```

Installed plugin commands are discovered from:

```sh
cf help -a
```

Options for a plugin command are discovered from its help output:

```sh
cf <plugin-command> --help
```

This keeps the completion list dynamic and avoids embedding a fixed list of commands in the plugin.

## Limitations

- Positional values such as application, organization, space, service, IP address, or port names are not currently completed.
- A CF plugin must expose its options in `cf <plugin-command> --help` for those options to be discovered.
- Completion invokes the local `cf` binary and may therefore be slower than a fully static completion definition.
- The parser expects the section structure produced by the CF CLI v7/v8 help output.

## Troubleshooting

Check that the plugin is loaded:

```zsh
whence -v _cf_completion
```

Check that installed plugin commands are visible to the CF CLI:

```sh
CF_COLOR=false cf help -a
```

After updating the plugin or installing a new CF plugin, restart the shell:

```sh
exec zsh
```

If a plugin command is completed but its options are missing, inspect its help output:

```sh
cf <plugin-command> --help
```

## Contributing

Issues and pull requests are welcome. When reporting a problem, please include:

- The output of `zsh --version`.
- The output of `cf version`.
- Your operating system.
- The command line for which completion fails.
- The relevant output from `cf <command> --help`.

## License

This project is licensed under the [MIT License](LICENSE).


