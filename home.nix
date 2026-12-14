{ config, lib, pkgs, user, ... }:

let
  dotfiles = "/Users/${user}/lladn/.dots";
in
{
  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "26.05";
  # ripgrep, neovim and nerd-fonts.hack come from configuration.nix
  home.packages = with pkgs; [
    # cli i use constantly
    fd        # fast find
    fzf       # fuzzy finder
    jq        # json on the command line
    lazygit
  ];
  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    AWS_CLI_AUTO_PROMPT = "on-partial";  # aws cli v2 dropdown only for incomplete commands
  };
  home.sessionPath = [ "$HOME/.local/bin" ];

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;      # ghost text from history
    syntaxHighlighting.enable = true;  # commands turn green when valid
    defaultKeymap = "emacs";           # also gives ^A / ^E line start/end for tmux
    history = {
      size = 99999;
      save = 99999;
      path = "$HOME/.zsh_history";
      append = true;
      expireDuplicatesFirst = true;
      ignoreDups = true;
      share = true;
    };
    initContent = ''
      setopt hist_verify

      bindkey '^f' autosuggest-accept

      autoload -z edit-command-line
      zle -N edit-command-line
      bindkey '^X^E' edit-command-line

      eval "$(~/.local/bin/mise activate zsh)"

      # aws cli tab completion (compinit is already run by home-manager)
      autoload -U bashcompinit && bashcompinit
      complete -C aws_completer aws
      zstyle ':completion:*' menu select  # arrow-key dropdown for completions

      # starship shows the azure segment only after `az` runs in this shell
      _show_az_on_use() { [[ $1 == az(|-*| *) ]] && export STARSHIP_SHOW_AZ=1 }
      autoload -Uz add-zsh-hook
      add-zsh-hook preexec _show_az_on_use
    '';
    shellAliases = {
      ".." = "cd ..";
      add = "git add .";
      push = "git push";
      pull = "git pull";
      m = "git switch main";
      cc = "claude";
      ccv = "CLAUDE_CONFIG_DIR=$HOME/.claude-vai claude";
      claude-api = "ANTHROPIC_API_KEY=\"$(security find-generic-password -a $USER -s anthropic-api-key -w)\" claude";
      co = "codex --full-auto";
      vv = "nvim";
      nm = "no-mistakes";
      lsg = "cd ~/workspace";
      rebuild = "~/lladn/.dots/rebuild.sh";

      # kubernetes
      k = "kubectl";
      kns = "kubens";
      ktx = "kubectx";
      kgps = "kubectl get pods";
      kgp = "kubectl get pod";
      kdes = "kubectl describe";
      kdel = "kubectl delete";
      kaf = "kubectl apply -f";
      klog = "kubectl logs";

      # git
      gl = "git log";
      gc = "git checkout";
      gb = "git branch";
      gp = "git pull";
      gs = "git status";
      gps = "git push";
      gcb = "git checkout $(git branch -a | fzf)";
      gsl = "git stash list";
      gsa0 = "git stash apply stash@{0}";
      gss = "git stash save";

      # eza / bat (installed via configuration.nix)
      ls = "eza";
      ll = "eza -lhg";
      lla = "eza -alhg";
      tree = "eza --tree";
      cat = "bat --paging=never --style=plain";
      catt = "bat";
      cata = "bat --show-all --paging=never";
      # azure (one config dir per account, see ~/.azure-*)
      az-vai = "AZURE_CONFIG_DIR=$HOME/.azure-vai az";
      az-mwell = "AZURE_CONFIG_DIR=$HOME/.azure-mwell az";
    };
  };

  # No settings here: config lives in the repo at home/.config/starship.toml.
  programs.starship.enable = true;

  # Live symlinks into the repo (edits apply without a rebuild).
  # home/ mirrors $HOME, so each entry links ~/<path> to home/<path>.
  home.file = lib.genAttrs [
    ".config/nvim"
    ".config/ghostty"
    ".config/mise"
    ".config/starship.toml"
    ".tmux.conf"
    "CODE.md"
    ".claude/settings.json"
    ".claude/CLAUDE.md"
    ".claude/commands"
  ] (path: { source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/${path}"; })
  // {
    # Agent-agnostic rules, shared by every agent that reads AGENTS.md.
    ".claude/AGENTS.md".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
  }
  # Work claude (ccv): own login, history and memory; everything else
  # points back at ~/.claude so both accounts share one config.
  // builtins.listToAttrs (map (p: {
    name = ".claude-vai/${p}";
    value.source = config.lib.file.mkOutOfStoreSymlink "/Users/${user}/.claude/${p}";
  }) [ "settings.json" "CLAUDE.md" "AGENTS.md" "commands" "agents" "skills" "plugins" ]);
}
