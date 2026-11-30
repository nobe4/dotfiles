{
  lib,
  pkgs,
  config,
  ...
}:
let
  inherit (config) dotfiles;
in
{
  "ls" = "ls --color=auto";
  "ll" = "ls -lah";

  "vi" = "nvim";
  "vim" = "nvim";
  "vst" = "nvim +Git now"; # Run Gstatus at vim startup
  "vih" = "nvim +help\ "; # Jump to vim help
  "vin" = "nvim -Nu NONE"; # Vim without config;
  "vit" = "nvim +tj\ "; # Jump to tag
  "vidir" = "nvim +':normal -'";
  "vio" = "nvim -c 'cbuffer | copen | bdelete! 1'";

  "gd" = "git difftool";
  "ga" = "git add";
  "gb" = "git branch";
  "gbm" = "git branch -M";
  "gc" = "git commit";
  "gl" = "git pull";
  "glo" = "git lg";
  "grhh" = "git reset --hard HEAD";

  "gt" = "git-worktree";
  "gs" = "git-switch";
  "gsa" = "cd $(gt -p add)";
  "gsm" = "cd $(gt path $(git main))";

  "gpf" = "git push --force-with-lease";
  "gsc" = "git switch -c";
  "gss" = "git status";
  "gs-" = "git status -";
  "gst" = "git stash";
  "gg" =
    ''copilot --add-dir "${dotfiles}/copilot/skills/grug/" --interactive "/skills add ${dotfiles}/copilot/skills/grug/" --interactive "/grug" --effort xhigh'';

  "dk" = "docker";
  "bbox" = "docker run -it --rm busybox";
  "dkclean" = "docker system prune --all --force --volumes";
  "dc" = "docker compose";

  "n" = "gh not";
  "nr" = "gh not --repl";
  "ns" = "gh not sync --verbosity 4";

  "l" = "sling";
  "fex" = "$(fzf)";
  "wspec" = "find . -name '*.rb' | entr sh -c 'clear && bundle exec rspec'";

  "xs" = "nix-shell";
  "todo" = "rg -i todo";
  "x509" = "openssl x509 -text -noout";
  "als" = "alias | grep"; # Search through aliases

  "reverse-link" = "find -L /dir/to/start -samefile"; # Find what is linked to a file

  "p8" = "ping -v 8.8.8.8";
  "pg" = "ps aux | grep"; # ps and grep easily
  "kk" = "killall"; # Quicker kill all
  "hmac" = "openssl rand -hex 32";
  "tmp" = "(cd `mktemp -d` && $SHELL --login)";
  "gdb" = "gdb -q"; # Silent GDB

  # ref: http://thexploit.com/secdev/turning-off-buffer-overflow-protections-in-gcc/;
  "gccunsafe" = "gcc -fno-stack-protector -D_FORTIFY_SOURCE=0";
  "gpg" = "GPG_TTY=\"$(tty)\" gpg";
}
// lib.optionalAttrs (config.networking.hostName == "verdi") {
  "ps2" = "nix-shell -p pcsx2 --run pcsx2-qt";
  # trigger long left click with middleclick
  "autoclicker" =
    "nix-shell -p theclicker --run 'sudo theclicker run -d/dev/input/event3 -c25 -C0 -l274 --grab'";
}
// lib.optionalAttrs pkgs.stdenv.isDarwin {
  # Mac Catalina is breaking everything, thanks Tim Apple.;
  # from https://www.kvraudio.com/forum/viewtopic.php?t=530824&start=15;
  "unlockvst" = "xattr -d com.apple.quarantine";
}
