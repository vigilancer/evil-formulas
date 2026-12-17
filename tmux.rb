class Tmux < Formula
  desc "Terminal multiplexer"
  homepage "https://tmux.github.io/"
  url "https://github.com/tmux/tmux/releases/download/3.8a/tmux-3.8a.tar.gz"
  sha256 "fabf29af2d69e2760f3d07aed912f281907290a25ec4459e31e4b8cff154d0c9"
  license "ISC"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/v?(\d+(?:\.\d+)+[a-z]?)/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "05ff7272c5bc8599d64be284375bf4d26bfa46c3ecaf95916fea81f982ec2770"
    sha256 cellar: :any, arm64_golden_gate: "84dd587577f472fe616f8d1c8ddb275aa1c3faeb47bb4cc2dd0dd2872d69207f"
    sha256 cellar: :any, arm64_tahoe:       "34d1e91979cb773a1dec834d13cc0a5af22e9748504d340bb55a10a2c832c6ef"
    sha256 cellar: :any, arm64_sequoia:     "1094f24ca51c4f4cf659a57c065fdd4b38042173067719083873977d4cdf36fd"
    sha256 cellar: :any, arm64_linux:       "557ddc0e13d3e41b4e24525dfc66467ae9013487cae2a9f4d12ecaa64302633c"
    sha256 cellar: :any, x86_64_linux:      "f3086aac8e9bbcea175bee386c62485cf1e6d8c3a2b280328514ab2a3480c965"
  end

  pour_bottle? do
    on_macos do
      reason "The bottle has no embedded Info.plist, so local network access stays blocked inside tmux."
      satisfy { false }
    end
  end

  head do
    url "https://github.com/tmux/tmux.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "pkgconf" => :build
  depends_on "libevent"
  depends_on "ncurses"
  depends_on "utf8proc"

  uses_from_macos "bison" => :build # for yacc

  on_macos do
    # https://github.com/tmux/tmux/blob/62044f02dff22d304da78ac81b69afcf84872ac7/CHANGES#L169-L170
    # https://github.com/tmux/tmux/issues/5385
    depends_on "jemalloc"
  end

  # runs a server as a test
  allow_network_access! :test

  def install
    system "sh", "autogen.sh" if build.head?

    if OS.mac?
      # Local Network Privacy does not prompt for a Mach-O with no embedded Info.plist.
      (buildpath/"Info.plist").write <<~XML
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
          <key>CFBundleIdentifier</key>
          <string>com.github.tmux</string>
          <key>CFBundleName</key>
          <string>tmux</string>
          <key>CFBundleVersion</key>
          <string>#{version}</string>
          <key>NSLocalNetworkUsageDescription</key>
          <string>tmux needs access to the local network to manage terminal sessions.</string>
        </dict>
        </plist>
      XML
      ENV.append "LDFLAGS", "-Wl,-sectcreate,__TEXT,__info_plist,#{buildpath}/Info.plist"
    end

    args = %W[
      --enable-sixel
      --sysconfdir=#{etc}
      --enable-utf8proc
    ]

    # tmux finds the `tmux-256color` terminfo provided by our ncurses
    # and uses that as the default `TERM`, but this causes issues for
    # tools that link with the very old ncurses provided by macOS.
    # https://github.com/Homebrew/homebrew-core/issues/102748
    args << "--with-TERM=screen-256color" if OS.mac? && MacOS.version < :sonoma

    system "./configure", *args, *std_configure_args
    system "make", "install"
    system "/usr/bin/codesign", "-f", "-s", "-", bin/"tmux" if OS.mac?

    pkgshare.install "example_tmux.conf"
  end

  def caveats
    <<~EOS
      Example configuration has been installed to:
        #{opt_pkgshare}
    EOS
  end

  test do
    system bin/"tmux", "-V"

    if OS.mac?
      assert_match "sectname __info_plist", shell_output("otool -l #{bin}/tmux")
      assert_match "Identifier=com.github.tmux", shell_output("/usr/bin/codesign -dv #{bin}/tmux 2>&1")
    end

    require "pty"

    socket = testpath/tap.user
    PTY.spawn bin/"tmux", "-S", socket, "-f", File::NULL
    sleep 10

    assert_path_exists socket
    assert_predicate socket, :socket?
    assert_equal "no server running on #{socket}", shell_output("#{bin}/tmux -S#{socket} list-sessions 2>&1", 1).chomp
  end
end
