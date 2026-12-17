text
cdrom
repo --name=baseos    --baseurl=https://repo.almalinux.org/almalinux/9.9/BaseOS/x86_64/os/
repo --name=appstream --baseurl=https://repo.almalinux.org/almalinux/9.9/AppStream/x86_64/os/
lang en_US.UTF-8
keyboard us
timezone Asia/Manila --utc
network --bootproto=dhcp --device=link --activate --onboot=on
rootpw --lock
user --name=ansible --groups=wheel
sshkey --username=ansible "__SSH_PUBKEY__"
selinux --enforcing
firewall --enabled --service=ssh
bootloader --append="console=ttyS0,115200n8"

zerombr
clearpart --all --initlabel --drives=vda
ignoredisk --only-use=vda
part /boot/efi --fstype=efi --size=600  --ondisk=vda
part /boot     --fstype=xfs --size=1024 --ondisk=vda
part pv.01     --grow --ondisk=vda
volgroup vg_root pv.01
logvol /              --vgname=vg_root --name=lv_root   --fstype=xfs --size=8192
logvol /home          --vgname=vg_root --name=lv_home   --fstype=xfs --size=1024
logvol /tmp           --vgname=vg_root --name=lv_tmp    --fstype=xfs --size=1024
logvol /var           --vgname=vg_root --name=lv_var    --fstype=xfs --size=4096
logvol /var/tmp       --vgname=vg_root --name=lv_vartmp --fstype=xfs --size=1024
logvol /var/log       --vgname=vg_root --name=lv_varlog --fstype=xfs --size=2048
logvol /var/log/audit --vgname=vg_root --name=lv_audit  --fstype=xfs --size=1024
logvol swap           --vgname=vg_root --name=lv_swap   --size=1024
reboot

%packages
@^minimal-environment
cloud-init
cloud-utils-growpart
qemu-guest-agent
python3
lvm2
%end

%post --log=/root/ks-post.log
echo 'ansible ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/ansible
chmod 0440 /etc/sudoers.d/ansible
systemctl enable qemu-guest-agent cloud-init
%end