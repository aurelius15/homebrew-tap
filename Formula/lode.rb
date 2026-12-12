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
  version "0.9.1"
  license "MIT"

  head do
    url "https://github.com/aurelius15/lode.git", branch: "main"
    depends_on "go" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/aurelius15/lode/releases/download/v0.9.1/lode_0.9.1_darwin_arm64.tar.gz"
      sha256 "33f832d1262c9ae7643153212b3337d57edd2038e7a0eaea387af5748303bba1"
    end
    on_intel do
      url "https://github.com/aurelius15/lode/releases/download/v0.9.1/lode_0.9.1_darwin_amd64.tar.gz"
      sha256 "973130eab18f5dc0374a057b6143e8eaaa1c3518749dc37be8748ce1e1e33ab2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/aurelius15/lode/releases/download/v0.9.1/lode_0.9.1_linux_arm64.tar.gz"
      sha256 "618f6432e0b59b6c4525d88c82fe8c2b5164c1066ba4c73ae23be49e83e6673a"
    end
    on_intel do
      url "https://github.com/aurelius15/lode/releases/download/v0.9.1/lode_0.9.1_linux_amd64.tar.gz"
      sha256 "d8935626f3ee7ad611bd33140b6e717929248f7e6f23d3fd3995899a68fad091"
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
