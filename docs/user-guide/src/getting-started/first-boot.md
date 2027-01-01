*This chapter is for everyone.*

# First Boot

Setting up NeuralDrive for the first time requires a local keyboard and monitor. Once the initial configuration is complete, you can manage the system entirely over your network.

## Booting NeuralDrive

Insert your NeuralDrive USB and power on your hardware. Access your system's boot menu (usually via F12, F11, or Esc) and select the USB drive. You will see the GRUB boot menu with several options:

- **NeuralDrive (Normal):** The standard boot mode. Enables data persistence and hardware acceleration via `nvidia-drm.modeset=1`.
- **NeuralDrive (Safe Mode):** Use this if you encounter display or boot errors. This mode disables modesetting (`nomodeset`), advanced interrupt controllers (`noapic`), and persistence.
- **NeuralDrive (CD Mode - RAM Only):** Loads the entire system into memory (`toram`). Useful for testing or when using physical optical media where persistence is not possible.
- **NeuralDrive (Debug):** Provides detailed boot information by setting `systemd.log_level=debug`. Use this when troubleshooting startup failures.

## Boot Sequence Overview

NeuralDrive follows a structured startup process:
1. **GRUB:** Loads the initial bootloader and kernel parameters.
2. **live-boot:** Initializes the Debian live environment and mounts the persistent partition.
3. **systemd:** Starts core system services.
4. **GPU Detect:** Automatically identifies NVIDIA, AMD, or Intel hardware and loads appropriate drivers.
5. **Services:** Launches the internal API, system monitor, and web interface.
6. **Local console:** Displays service status and network addresses. If DHCP is still pending, use `ip -br address` to check the address later.

## First-Boot Wizard

At the local shell prompt, run `neuraldrive-tui`. The TUI opens the wizard when setup is incomplete.

1. Choose **Begin**.
2. Check the displayed boot device before confirming partition creation. On a fresh USB drive, type `yes` to use the remaining space for persistence. Skipping storage without an existing persistence partition leaves changes temporary.
3. Set and confirm the password for the Linux account `neuraldrive-admin`.
4. Skip the wireless settings if you use Ethernet.
5. Review the model setup instructions. Download models after setup.
6. Save the displayed API key securely. If you created a partition, choose **Finish and reboot** to activate it. Otherwise choose **Finish**.

Use the API key for authenticated requests on port 8443. Open WebUI manages its own accounts separately from the Linux administrator and API key.

## System Initialization Files

NeuralDrive uses a sentinel file to track its state:
- `/etc/neuraldrive/first-boot-complete`: Confirms the user setup wizard has been finished.

Once this file is present, the system will boot directly to the ready state.

Next step: [Web Dashboard](../using/web-dashboard.md)
