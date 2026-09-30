.PHONY: package install clean

package:
	makepkg -cf

install: package
	sudo pacman -U $$(makepkg --packagelist)

clean:
	rm -f *.pkg.tar.zst
