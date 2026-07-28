{ ... }:

{
  networking.hostName = "homeserver-default-ssh";
  time.timeZone = "America/Bogota";
  networking.firewall.allowedTCPPorts = [ 22 ];

  # Valor fijo para este laboratorio; no copiar sobre otro sistema.
  system.stateVersion = "24.11";
}
