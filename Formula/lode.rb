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
  version "0.8.0"
  license "MIT"

  head do
    url "https://github.com/aurelius15/lode.git", branch: "main"
    depends_on "go" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/aurelius15/lode/releases/download/v0.8.0/lode_0.8.0_darwin_arm64.tar.gz"
      sha256 "1443fb33c1a5a9e172b7253694da67f8a299cdfcef76bfe5f01708f8ba2a71fb"
    end
    on_intel do
      url "https://github.com/aurelius15/lode/releases/download/v0.8.0/lode_0.8.0_darwin_amd64.tar.gz"
      sha256 "ec363e4d902ea4ad0a82e6f24f54d4bf27772554182f828681bc25a1bba5958f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/aurelius15/lode/releases/download/v0.8.0/lode_0.8.0_linux_arm64.tar.gz"
      sha256 "1c0bb4f9b585c878347a1c7588c8e76c3cff20e5b0db5a84531c7376318775ec"
    end
    on_intel do
      url "https://github.com/aurelius15/lode/releases/download/v0.8.0/lode_0.8.0_linux_amd64.tar.gz"
      sha256 "edca4a1fe78b560c389dfa0d85b583dbac18be2691c829aa274297d4a96bcf56"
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
