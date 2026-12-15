name='fzf'
version=0.76.0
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
    '7eb7b8db41cd3d996979cc816e79221613aa841ab895943b4156fca44177d4a5'
    '622950385b26a28b779cab9e2891b689a79de50d441f5959b92a104935b656ae'
    'ce0ba5acc4c6bf5b349349731ffd6e755fb403e08d30566daa75542f0d0c08b5'
    '70be6f055b5a8577e8864ef58c18cd281b38c5c276f722a2f9158e152e3c2358'
    '5195d64949263c62cfe88d7dbfe4cfa3183380533a41d226acbe243108b0119f'
    '88e9e813a62e737ee1dc0bb638c171301bb1bc03edc363346fb7026b94280e50'
    '8dce44db3393a7911e59e9ceb0c7d868d12dbec43c69c1994bce1bb916ce28c3'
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
    '1c392676742a34bbadbfd8d8b5223836016a6da9afdc35e6785e32d57d5e85b4'
    '622950385b26a28b779cab9e2891b689a79de50d441f5959b92a104935b656ae'
    'ce0ba5acc4c6bf5b349349731ffd6e755fb403e08d30566daa75542f0d0c08b5'
    '70be6f055b5a8577e8864ef58c18cd281b38c5c276f722a2f9158e152e3c2358'
    '5195d64949263c62cfe88d7dbfe4cfa3183380533a41d226acbe243108b0119f'
    '88e9e813a62e737ee1dc0bb638c171301bb1bc03edc363346fb7026b94280e50'
    '8dce44db3393a7911e59e9ceb0c7d868d12dbec43c69c1994bce1bb916ce28c3'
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
