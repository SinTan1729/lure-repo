name='fzf'
version=0.77.0
release=1
desc='A command-line fuzzy finder'
homepage='https://github.com/junegunn/fzf'
architectures=('amd64' 'arm64')
maintainer='SinTan1729'
license=('MIT')
provides=('fzf' 'fzf-tmux')
conflicts=('fzf' 'fzf-tmux')
git_repo='junegunn/fzf'

sources_amd64=(
    "https://github.com/${git_repo}/releases/latest/download/fzf-${version}-linux_${ARCH}.tar.gz"
    "https://raw.githubusercontent.com/${git_repo}/v${version}/man/man1/${name}.1"
    "https://raw.githubusercontent.com/${git_repo}/v${version}/shell/completion.zsh"
    "https://raw.githubusercontent.com/${git_repo}/v${version}/shell/completion.bash"
    "https://raw.githubusercontent.com/${git_repo}/v${version}/shell/key-bindings.bash"
    "https://raw.githubusercontent.com/${git_repo}/v${version}/shell/key-bindings.zsh"
    "https://raw.githubusercontent.com/${git_repo}/v${version}/shell/key-bindings.fish"
)
checksums_amd64=(
    '20d43040c0e5f188a0c7b24590dd77b7a8ad511dadd37407312ecbdeb7a28831'
    'e4c1775f446d5fd3b62623e83543a0a813497108f42abba5d051c25f9c8ee195'
    'ce0ba5acc4c6bf5b349349731ffd6e755fb403e08d30566daa75542f0d0c08b5'
    '7fb494f3e08cdd0631b2d2ddad2a679bb660eb472db4c599f2a45e519b1c3a0b'
    'f409c3955555fa5a5e91e51977b72d811f0efda04b3a253a7bfde404429320b0'
    '88e9e813a62e737ee1dc0bb638c171301bb1bc03edc363346fb7026b94280e50'
    '961675f1043b31c8f0195e6375c2f9a51378196e86700b6263cf5f73f78684e7'
)
sources_arm64=(
    "https://github.com/${git_repo}/releases/latest/download/fzf-${version}-linux_${ARCH}.tar.gz"
    "https://raw.githubusercontent.com/${git_repo}/v${version}/man/man1/${name}.1"
    "https://raw.githubusercontent.com/${git_repo}/v${version}/shell/completion.zsh"
    "https://raw.githubusercontent.com/${git_repo}/v${version}/shell/completion.bash"
    "https://raw.githubusercontent.com/${git_repo}/v${version}/shell/key-bindings.bash"
    "https://raw.githubusercontent.com/${git_repo}/v${version}/shell/key-bindings.zsh"
    "https://raw.githubusercontent.com/${git_repo}/v${version}/shell/key-bindings.fish"
)
checksums_arm64=(
    '9411e9793b2f01e355b01ff20e9ebf31eed485b8ff85c9fd9ce0e8ef22f52c3e'
    'e4c1775f446d5fd3b62623e83543a0a813497108f42abba5d051c25f9c8ee195'
    'ce0ba5acc4c6bf5b349349731ffd6e755fb403e08d30566daa75542f0d0c08b5'
    '7fb494f3e08cdd0631b2d2ddad2a679bb660eb472db4c599f2a45e519b1c3a0b'
    'f409c3955555fa5a5e91e51977b72d811f0efda04b3a253a7bfde404429320b0'
    '88e9e813a62e737ee1dc0bb638c171301bb1bc03edc363346fb7026b94280e50'
    '961675f1043b31c8f0195e6375c2f9a51378196e86700b6263cf5f73f78684e7'
)

package() {
    # Binaries
    install-binary "${srcdir}/${name}"
    # install-binary "${srcdir}/${name}-tmux"
    # Manpages
    install-manual "${srcdir}/${name}.1"
    # 	# install-manual "${srcdir}/${name}-tmux.1"
    # Autocomplete
    install-completion zsh "${name}" <"${srcdir}/completion.zsh"
    install-completion bash "${name}" <"${srcdir}/completion.bash"
    # Key-bindings
    command -v fish &>/dev/null && install -Dm644 key-bindings.fish "${pkgdir}/usr/share/fish/vendor_functions.d/${name}_key_bindings.fish"
    command -v bash &>/dev/null && install -Dm644 key-bindings.bash "${pkgdir}/usr/share/${name}/key-bindings.bash"
    command -v zsh &>/dev/null && install -Dm644 key-bindings.zsh "${pkgdir}/usr/share/${name}/key-bindings.zsh"
    # Notice
    YELLOW='\033[0;33m'
    NC='\033[0m'
    echo -e "${YELLOW}For key-binding and completion to work with fish, some manual intervention is required"
    echo -e "Look here for instructions: https://wiki.archlinux.org/title/fzf#fish${NC}"
}
