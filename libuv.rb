class Libuv < Formula
  desc "Multi-platform support library with a focus on asynchronous I/O"
  homepage "https://libuv.org/"
  url "https://dist.libuv.org/dist/v1.53.0/libuv-v1.53.0.tar.gz"
  sha256 "cb0d6dd2128d5a95bd242c6cc982a24fe608fa93da57b6b4ec763b0018c53e64"
  license "MIT"
  compatibility_version 1
  head "https://github.com/libuv/libuv.git", branch: "v1.x"

  livecheck do
    url :head
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "83fec50f302ba72f662952fba2eae5468b1b3ac04d397855a6abef87bbcb6370"
    sha256 cellar: :any, arm64_golden_gate: "2fea505cd00bcf4b00c6f39a8a70a7b669b57db9c7ced4195c59221f4647c9b6"
    sha256 cellar: :any, arm64_tahoe:       "76e5d3743160ff4da9a91f35f1e10614ffef9c4aeafb8f44e8e7b07a9bfa32fe"
    sha256 cellar: :any, arm64_sequoia:     "fd36aed546040f791778940d56586bbbeaa2f8ed804f1a957b4baf83657d5b1f"
    sha256 cellar: :any, arm64_linux:       "d0980c41c5fd765f0e2936fccc4ab0e29c147ca464601fca52d2a75621817235"
    sha256 cellar: :any, x86_64_linux:      "5697a3e2ebf129603045c088824fb7fcf5e99fcf139eeed6239bc50375ad4cae"
  end

  depends_on "cmake" => :build

  # The source tarball has no prebuilt man page; the arm64_sequoia bottle does.
  stable do
    resource "man" do
      url "https://ghcr.io/v2/homebrew/core/libuv/blobs/sha256:fd36aed546040f791778940d56586bbbeaa2f8ed804f1a957b4baf83657d5b1f"
      sha256 "fd36aed546040f791778940d56586bbbeaa2f8ed804f1a957b4baf83657d5b1f"
    end
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # shortcut: HEAD has no matching bottle, so a HEAD install has no man page
    return if build.head?

    resource("man").stage do
      man1.install "#{version}/share/man/man1/libuv.1"
    end
  end

  test do
    (testpath/"test.c").write <<~C
      #include <uv.h>
      #include <stdlib.h>

      int main()
      {
        uv_loop_t* loop = malloc(sizeof *loop);
        uv_loop_init(loop);
        uv_loop_close(loop);
        free(loop);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-luv", "-o", "test"
    system "./test"
    assert_path_exists man1/"libuv.1" unless build.head?
  end
end
