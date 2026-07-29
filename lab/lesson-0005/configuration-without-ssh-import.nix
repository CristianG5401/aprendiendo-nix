{ ... }:

{
  networking.hostName = "homeserver-lab";
  time.timeZone = "America/Bogota";

  # Caso controlado: modules/ssh.nix existe, pero no participa sin imports.
  system.stateVersion = "24.11";
}
