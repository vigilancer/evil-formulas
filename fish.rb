class Fish < Formula
  desc "User-friendly command-line shell for UNIX-like operating systems"
  homepage "https://fishshell.com"
  url "https://github.com/fish-shell/fish-shell/releases/download/4.10.0/fish-4.10.0.tar.xz"
  sha256 "bb9e3147840f6160f0e45c495981ae78409e699df1f99df81f93f0b408482e98"
  license "GPL-2.0-only"
  compatibility_version 1
  head "https://github.com/fish-shell/fish-shell.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "fee66cc1909440ebd4ef9e076f980d0b566f7df0a74c99711bd3c5a42a10835d"
    sha256 cellar: :any, arm64_golden_gate: "064476fc0042d25de8ee76b1a64aea75126a9b5751159510350575815e45b229"
    sha256 cellar: :any, arm64_tahoe:       "7e30a16a68d9d5acd7e3dae997f85281fda8643578c139fff4c8814a4555d3f9"
    sha256 cellar: :any, arm64_sequoia:     "f43923b1d1254dd780b25b8cf82606ee41dc2c3b1b637d291b79cae05d1d87d8"
    sha256 cellar: :any, arm64_linux:       "ca814f21a712b3fddca7858713dc2de875878a1971dce0eef15332656acd1fe8"
    sha256 cellar: :any, x86_64_linux:      "161808b548eff09bf934f955bf3ade83c2dae7b82eaa62701b808ebdd01513c3"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build
  depends_on "pcre2"

  # The source tarball no longer ships built docs; the macOS app zip does.
  stable do
    resource "docs" do
      url "https://github.com/fish-shell/fish-shell/releases/download/4.10.0/fish-4.10.0.app.zip"
      sha256 "4d57140838d1f05701c67bce1282c8dde1fc7d1f6ba5693e9dfe8ac14229ceb1"
    end
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    args = %W[
      -DCMAKE_INSTALL_SYSCONFDIR=#{etc}
      -DWITH_DOCS=OFF
      -Dextra_functionsdir=#{HOMEBREW_PREFIX}/share/fish/vendor_functions.d
      -Dextra_completionsdir=#{HOMEBREW_PREFIX}/share/fish/vendor_completions.d
      -Dextra_confdir=#{HOMEBREW_PREFIX}/share/fish/vendor_conf.d
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # shortcut: HEAD has no matching release app zip, so HEAD installs without man pages and HTML
    return if build.head?

    resource("docs").stage do
      docs = Pathname("Contents/Resources/base/usr/local/share")
      man1.install docs.glob("man/man1/*")
      (pkgshare/"man/man1").install docs.glob("fish/man/man1/*")
      doc.install docs.glob("doc/fish/*")
    end
  end

  test do
    system bin/"fish", "-c", "echo"
    output = shell_output("#{bin}/fish -c 'set --show fish_function_path'")
    assert_match "#{HOMEBREW_PREFIX}/share/fish/vendor_functions.d", output
    unless build.head?
      assert_path_exists man1/"fish.1"
      assert_path_exists pkgshare/"man/man1/abbr.1"
      assert_path_exists doc/"index.html"
    end
  end
end
