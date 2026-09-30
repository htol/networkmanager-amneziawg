pkgname=networkmanager-amneziawg
pkgver=0.1.0
pkgrel=1
pkgdesc="NetworkManager VPN plugin for AmneziaWG"
arch=('any')
license=('MIT')
options=('!debug')
depends=('networkmanager' 'libnm' 'python' 'python-gobject' 'iproute2'
         'amneziawg-tools' 'AMNEZIAWG-MODULE')
source=('nm-amneziawg-service'
        'nm-amneziawg-service.name'
        'nm-amneziawg-service.conf')
sha256sums=('97cb820d0c2ac49761c11c479799323c121c6cf28a8bb6289cc675fc2fc1e401'
            'f7d38bfd41885bfd3b2465b75626366a6b0304b694e835ea45ebfa8e71b03033'
            'd33f515798dc01f5d36bc09c9de67db761deeb28df26998d8272ed3d504b0620')

package() {
  install -Dm755 nm-amneziawg-service "$pkgdir/usr/lib/nm-amneziawg-service"
  install -Dm644 nm-amneziawg-service.name "$pkgdir/usr/lib/NetworkManager/VPN/nm-amneziawg-service.name"
  install -Dm644 nm-amneziawg-service.conf "$pkgdir/usr/share/dbus-1/system.d/nm-amneziawg-service.conf"
}
