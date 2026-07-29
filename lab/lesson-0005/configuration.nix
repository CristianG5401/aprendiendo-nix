{ ... }:

{
  imports = [
    ./modules/ssh.nix
  ];

  networking.hostName = "homeserver-lab";
  time.timeZone = "America/Bogota";

  # Valor fijo para este laboratorio; no copiar sobre otro sistema.
  system.stateVersion = "24.11";
}
