#!/bin/sh
# Builds pe_<version>_amd64.deb (run make -f Makefile.vitruvian first, on vos 0.7.0+git250). The package installs on 0.7 from
# that build on (checked against 0.7.0+git262), and not on 0.8 until that has been checked. Pe finds its Languages, Extensions and Documentation next to itself, so it is installed as a folder.
set -e
umask 022   # (the folders in the package must not be group-writable)
cd "$(dirname "$0")"
ver=$(tr -d ' \r\n' < VERSION)-3
root=$(mktemp -d)
chmod 755 "$root"
app="$root/system/apps/Pe"
mkdir -p "$root/DEBIAN" "$app/Languages" "$app/Extensions" "$root/usr/bin" "$root/usr/share/doc/pe" \
	"$root/system/data/deskbar/menu/Applications"
install -m 755 out-vitruvian/Pe "$app/Pe"
install -m 755 out-vitruvian/libhekkel.so "$app/libhekkel.so"
install -m 755 out-vitruvian/lpe "$app/lpe"
ln -s /system/apps/Pe/lpe "$root/usr/bin/lpe"
for f in out-vitruvian/Languages/*; do install -m 755 "$f" "$app/Languages/$(basename "$f")"; done
for f in out-vitruvian/Extensions/*; do install -m 755 "$f" "$app/Extensions/$(basename "$f")"; done
cp -r doc "$app/Documentation"
install -m 644 License.txt "$root/usr/share/doc/pe/copyright"
ln -s /system/apps/Pe/Pe "$root/usr/bin/pe"
ln -s /system/apps/Pe/Pe "$root/system/data/deskbar/menu/Applications/Pe"
cat > "$root/DEBIAN/postinst" <<'END'
#!/bin/sh
# a .deb carries no file attributes, and icons and signatures are looked up in them: copied from the resources (this also
# copies Pe's dialogs and menus, a few dozen kilobytes; resattr says it cannot copy the resources that have no name, which Pe
# does not need as attributes)
resattr -O -o /system/apps/Pe/Pe /system/apps/Pe/Pe > /dev/null 2>&1 || true
mimeset -f /system/apps/Pe/Pe || true
END
chmod 755 "$root/DEBIAN/postinst"
cat > "$root/DEBIAN/control" <<EOC
Package: pe
Version: $ver
Architecture: amd64
Maintainer: ablyssx74 <noreply@users.noreply.github.com>
Depends: vos (>= 0.7.0+git250), vos (<< 0.8~), libc6, libstdc++6, libpcre2-8-0, libpcre2-posix3
Section: editors
Priority: optional
Description: Pe, a programmer's text editor, for Vitruvian
 Pe, the programmer's editor of Haiku (BeOS) by Maarten Hekkelman: syntax highlighting and a function menu for many
 languages, regular-expression search and replace, grep, diff, projects of Makefiles and Jamfiles, and extensions. Installed in
 /system/apps/Pe. The lpe command opens files in Pe from a terminal and waits until they are closed.
EOC
dpkg-deb --root-owner-group --build "$root" "pe_${ver}_amd64.deb"
