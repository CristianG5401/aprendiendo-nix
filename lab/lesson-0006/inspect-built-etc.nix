let
  builtEtc = import ./build-etc.nix;
in
{
  hostName = builtins.readFile "${builtEtc}/etc/hostname";
  sshdConfigExists = builtins.pathExists "${builtEtc}/etc/ssh/sshd_config";
}
