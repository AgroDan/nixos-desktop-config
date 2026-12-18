{ config, lib, pkgs, ... }:
let
  clipway = config.services.clipway;
  plugins = pkgs.runCommand "clipway-vmusr-plugins" { } ''
    so=${clipway.package}/lib/open-vm-tools/plugins/vmusr/libdndcp.so
    test -e "$so" || { echo "clipway: $so not found" >&2; exit 1; }
    mkdir -p $out
    ln -s "$so" $out/
  '';
in
{
  # vmusr 13.1.10 requires an environment length from its launcher.
  # Supply zero (systemd already sets the environment) until Clipway handles it.
  systemd.user.services.clipway.serviceConfig.ExecStart =
    lib.mkIf (clipway.enable && lib.versionAtLeast clipway.package.version "13.1.10")
      (lib.mkForce "${pkgs.runtimeShell} -c 'exec ${clipway.package}/bin/vmtoolsd -n vmusr --plugin-path ${plugins} --envFd=3 3</dev/zero'");

  systemd.mounts = [
    {
      where = "/run/vmblock-fuse";
      what = "${pkgs.open-vm-tools}/bin/vmware-vmblock-fuse";
      type = lib.mkForce "fuse.vmware-vmblock-fuse";
      options = lib.mkForce "subtype=vmware-vmblock,default_permissions,allow_other";
    }
  ];
}
