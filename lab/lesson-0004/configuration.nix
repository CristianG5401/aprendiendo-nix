{ config, pkgs, lib, ... }:

{
  networking.hostName = "homeserver-lab";
  time.timeZone = "America/Bogota";
  services.openssh.enable = true;
  networking.firewall.allowedTCPPorts = [ 22 ];

  # Valor fijo para este laboratorio; no copiar sobre otro sistema.
  system.stateVersion = "24.11";
}
