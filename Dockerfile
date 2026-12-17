FROM debian:trixie
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    live-build debootstrap debian-archive-keyring \
    syslinux-common isolinux grub-efi-amd64-bin grub-pc-bin \
    mtools dosfstools xorriso squashfs-tools zstd ca-certificates \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /work
CMD ["./build.sh"]
