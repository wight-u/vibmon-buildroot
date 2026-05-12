# vibmon-buildroot

Buildroot `BR2_EXTERNAL` layer for the vibmon RPi 5 image. Packages the gateway binary and kernel module, and configures systemd + udev.

```bash
make BR2_EXTERNAL=/path/to/vibmon-buildroot vibmon_rpi5_defconfig
make -j$(nproc)
sudo dd if=output/images/sdcard.img of=/dev/sdX bs=4M status=progress && sync
```

**Partition layout:** `boot (64MB, vfat) | rootfs (256MB, ext4 ro) | data (512MB, ext4 rw)`

`/data` holds the SQLite database, logs, and FFTW wisdom — only writable partition.

## License

GPL-2.0
