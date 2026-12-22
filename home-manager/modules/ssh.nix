{ config, pkgs, lib, useForwardedSshAgent ? false, ... }:

{
  programs.ssh = {
    enable = true;
    includes = [
      "~/.ssh/config.local"
      "~/.brev/ssh_config"
    ];
    matchBlocks = {
      "*" = {
        extraOptions = {
          "AddKeysToAgent" = "yes";
        } // lib.optionalAttrs pkgs.stdenv.isDarwin {
          "UseKeychain" = "yes";
        };
        controlMaster = "auto";
        controlPath = "~/.ssh/sockets/%r@%h-%p";
        controlPersist = "600";
        serverAliveInterval = 30;
        serverAliveCountMax = 3;
      };
      "github.com" = {
        hostname = "github.com";
        user = "git";
      } // lib.optionalAttrs useForwardedSshAgent {
        # Public half only. It selects the matching key in the forwarded agent.
        identityFile = "~/.ssh/github.pub";
        identitiesOnly = true;
        addKeysToAgent = "no";
      } // lib.optionalAttrs (!useForwardedSshAgent) {
        identityFile = "~/.ssh/id_rsa";
        identitiesOnly = true;
        addKeysToAgent = "yes";
      };
    };
  };

  # Public key for GitHub login and commit signing on forwarded-agent hosts.
  home.file.".ssh/github.pub" = lib.mkIf useForwardedSshAgent {
    text = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCXE4QJR5sPcgatD8EIJNSO9QETcds9gHua27KtUTL3AIgJE1/+S/dZ/splh67MK7/kxp7Iy6O7vzx6CaPqFlWXQjZ+gz3kEqALo3+2zKHBX9QIdADdN5Hn1poTQgQw+fhqeF1lMvQSOBExZQvdgLUNJ1QsOAN0F+QO6c8mfdP/oBheg/rj+IAG4u48yDecGiyNEBB5Gy0+8AzJOZ9qKnnVw69UVNE9ZRLJMc0bO1fKIk1uEyLWp03QfZCsjhK7kYtWzA0qb4MrL/EXjyaLU0XPrFYhjM6paML/z0Po88YnQ92E340EIC8AijfUh/qzUSeo10l74qqu+qse+7ryJFMeY36DMwo66u0ICD7v7UwIoVWmHMEmEI1ksGZI+r9oHamRAxIFf47ZbunAZyQA6EqULNrDlSA+Em8Ub9CCo8aDkt5GAG8ImABwz7L6x7bahoM+g11WeCJyALeELXYZk4oPeuqHLF5kKWOaPA4DpiZSremcway091pezqWwIoAVr32vYUnAEh0y3p2EgI89Kc/mgtegCFQJYBqkq8FwxRGZ9pc52xjliEca6GL9wCre3o4L+ulEIosWi0GG1nh1Q3qq73YWKn0yJWNCW9Huq8SKaW/W8ECB09WzkDt4pHXhY0s2U9hITrVhWt2GvZOlJ3Xx0gfe2WDmjqh4W6v5I6SKBw== tjmontfort12@gmail.com\n";
  };

  # Ensure SSH control socket directory exists
  home.activation.sshSocketDir = ''
    mkdir -p ~/.ssh/sockets
  '';

  # SSH agent forwarding creates per-connection sockets under /tmp/ssh-*.
  # Long-lived remote processes can inherit one of those paths and later lose
  # signing access when the originating SSH session exits. Keep a stable
  # symlink refreshed for every SSH login/command on forwarded-agent hosts.
  home.file.".ssh/rc" = lib.mkIf useForwardedSshAgent {
    executable = true;
    text = ''
      #!/bin/sh
      if [ -n "''${SSH_AUTH_SOCK:-}" ] && [ -S "$SSH_AUTH_SOCK" ]; then
        mkdir -p "$HOME/.ssh"
        chmod 700 "$HOME/.ssh"
        ln -sfn "$SSH_AUTH_SOCK" "$HOME/.ssh/agent.sock"
      fi
    '';
  };

  # Enable a local ssh-agent on Linux unless this host is expected to use
  # an agent forwarded by the client that SSHed into it.
  services.ssh-agent.enable = pkgs.stdenv.isLinux && !useForwardedSshAgent;

  # macOS-specific helper: automatically add key to agent/keychain if not already present
  home.activation.sshAddKey = lib.mkIf pkgs.stdenv.isDarwin ''
    if [ -f ~/.ssh/id_rsa ]; then
      # Only add key if it's not already in the agent
      if ! /usr/bin/ssh-add -l 2>/dev/null | grep -q id_rsa; then
        /usr/bin/ssh-add --apple-use-keychain ~/.ssh/id_rsa 2>/dev/null || true
      fi
    fi
  '';

  # Linux: add your key automatically on login if agent is running and key not already loaded
  home.activation.sshAddKeyLinux = lib.mkIf (pkgs.stdenv.isLinux && !useForwardedSshAgent) ''
    if [ -f ~/.ssh/id_rsa ]; then
      # Check if agent is running and key is not already loaded
      if ! ssh-add -l >/dev/null 2>&1 | grep -q id_rsa; then
        eval "$(ssh-agent -s)" >/dev/null 2>&1 || true
        ssh-add ~/.ssh/id_rsa >/dev/null 2>&1 || true
      fi
    fi
  '';
}
