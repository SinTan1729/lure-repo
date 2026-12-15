name='tree-sitter-cli'
version=0.27.3
release=1
desc='An incremental parsing system for programming tools'
homepage='https://github.com/tree-sitter/tree-sitter'
architectures=('amd64' 'arm64')
maintainer='SinTan1729'
license=('MIT')
provides=('tree-sitter')
conflicts=('tree-sitter')
git_repo='tree-sitter/tree-sitter'

sources_amd64=("https://github.com/${git_repo}/releases/latest/download/${name}-linux-x64.zip")
checksums_amd64=('89ec9033f64b5880b46a15b3cc00c4683ac08f649315b79c88c43a3c65a374d2')
sources_arm64=("https://github.com/${git_repo}/releases/latest/download/${name}-linux-arm64.zip")
checksums_arm64=('9dae6d93f89b8b436dc117e87b5cc45fbbb425b2188c24b0e70df369eebecc3b')

package() {
    # Build package
    install-binary "${srcdir}/tree-sitter"
}
