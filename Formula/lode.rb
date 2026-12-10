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
  version "0.7.0"
  license "MIT"

  head do
    url "https://github.com/aurelius15/lode.git", branch: "main"
    depends_on "go" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/aurelius15/lode/releases/download/v0.7.0/lode_0.7.0_darwin_arm64.tar.gz"
      sha256 "16975035193d095e124b51eed61a93acbb010b8f197cc2cbb3500fd7cbc3a1ca"
    end
    on_intel do
      url "https://github.com/aurelius15/lode/releases/download/v0.7.0/lode_0.7.0_darwin_amd64.tar.gz"
      sha256 "d1aeba3c5969303d655f7af2faafc0498f0b1dbbf017a455cc34228ae028c7ea"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/aurelius15/lode/releases/download/v0.7.0/lode_0.7.0_linux_arm64.tar.gz"
      sha256 "23e9119292e195037213d0b3841d762c6eaf6dabe17b6f557693132cb7ebdeef"
    end
    on_intel do
      url "https://github.com/aurelius15/lode/releases/download/v0.7.0/lode_0.7.0_linux_amd64.tar.gz"
      sha256 "d687bf0fd86772bf5d39333f20aaaf3d85ac4829bdb7ce3a551c81cfc7d15d6c"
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
