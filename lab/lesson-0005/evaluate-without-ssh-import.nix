let
  evaluatedSystem = import <nixpkgs/nixos> {
    configuration = ./configuration-without-ssh-import.nix;
  };
in
{
  allowedTCPPorts = evaluatedSystem.config.networking.firewall.allowedTCPPorts;
  sshEnabled = evaluatedSystem.config.services.openssh.enable;
}
