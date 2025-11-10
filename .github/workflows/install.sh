#!/bin/bash

echo "🌀 NetFrame NetOS Installer v0.1.0"
echo "----------------------------------"

# Step 1: Check for root
if [ "$EUID" -ne 0 ]; then
  echo "❌ Please run as root"
  exit 1
fi

# Step 2: Ask for target disk
read -p "Enter target disk (e.g., /dev/sda): " DISK

# Step 3: Partition and format
echo "⚙️ Partitioning $DISK..."
parted --script $DISK mklabel gpt \
  mkpart primary ext4 1MiB 100%

echo "🧼 Formatting..."
mkfs.ext4 ${DISK}1

# Step 4: Mount and install base system
mount ${DISK}1 /mnt
echo "📦 Installing NetFrame base system..."
debootstrap --arch amd64 stable /mnt http://deb.debian.org/debian

# Step 5: Chroot and configure NetFrame
cp $0 /mnt/root/netos-installer.sh
arch-chroot /mnt /bin/bash << 'EOF'
echo "🔧 Configuring NetFrame NetOS..."

# Install core packages
apt update
apt install -y tmux curl wget git sudo \
  netctl netfs netsec n-bash

# Set n-bash as default shell
chsh -s /usr/bin/n-bash root

# Enable services
systemctl enable netfs
systemctl enable netctl
systemctl enable netsec

# Create default tmux layout
cat > /root/.tmux.conf << TMUX
new-session -s netos
split-window -h
split-window -v
select-pane -t 0
TMUX

# Auto-launch tmux on login
echo '[[ -z "$TMUX" ]] && tmux attach || tmux new -s netos' >> /root/.bash_profile

echo "✅ NetFrame NetOS configuration complete."
EOF

# Step 6: Set root password
echo "🔒 Set root password:"
passwd

# Step 7: Finalize
umount -R /mnt
echo "✅ Installation complete. enter chmod +x netos.sh then run ./netos.sh."
echo 67 lines!
