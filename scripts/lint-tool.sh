#!/usr/bin/env bash
# Usage: bash scripts/lint-tool.sh {ast-grep|swiftlint|detekt|shellcheck|actionlint|ruff}
# Downloads one pinned linter into ${CYL_LINT_CACHE:-~/.cache/cyl-lint}, checks the SHA-256 of the download and of the
# file it runs (on every call, cached or not) and prints that file's path. macOS arm64 and Linux x86_64 only.
# To change a version: take the digests from `gh api repos/<owner>/<repo>/releases/tags/<tag>`, then `shasum -a 256` of
# the unpacked file (lint/README.md). Exit codes: 0 path printed, 2 the tool could not be provided.
set -euo pipefail

tool="${1:?usage: scripts/lint-tool.sh <tool>}"
cache="${CYL_LINT_CACHE:-$HOME/.cache/cyl-lint}"
platform="$(uname -s)-$(uname -m)"
die() { echo "lint-tool.sh: $*" >&2; exit 2; }
case "$platform" in Darwin-arm64 | Linux-x86_64) ;; *) die "no pinned linters for $platform" ;; esac

# pick <mac value> <linux value>
pick() { local mac="$1" linux="$2"; if [[ "$platform" == Darwin-arm64 ]]; then echo "$mac"; else echo "$linux"; fi; }

case "$tool" in
  ast-grep)
    version=0.51.4
    url="https://github.com/ast-grep/ast-grep/releases/download/$version/$(pick app-aarch64-apple-darwin.zip app-x86_64-unknown-linux-gnu.zip)"
    sha=$(pick 84f40ecf1732d4c3adf62a1a5e4b4d02f825f05cf82acdfcd71a85e7100fea2c d45e3e09868fe7feda84a8d3ea507529c651b5a251e4a39b628a4030180b02e1)
    file=ast-grep
    file_sha=$(pick 273448fb8a2e3d1df8c41e91be5906ae3613b57fb4eaf010cd387c2c7935cf56 5ceda19837666c23f196d802402e17d13ce5b1bc9af3a9fb0d6e5cb8f96568b4)
    ;;
  swiftlint)
    version=0.65.1
    url="https://github.com/realm/SwiftLint/releases/download/$version/$(pick portable_swiftlint.zip swiftlint_linux_amd64.zip)"
    sha=$(pick c1e429b0599cf1b516f369a2d9ec04eaf0e436f3c12b637df8851fa52ff694d0 caeed6f4a679c35539ffaf124f6c4ab4a8416917f7d8796279dc52b74026059d)
    # Linux: the statically linked build, which needs no Swift toolchain.
    file=$(pick swiftlint swiftlint-static)
    file_sha=$(pick 52112ece2dfa99c2442a1367f9a365d43784714cf224c3675bf8bc2f18ebd7c8 ad74a829e43f6842e20556c9dab0b536bf53a524c4412f826cd42785c30a2b29)
    ;;
  detekt)
    version=1.23.8
    # Maven Central, which publishes the checksum (.sha256) next to the file; the jar on the GitHub release holds the
    # same classes but other zip metadata, so another digest.
    url="https://repo1.maven.org/maven2/io/gitlab/arturbosch/detekt/detekt-cli/$version/detekt-cli-$version-all.jar"
    sha=3afe89a11120303c73c9bdda3d8fe558dd9070a6937d27819ddc04b275381245
    file="detekt-cli-$version-all.jar"
    file_sha=$sha
    ;;
  shellcheck)
    version=0.12.0
    url="https://github.com/koalaman/shellcheck/releases/download/v$version/shellcheck-v$version.$(pick darwin.aarch64 linux.x86_64).tar.gz"
    sha=$(pick c014f7e5f766d68c9ce6f2cd322f8c2b7e531dc7ad7f008b30ec76b6d606a307 11b3672390576d2dc9d7172d52d51a90f917100b07e0f840a1a96bcc6bc9294e)
    file="shellcheck-v$version/shellcheck"
    file_sha=$(pick ef0bab89fa35e41211ebbca73777ccfec91031cd117dab0b3749d0bef922d034 2e1c33d3178d2638978618a20bdb9d0dc099899d2570d91a6f5cc37224aece46)
    ;;
  actionlint)
    version=1.7.12
    url="https://github.com/rhysd/actionlint/releases/download/v$version/actionlint_${version}_$(pick darwin_arm64 linux_amd64).tar.gz"
    sha=$(pick aba9ced2dee8d27fecca3dc7feb1a7f9a52caefa1eb46f3271ea66b6e0e6953f 8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8)
    file=actionlint
    file_sha=$(pick 8db11704dc296f096216db4db65d86cd7f0ebfdf4c38453a1da276b137b88388 c872d6db8c6bf83a8eaa704fc93999f027d55dffbc63b8a6abdccb47df5f4cd4)
    ;;
  ruff)
    version=0.17.8
    target=$(pick aarch64-apple-darwin x86_64-unknown-linux-gnu)
    url="https://github.com/astral-sh/ruff/releases/download/$version/ruff-$target.tar.gz"
    sha=$(pick 4a03725c823daa642e533db3a50b8d76b11149626ec39b0bcc1ad4b356704f5b eb8f0373b712c82e328f85665d1db98ca3442c7e3a7bf6ba64bc9cbaaf94d5d5)
    file="ruff-$target/ruff"
    file_sha=$(pick 9c6dfc86821b93b43a4f98f0280b250127d2b490350a6d628139acdbb9c8ff35 fb2f2e382a5a9d4fa90bd76e9f7170a035f36a7ca69e2c63c6f1b137196d423b)
    ;;
  *) die "unknown tool '$tool'" ;;
esac

sha256() {
  local path="$1"
  if command -v sha256sum > /dev/null; then sha256sum "$path"; else shasum -a 256 "$path"; fi | cut -d ' ' -f 1
}

# The file's digest is part of the name, so that another project's different pin of the same version has its own folder.
dir="$cache/$tool-$version-$platform-${file_sha:0:12}"
if [[ ! -f "$dir/$file" ]]; then
  mkdir -p "$cache"
  work="$(mktemp -d "$cache/.download.XXXXXX")"
  trap 'rm -rf "$work"' EXIT
  asset="$work/${url##*/}"
  curl -fsSL --proto '=https' --proto-redir '=https' --retry 4 --retry-all-errors --connect-timeout 10 -o "$asset" "$url" >&2 ||
    die "download failed: $url"
  [[ "$(sha256 "$asset")" == "$sha" ]] || die "SHA-256 mismatch for $url"
  mkdir "$work/out"
  case "$asset" in
    *.zip) unzip -q "$asset" -d "$work/out" ;;
    *.tar.gz) tar -xzf "$asset" -C "$work/out" ;;
    *) cp "$asset" "$work/out/$file" ;;
  esac
  rm -rf "$dir"
  mv "$work/out" "$dir"
fi
[[ "$(sha256 "$dir/$file")" == "$file_sha" ]] || die "SHA-256 mismatch for $dir/$file (delete $dir and retry)"
echo "$dir/$file"
