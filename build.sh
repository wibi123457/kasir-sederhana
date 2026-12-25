set -eu
apt-get update -qq
apt-get install -y -qq --no-install-recommends fpc busybox-static cpio curl ca-certificates >/dev/null
[ -f kasir.pas ] || { echo "kasir.pas belum ada di root repo"; exit 1; }
K=/tmp/k; R=$K/root
mkdir -p site $R/bin $R/app $R/proc $R/dev

# boleh ditempel utuh termasuk baris cat ... EOF; isi programnya tidak diubah
cp kasir.pas $K/kasir.pas
sed -i 's/\r$//' $K/kasir.pas
if grep -q "<<'EOF'" $K/kasir.pas; then
  sed -i "0,/<<'EOF'/d;/^EOF[[:space:]]*$/,\$d" $K/kasir.pas
fi
fpc -FE$K -okasir $K/kasir.pas
if ldd $K/kasir >/dev/null 2>&1; then echo "binary kasir tidak statis"; exit 1; fi
cp $K/kasir $R/app/
cp /bin/busybox $R/bin/
cp init $R/init
chmod +x $R/init
(cd $R && find . | cpio -o -H newc | gzip -9) > site/initrd.gz

PKG=$(apt-cache depends linux-image-686 | awk '/Depends: linux-image-/{print $2; exit}')
(cd $K && apt-get download -qq "$PKG" && dpkg-deb -x linux-image-*.deb img)
cp $K/img/boot/vmlinuz-* site/vmlinuz

get() { curl -fsSL -o "site/${1##*/}" "$1"; }
V=https://cdn.jsdelivr.net/npm/v86@0.5.472/build
B=https://cdn.jsdelivr.net/gh/copy/v86@master/bios
X=https://cdn.jsdelivr.net/npm/@xterm/xterm@5.5.0
get $V/libv86.js; get $V/v86.wasm
get $B/seabios.bin; get $B/vgabios.bin
get $X/lib/xterm.js; get $X/css/xterm.css
cp index.html demo.html kasir.pas site/
# laporan, video, dan screenshot
if [ -d assets ]; then cp -r assets site/; fi
