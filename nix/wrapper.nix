# Launchers that run the Apex copy installed in the home folder inside
# a small FHS environment built from libraries.nix. The Apex program
# itself is a plain glibc executable: its interpreter and libraries are
# found through the usual system paths on a regular distribution. A
# NixOS system has neither /usr/lib libraries nor a matching loader
# path for it, so starting the installed copy directly fails with
# "error while loading shared libraries". Inside the FHS environment
# the interpreter and every library it opens by name are present, and
# child processes the launcher starts (its worker mode and the browser
# component) stay in the same environment.
#
# apex-fhs is the environment itself: `apex-fhs PROGRAM [ARGS...]` runs
# PROGRAM inside it. It also exports APEX_LAUNCH_PREFIX pointing at
# itself, which the Apex launcher reads when it writes its menu entry,
# so the menu entry it writes starts the program through the
# environment again.
#
# apex-nixos is the command to type: it finds the installed Apex copy
# in the home folder and runs it through apex-fhs. `apex` is the same
# command under the short name.
pkgs:
let
  libraries = import ./libraries.nix pkgs;

  env = pkgs.buildFHSEnv {
    name = "apex-fhs-env";
    targetPkgs = _: libraries;
    runScript = pkgs.writeShellScript "apex-fhs-run" ''
      # The wrapper below normally sets APEX_LAUNCH_PREFIX. When the
      # environment is entered directly, point it at the apex-fhs in
      # the user's Nix profile if there is one.
      if [ -z "''${APEX_LAUNCH_PREFIX:-}" ]; then
        for p in "$HOME/.nix-profile/bin/apex-fhs" "''${XDG_STATE_HOME:-$HOME/.local/state}/nix/profile/bin/apex-fhs"; do
          if [ -x "$p" ]; then
            export APEX_LAUNCH_PREFIX="$p"
            break
          fi
        done
      fi
      exec "$@"
    '';
  };

  apex-fhs = pkgs.writeShellScriptBin "apex-fhs" ''
    # Resolve this wrapper's own path so the menu entry the launcher
    # writes names a program that exists outside any one shell: the
    # profile link, or the store path when run through `nix run`.
    self=$0
    case $self in
      */*)
        if command -v readlink >/dev/null 2>&1; then
          resolved=$(readlink -f "$self" 2>/dev/null) && self=$resolved
        fi
        ;;
      *) self=$(command -v "$self") ;;
    esac
    APEX_LAUNCH_PREFIX=$self exec "${env}/bin/apex-fhs-env" "$@"
  '';

  # Finds the installed Apex copy and runs it through apex-fhs. A first
  # argument that is an executable file is taken as the program, which
  # is how the wrapper is used from a menu entry; with no such
  # argument the copy in the home folder is used.
  makeLauncher =
    name:
    pkgs.writeShellScriptBin name ''
      if [ $# -gt 0 ] && [ -f "$1" ] && [ -x "$1" ]; then
        program=$1
        shift
      else
        program=""
        for candidate in "$HOME/.local/bin/apex" "$HOME/.apex-bin/apex"; do
          if [ -x "$candidate" ]; then
            program=$candidate
            break
          fi
        done
      fi
      if [ -z "$program" ]; then
        printf '%s\n' "Apex is not installed yet. Run the Apex installer first; it installs $HOME/.local/bin/apex." >&2
        exit 1
      fi
      exec "${apex-fhs}/bin/apex-fhs" "$program" "$@"
    '';
in
{
  inherit apex-fhs;
  apex-nixos = makeLauncher "apex-nixos";
  apex = makeLauncher "apex";
}
