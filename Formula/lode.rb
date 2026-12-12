# Homebrew formula for lode (https://github.com/aurelius15/lode):
#
#   brew install aurelius15/tap/lode          # the release below, prebuilt
#   brew install --HEAD aurelius15/tap/lode   # main, built from source with Go
#
# Written by lode's release workflow (tools/brewformula, from the release's
# checksums.txt) after each stable release; edits here are overwritten.
class Lode < Formula
  desc "Terminal UI for MySQL, MariaDB, PostgreSQL, Redis/Valkey and Kafka"
  homepage "https://github.com/aurelius15/lode"
  version "0.9.0"
  license "MIT"

  head do
    url "https://github.com/aurelius15/lode.git", branch: "main"
    depends_on "go" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/aurelius15/lode/releases/download/v0.9.0/lode_0.9.0_darwin_arm64.tar.gz"
      sha256 "12ec7032b7eb2c32256eabfdc229249ec4408b66699bfa4ebc368e5145f348cd"
    end
    on_intel do
      url "https://github.com/aurelius15/lode/releases/download/v0.9.0/lode_0.9.0_darwin_amd64.tar.gz"
      sha256 "58978b242e80e003ae2ce2111475f7b3fa94eb97131fe9ab84de680ae89b27af"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/aurelius15/lode/releases/download/v0.9.0/lode_0.9.0_linux_arm64.tar.gz"
      sha256 "6de66b98a2a2d9eb48201d826d5163e357d6afce10069f2ba907348019a58764"
    end
    on_intel do
      url "https://github.com/aurelius15/lode/releases/download/v0.9.0/lode_0.9.0_linux_amd64.tar.gz"
      sha256 "c588b05bc28ace9d57a97ed04d472f94749e91cab8d2eb6792050ff27084e09b"
    end
  end

  def install
    if build.head?
      ENV["CGO_ENABLED"] = "0"
      commit = Utils.safe_popen_read("git", "rev-parse", "--short", "HEAD").chomp
      date = Utils.safe_popen_read("git", "show", "-s", "--format=%cs", "HEAD").chomp
      ldflags = "-s -w -X main.version=#{version} -X main.commit=#{commit} -X main.date=#{date}"
      system "go", "build", *std_go_args(ldflags: ldflags), "./cmd/lode"
      system "go", "run", "./tools/genman", "-o", "lode.1", "-version", version.to_s, "-date", date
      man1.install "lode.1"
    else
      bin.install "lode"
      man1.install "manpages/lode.1.gz"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lode --version")
  end
end
