#!/bin/sh
# mac: starts it as reims-ctl 2026-12-24.e566f6f start does. reims-ctl readies it first, as a start does (its OpenCore image's drivers, its logs), then this runs the QEMU command start runs, its output going to logs/qemu.log. Where the command start runs has changed since this was printed, reims-ctl does not run it and says so; your own edits to the QEMU command are never judged.
# Its window opens under -display none; QMP is at the -qmp socket.
set -- /home/michael/.local/share/reims-ctl/qemu/current/bin/qemu-system-x86_64 \
  -name mac \
  -machine 'q35,sata=off,memory-backend=ram,dump-guest-core=off,max-ram-below-4g=1G' \
  -object 'memory-backend-memfd,id=ram,size=15360M,share=on,prealloc=on,prealloc-threads=12' \
  -accel kvm \
  -m 15360M \
  -cpu 'Skylake-Client-noTSX-IBRS,kvm=on,vendor=GenuineIntel,+invtsc,vmware-cpuid-freq=on,vmx=on,sha-ni=on,vaes=on,vpclmulqdq=on,model-id=12th Gen Intel(R) Core(TM) i7-1265U,+ssse3,+sse4.2,+popcnt,+avx,+aes,+xsave,+xsaveopt,check' \
  -smp '6,sockets=1,cores=6,threads=1' \
  -global 'ICH9-LPC.acpi-pci-hotplug-with-bridge-support=off' \
  -global 'ICH9-LPC.disable_s3=1' \
  -device 'pcie-root-port,bus=pcie.0,addr=0x1,slot=1,speed=16,width=32' \
  -device 'isa-applesmc,osk=ourhardworkbythesewordsguardedpleasedontsteal(c)AppleComputerInc' \
  -drive 'if=pflash,format=raw,readonly=on,file=/home/michael/.local/share/reims-ctl/vms/mac/OVMF_CODE.fd' \
  -drive 'if=pflash,format=raw,file=/home/michael/.local/share/reims-ctl/vms/mac/OVMF_VARS.fd' \
  -smbios 'type=2' \
  -smbios 'type=16,error_correction=3' \
  -smbios 'type=17,speed=2666,memory_type=26,slots=4,form_factor=13' \
  -device 'ich9-ahci,id=sata,addr=0x2' \
  -drive 'id=opencore,if=none,format=qcow2,file=/home/michael/.local/share/reims-ctl/vms/mac/opencore.qcow2' \
  -device 'ide-hd,bus=sata.2,drive=opencore,bootindex=1' \
  -drive 'id=disk,if=none,format=qcow2,file=/home/michael/.local/share/reims-ctl/vms/mac/disk.qcow2,l2-cache-size=32M,discard=unmap,discard-no-unref=on' \
  -device 'nvme,drive=disk,serial=reims-ctl,addr=0xa' \
  -drive 'id=installer,if=none,format=raw,snapshot=on,file=/home/michael/.local/share/reims-ctl/vms/mac/installer.img' \
  -device 'ide-hd,bus=sata.4,drive=installer' \
  -netdev 'tap,id=net0,ifname=tap-reims,script=no,downscript=no' \
  -device 'virtio-net-pci,netdev=net0,id=net0,mac=52:54:00:d0:2c:37,addr=0x3' \
  -vga none \
  -device 'reims-graphics-pci,id=gfx,bus=pcie.0,addr=0x4,romfile=/home/michael/.local/share/reims-ctl/prebuilt/ReimsGraphics-fa93c278125eacb8.rom,displays=4,connected=1' \
  -device 'qemu-xhci,id=xhci,addr=0x5,conditional-intr-mapping=on,p2=7,p3=7' \
  -device 'usb-kbd,id=kbd,bus=xhci.0' \
  -device 'usb-tablet,id=tablet,bus=xhci.0' \
  -audiodev 'pipewire,id=snd0,out.fixed-settings=off,out.voices=2,in.fixed-settings=off' \
  -device 'virtio-sound-pci,id=audio,audiodev=snd0,addr=0x7,streams=1' \
  -device 'virtio-sound-pci,id=audioin,audiodev=snd0,addr=0x8,streams=1,input-streams=1' \
  -device 'ich9-intel-hda,id=hda,addr=0x1b' \
  -device 'hda-output,bus=hda.0,audiodev=snd0,ahead-ms=4000' \
  -display none \
  -serial none \
  -monitor none \
  -qmp 'unix:/home/michael/.local/share/reims-ctl/vms/mac/qmp.sock,server=on,wait=off' \
  -trace qemu_system_shutdown_request \
  -pidfile /home/michael/.local/share/reims-ctl/vms/mac/qemu.pid
/home/michael/.cargo/bin/reims-ctl __prepare-start mac --written-from 'command=35276a341dba4604,audio.enabled=b5bea41b,cpus=e7f6c011,disk=d79ca4a4,disk_format=112f4ec0,display.borderless=fcbcf165,display.resolution=777bb213,graphics=0c9c6f38,logs.enabled=fcbcf165,logs.level=3e3e8e84,memory_mib=9a8a104e,name=152effae,network.enabled=b5bea41b,network.mac=689145f0,profile=b20f3685,q35.cpu_flags=07955e43,q35.cpu_model=bfd3407e,q35.disk_controller=a3a30393,q35.disk_port=4e074085,q35.firmware_code=4aea9823,q35.firmware_vars=63ac750d,q35.installer=52da594e,q35.opencore=1baa4443,q35.opencore_format=112f4ec0,stop_timeout_secs=69f59c27' --set 'REIMS_VGPU_LOG=warn' --unset REIMS_VGPU_WINDOW -- "$@" || exit
unset REIMS_VGPU_WINDOW
export REIMS_VGPU_LOG=warn
cd /home/michael/.local/share/reims-ctl/vms/mac || exit
exec "$@" >> /home/michael/.local/share/reims-ctl/vms/mac/logs/qemu.log 2>&1
