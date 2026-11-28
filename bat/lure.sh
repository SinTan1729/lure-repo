name='bat'
version=0.27.0
release=1
desc='A cat(1) clone with syntax highlighting and Git integration'
homepage='https://github.com/sharkdp/bat'
architectures=('amd64')
maintainer='SinTan1729'
license=('APACHE-2.0' 'MIT')
provides=('bat')
conflicts=('bat')
git_repo='sharkdp/bat'

sources_amd64=("https://github.com/${git_repo}/releases/download/v${version}/bat-v${version}-x86_64-unknown-linux-musl.tar.gz")
checksums_amd64=('350b244087c555d316f82c3c2ee45e3273b4dac2530890be892452eb8aa3d22c')

package() {
    tardir="${srcdir}/bat-v${version}-x86_64-unknown-linux-musl"
    # Binary
    install-binary "${tardir}/bat"
    # Manpage
    install-manual "${tardir}/bat.1"
    # Autocomplete
    install-completion fish bat <"${tardir}/autocomplete/bat.fish"
    install-completion zsh bat <"${tardir}/autocomplete/bat.zsh"
    install-completion bash bat <"${tardir}/autocomplete/bat.bash"
}
