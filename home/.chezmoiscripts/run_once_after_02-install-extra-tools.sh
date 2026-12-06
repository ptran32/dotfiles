#!/bin/sh
set -eu

# Install a few CLI tools that are not consistently packaged by distros.
# Homebrew handles these on macOS; the command checks make this a no-op there.

bin_dir="$HOME/.local/bin"
tool_tmp="$(mktemp -d)"
trap 'rm -rf "$tool_tmp"' EXIT HUP INT TERM

warn() {
  printf 'warning: %s\n' "$*" >&2
}

have() {
  command -v "$1" >/dev/null 2>&1
}

reset_tmp() {
  rm -rf "$tool_tmp"
  mkdir -p "$tool_tmp"
}

install_raw_binary() {
  tool_cmd="$1"
  tool_url="$2"
  have "$tool_cmd" && return 0
  reset_tmp
  if ! curl -fsSL "$tool_url" -o "$tool_tmp/$tool_cmd"; then
    warn "could not download $tool_cmd"
    return 0
  fi
  mkdir -p "$bin_dir"
  install -m 755 "$tool_tmp/$tool_cmd" "$bin_dir/$tool_cmd"
  printf 'Installed %s.\n' "$tool_cmd"
}

install_tar_binary() {
  tool_cmd="$1"
  tool_url="$2"
  have "$tool_cmd" && return 0
  reset_tmp
  if ! curl -fsSL "$tool_url" -o "$tool_tmp/archive.tar.gz"; then
    warn "could not download $tool_cmd"
    return 0
  fi
  if ! tar -xzf "$tool_tmp/archive.tar.gz" -C "$tool_tmp"; then
    warn "could not extract $tool_cmd"
    return 0
  fi
  tool_src="$(find "$tool_tmp" -type f -name "$tool_cmd" | head -n 1)"
  if [ -z "$tool_src" ]; then
    warn "could not find $tool_cmd in its release archive"
    return 0
  fi
  mkdir -p "$bin_dir"
  install -m 755 "$tool_src" "$bin_dir/$tool_cmd"
  printf 'Installed %s.\n' "$tool_cmd"
}

install_zip_binary() {
  tool_cmd="$1"
  tool_url="$2"
  have "$tool_cmd" && return 0
  if ! have unzip; then
    warn "cannot install $tool_cmd without unzip"
    return 0
  fi
  reset_tmp
  if ! curl -fsSL "$tool_url" -o "$tool_tmp/archive.zip"; then
    warn "could not download $tool_cmd"
    return 0
  fi
  if ! unzip -q -o "$tool_tmp/archive.zip" -d "$tool_tmp"; then
    warn "could not extract $tool_cmd"
    return 0
  fi
  tool_src="$(find "$tool_tmp" -type f -name "$tool_cmd" | head -n 1)"
  if [ -z "$tool_src" ]; then
    warn "could not find $tool_cmd in its release archive"
    return 0
  fi
  mkdir -p "$bin_dir"
  install -m 755 "$tool_src" "$bin_dir/$tool_cmd"
  printf 'Installed %s.\n' "$tool_cmd"
}

install_hunk() {
  have hunk && return 0
  if ! have curl || ! have tar; then
    warn "cannot install hunk without curl and tar"
    return 0
  fi

  hunk_version=0.17.0
  case "$cli_os" in
    darwin) hunk_os=darwin ;;
    linux) hunk_os=linux ;;
  esac
  hunk_asset="hunkdiff-${hunk_os}-${hunk_arch}"
  hunk_url="https://github.com/modem-dev/hunk/releases/download/v${hunk_version}/${hunk_asset}.tar.gz"

  reset_tmp
  if ! curl -fsSL "$hunk_url" -o "$tool_tmp/hunk.tar.gz"; then
    warn "could not download hunk"
    return 0
  fi
  if ! tar -xzf "$tool_tmp/hunk.tar.gz" -C "$tool_tmp"; then
    warn "could not extract hunk"
    return 0
  fi

  hunk_src="$tool_tmp/$hunk_asset"
  if [ ! -x "$hunk_src/hunk" ]; then
    hunk_binary="$(find "$tool_tmp" -type f -name hunk | head -n 1)"
    [ -n "$hunk_binary" ] || {
      warn "could not find hunk in its release archive"
      return 0
    }
    hunk_src="$(dirname "$hunk_binary")"
  fi

  hunk_lib="$HOME/.local/lib/hunk"
  mkdir -p "$HOME/.local/lib" "$bin_dir"
  rm -rf "$hunk_lib"
  cp -R "$hunk_src" "$hunk_lib"
  chmod 755 "$hunk_lib/hunk"
  cat > "$bin_dir/hunk" <<EOF
