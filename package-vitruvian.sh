#!/bin/sh
# Builds pe_<version>_amd64.deb (run make -f Makefile.vitruvian first, on vos 0.7.0+git250). The package installs on 0.7 from
# that build on (checked against 0.7.0+git262), and not on 0.8 until that has been checked.
# Only the program goes in /system/apps. Languages and Documentation are in /system/data/Pe, the extensions in /system/add-ons/Pe.
set -e
umask 022   # (the folders in the package must not be group-writable)
cd "$(dirname "$0")"
ver=$(tr -d ' \r\n' < VERSION)-7
root=$(mktemp -d)
chmod 755 "$root"
data="$root/system/data/Pe"
addons="$root/system/add-ons/Pe"
mkdir -p "$root/DEBIAN" "$root/system/apps" "$root/usr/lib/pe" "$data/Languages" "$addons" "$root/usr/bin" "$root/usr/share/doc/pe" \
	"$root/system/data/deskbar/menu/Applications"
install -m 755 out-vitruvian/Pe "$root/system/apps/Pe"
install -m 755 out-vitruvian/libhekkel.so "$root/usr/lib/pe/libhekkel.so"
install -m 755 out-vitruvian/lpe "$root/usr/bin/lpe"
for f in out-vitruvian/Languages/*; do install -m 755 "$f" "$data/Languages/$(basename "$f")"; done
for f in out-vitruvian/Extensions/*; do install -m 755 "$f" "$addons/$(basename "$f")"; done
ln -s /system/add-ons/Pe "$data/Extensions"
cp -r doc "$data/Documentation"
install -m 644 License.txt "$root/usr/share/doc/pe/copyright"
ln -s /system/apps/Pe "$root/usr/bin/pe"
ln -s /system/apps/Pe "$root/system/data/deskbar/menu/Applications/Pe"
# Up to -3 /system/apps/Pe was a folder, and dpkg does not put a file where a folder is: the folder is moved aside first, put
# back if the upgrade fails, and removed once it worked (anything in it that was not Pe's is kept).
cat > "$root/DEBIAN/preinst" <<'END'
#!/bin/sh
set -e
if [ -d /system/apps/Pe ] && [ ! -L /system/apps/Pe ]; then
	mv /system/apps/Pe /system/apps/.Pe-before-4
fi
END
cat > "$root/DEBIAN/postrm" <<'END'
#!/bin/sh
set -e
case "$1" in abort-install|abort-upgrade)
	if [ -d /system/apps/.Pe-before-4 ]; then
		if [ -f /system/apps/Pe ]; then rm -f /system/apps/Pe; fi
		if [ ! -e /system/apps/Pe ]; then mv /system/apps/.Pe-before-4 /system/apps/Pe; fi
	fi
esac
END
chmod 755 "$root/DEBIAN/preinst" "$root/DEBIAN/postrm"
cat > "$root/DEBIAN/postinst" <<'END'
#!/bin/sh
old=/system/apps/.Pe-before-4
if [ -d "$old" ]; then
	rm -f "$old/Pe" "$old/lpe" "$old/libhekkel.so"
	for f in /system/data/Pe/Languages/*; do rm -f "$old/Languages/$(basename "$f")"; done
	for f in /system/add-ons/Pe/*; do rm -f "$old/Extensions/$(basename "$f")"; done
	( cd /system/data/Pe/Documentation && find . ! -type d ) | while read -r f; do rm -f "$old/Documentation/$f"; done
	find "$old" -depth -type d -empty -delete
	if [ -d "$old" ]; then echo "Pe: files that were not Pe's are kept in $old"; fi
fi
# a .deb carries no file attributes, and icons and signatures are looked up in them: copied from the resources. Only the
# application metadata (-m: signature, icon, version, file types). All of Pe's resources are 78 attributes, 43 KB, and
# even the metadata is 5.5 KB: a file system that limits the attributes of a file (ext4: about 4 KB) takes the signature and
# the icon, which come first, and refuses the last file-type icons (resattr then exits with an error, hence the || true)
resattr -m -O -o /system/apps/Pe /system/apps/Pe > /dev/null 2>&1 || true
mimeset -f /system/apps/Pe || true
END
chmod 755 "$root/DEBIAN/postinst"
cat > "$root/DEBIAN/control" <<EOC
Package: pe
Version: $ver
Architecture: amd64
Maintainer: ablyssx74 <noreply@users.noreply.github.com>
Depends: vos (>= 0.7.0+git250), vos (<< 0.8~), vos-abi-2, libc6, libstdc++6, libpcre2-8-0, libpcre2-posix3
Section: editors
Priority: optional
Description: Pe, a programmer's text editor, for Vitruvian
 Pe, the programmer's editor of Haiku (BeOS) by Maarten Hekkelman: syntax highlighting and a function menu for many
 languages, regular-expression search and replace, grep, diff, projects of Makefiles and Jamfiles, and extensions. Installed in
 /system/apps, with its data in /system/data/Pe and its extensions in /system/add-ons/Pe. The lpe command opens files in Pe from a terminal and waits until they are closed.
EOC
dpkg-deb --root-owner-group --build "$root" "pe_${ver}_amd64.deb"
