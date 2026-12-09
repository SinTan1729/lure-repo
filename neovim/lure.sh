name='neovim'
version=0.13.0
release=1
desc='Fork of Vim aiming to improve user experience, plugins, and GUIs'
homepage='https://neovim.io'
git_repo='neovim/neovim'
architectures=('amd64' 'arm64')
maintainer='SinTan1729'
license=('Apache-2.0')
provides=('neovim')
conflicts=('neovim')

sources_amd64=("https://github.com/${git_repo}/releases/latest/download/nvim-linux-x86_64.tar.gz")
checksums_amd64=('c5729f72f4e1928b5a986237f6b9e0751471724734389c3d6110dab857a805a0')
sources_arm64=("https://github.com/${git_repo}/releases/latest/download/nvim-linux-arm64.tar.gz")
checksums_arm64=('2b7008f7f7dbf794b5d9e9a21422d629b4e46df98954b67eca1e0700c21f98b8')

package() {
    case $ARCH in
    amd64)
        tmp_arch=x86_64
        ;;
    *)
        tmp_arch=$ARCH
        ;;
    esac
    cp -r "${srcdir}/nvim-linux-${tmp_arch}" "${pkgdir}/usr"
}