#!/bin/sh
exec "$hunk_lib/hunk" "\$@"
EOF
  chmod 755 "$bin_dir/hunk"
  printf 'Installed hunk %s.\n' "$hunk_version"
}

install_kubectl() {
  have kubectl && return 0
  if ! have curl; then
    warn "cannot install kubectl without curl"
    return 0
  fi
  kubectl_version="$(curl -fsSL https://dl.k8s.io/release/stable.txt || true)"
  if [ -z "$kubectl_version" ]; then
    warn "could not determine the stable kubectl version"
    return 0
  fi
  install_raw_binary kubectl \
    "https://dl.k8s.io/release/${kubectl_version}/bin/${cli_os}/${cli_arch}/kubectl"
}

install_k9s() {
  k9s_os="$cli_os"
  case "$k9s_os" in
    darwin) k9s_os=Darwin ;;
    linux) k9s_os=Linux ;;
  esac
  k9s_arch="$cli_arch"
  install_tar_binary k9s \
    "https://github.com/derailed/k9s/releases/latest/download/k9s_${k9s_os}_${k9s_arch}.tar.gz"
}

install_yazi() {
  case "$cli_os" in
    darwin) yazi_target=apple-darwin ;;
    linux) yazi_target=unknown-linux-gnu ;;
  esac
  install_zip_binary yazi \
    "https://github.com/sxyazi/yazi/releases/latest/download/yazi-${yazi_arch}-${yazi_target}.zip"
}

install_tfenv() {
  have tfenv && return 0
  if ! have git; then
    warn "cannot install tfenv without git"
    return 0
  fi
  tfenv_dir="$HOME/.local/share/tfenv"
  mkdir -p "$HOME/.local/share"
  if [ -d "$tfenv_dir/.git" ]; then
    git -C "$tfenv_dir" pull --ff-only >/dev/null 2>&1 || warn "could not update tfenv"
  else
    rm -rf "$tfenv_dir"
    git clone --depth 1 https://github.com/tfutils/tfenv.git "$tfenv_dir" >/dev/null 2>&1 || {
      warn "could not clone tfenv"
      return 0
    }
  fi
  if [ -x "$tfenv_dir/bin/tfenv" ]; then
    mkdir -p "$bin_dir"
    ln -sf "$tfenv_dir/bin/tfenv" "$bin_dir/tfenv"
    ln -sf "$tfenv_dir/bin/terraform" "$bin_dir/terraform"
    printf 'Installed tfenv.\n'
  fi
}

case "$(uname -s)" in
  Darwin) cli_os=darwin ;;
  Linux) cli_os=linux ;;
  *)
    warn "unsupported OS for extra tools: $(uname -s)"
    exit 0
    ;;
esac

case "$(uname -m)" in
  x86_64|amd64)
    cli_arch=amd64
    hunk_arch=x64
    yazi_arch=x86_64
    ;;
  arm64|aarch64)
    cli_arch=arm64
    hunk_arch=arm64
    yazi_arch=aarch64
    ;;
  *)
    warn "unsupported architecture for extra tools: $(uname -m)"
    exit 0
    ;;
esac

install_hunk
install_kubectl
install_k9s
install_yazi
install_tfenv
