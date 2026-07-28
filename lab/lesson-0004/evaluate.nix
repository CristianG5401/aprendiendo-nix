let
  evaluatedSystem = import <nixpkgs/nixos> {
    configuration = ./configuration.nix;
  };
in
{
  allowedTCPPorts = evaluatedSystem.config.networking.firewall.allowedTCPPorts;
  hostName = evaluatedSystem.config.networking.hostName;
  sshEnabled = evaluatedSystem.config.services.openssh.enable;
  timeZone = evaluatedSystem.config.time.timeZone;
}
