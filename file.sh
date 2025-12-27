# afiseaza kernel care ruleaza
echo $(uname -r)
cd /home/adavidoaiei/Desktop/linux-6.18.2/

# make clean

# instaleaza pachet
sudo apt-get install libdw-dev

# copie config de la kernelul care ruleaza
cp /boot/config-$(uname -r) .config
make olddefconfig

# creaza folder cu certificate pentru semnare kernel
mkdir -p /home/adavidoaiei/Desktop/linux-6.18.2/debian/

openssl req -new -x509 -newkey rsa:2048 -keyout MOK.key -out MOK.crt -nodes -days 36500 -subj "/CN=Custom Kernel/"

cat MOK.crt MOK.key > canonical-certs.pem

openssl x509 -in MOK.crt -outform DER -out MOK.der
sudo mokutil --import MOK.der

# Creează un certificat dummy valid
openssl req -x509 -nodes -days 1 -subj "/CN=dummy/" -newkey rsa:2048 -keyout dummy.key -out dummy.crt
cat dummy.crt > /home/adavidoaiei/Desktop/linux-6.18.2/debian/canonical-revoked-certs.pem

#afiseaza certificate
ls /home/adavidoaiei/Desktop/linux-6.18.2/debian/

time make -j$(nproc)

sudo make modules_install
echo $(make kernelrelease)
sudo make install
sudo update-initramfs -c -k $(make kernelrelease)
sudo update-grub
