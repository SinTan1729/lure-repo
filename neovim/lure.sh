name='neovim'
version=0.12.7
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
checksums_amd64=('bb488a65a18b75c4bf35f128ac91b962eab845ba0e89685f33609b70f6090a12')
sources_arm64=("https://github.com/${git_repo}/releases/latest/download/nvim-linux-arm64.tar.gz")
checksums_arm64=('30a7b798b35426f6d3197c6b780f6f3860125c14f8cc12d10df1d43e60aee4eb')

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
