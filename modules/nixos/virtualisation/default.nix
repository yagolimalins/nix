#
# virtualisation.nix — Containers and VMs
#
# Docker as the container runtime (also the OCI-containers backend used by
# postgresql.nix and sqlserver.nix), plus libvirt/QEMU/KVM + virt-manager.
# Docker starts at boot. Local Ollama lives in mine.ollama.
#
{
  config,
  lib,
  pkgs,
  namespace,
  ...
}:

let
  cfg = config.${namespace}.virtualisation;
in
{
  options.${namespace}.virtualisation.enable =
    lib.mkEnableOption "Docker, libvirt/QEMU/KVM and virt-manager";

  config = lib.mkIf cfg.enable {
    virtualisation.docker = {
      enable = true;
      enableOnBoot = true;
      daemon.settings.live-restore = false;
    };
    virtualisation.oci-containers.backend = "docker";

    virtualisation.libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        swtpm.enable = true;
      };
    };
    virtualisation.spiceUSBRedirection.enable = true;

    programs.virt-manager.enable = true;

    # Dir pools under $HOME make libvirt stat ~/.gvfs (FUSE) and fail/spam
    # "Permission denied" / "Connection refused". Keep images outside home.
    systemd.tmpfiles.rules = [ "d /var/lib/libvirt/images 0751 root root -" ];
    systemd.services.libvirt-storage-outside-home = {
      description = "Ensure libvirt storage pools are outside home directories";
      after = [ "libvirtd.service" ];
      requires = [ "libvirtd.service" ];
      wantedBy = [ "multi-user.target" ];
      path = [
        pkgs.libvirt
        pkgs.coreutils
        pkgs.gnused
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        set -euo pipefail

        for pool in $(virsh pool-list --all --name); do
          [ -n "$pool" ] || continue
          target=$(virsh pool-dumpxml "$pool" 2>/dev/null \
            | sed -n 's|.*<path>\(.*\)</path>.*|\1|p' | head -n1)
          case "$target" in
            /home/*)
              # Deactivate + stop autostart; leave XML so disks can be migrated.
              virsh pool-destroy "$pool" 2>/dev/null || true
              virsh pool-autostart "$pool" --disable 2>/dev/null || true
              ;;
          esac
        done

        if ! virsh pool-info default >/dev/null 2>&1; then
          virsh pool-define-as default dir --target /var/lib/libvirt/images
          virsh pool-build default || true
        fi
        virsh pool-start default 2>/dev/null || true
        virsh pool-autostart default
      '';
    };
  };
}
