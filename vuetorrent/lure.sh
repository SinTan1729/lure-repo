name='vuetorrent'
version=2.41.0
release=1
desc='The sleekest looking WEBUI for qBittorrent made with Vuejs!'
homepage='https://github.com/WDaan/VueTorrent'
architectures=('all')
maintainer='SinTan1729'
license=('GPL3')
provides=('vuetorrent')
conflicts=('vuetorrent')
git_repo='WDaan/VueTorrent'

sources=("https://github.com/${git_repo}/releases/download/v${version}/${name}.zip")
checksums=('64ddd8d8fcce502abcfe1449749725a80990fc33fafdc1faac64524b60e5ab75')

package() {
    # Unzip and install
    cp -r "${srcdir}" "${pkgdir}/opt"
    # Print usage instructions
    YELLOW='\033[0;33m'
    NC='\033[0m'
    echo -e "${YELLOW}Make sure to choose /opt/vuetorrent as the location of the custom WebUI in  qBittorrent settings."
    echo -e "You might need to mount this directory first if you're using docker.${NC}"
}
