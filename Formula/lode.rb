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
  version "0.6.0"
  license "MIT"

  head do
    url "https://github.com/aurelius15/lode.git", branch: "main"
    depends_on "go" => :build
  end

  on_macos do
    on_arm do
      url "https://github.com/aurelius15/lode/releases/download/v0.6.0/lode_0.6.0_darwin_arm64.tar.gz"
      sha256 "be5010bca79b5b81d9413bad2f025cb72639fae8c33af606977fb97d6e233fad"
    end
    on_intel do
      url "https://github.com/aurelius15/lode/releases/download/v0.6.0/lode_0.6.0_darwin_amd64.tar.gz"
      sha256 "7ee239c21d6c7acf22184e44200a89db6101119a17847516316209a7eff027e1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/aurelius15/lode/releases/download/v0.6.0/lode_0.6.0_linux_arm64.tar.gz"
      sha256 "3fcb12936ed78ff6e6dc5381bb2d7c4f8dae79f03c19ec6f2b80b96103936503"
    end
    on_intel do
      url "https://github.com/aurelius15/lode/releases/download/v0.6.0/lode_0.6.0_linux_amd64.tar.gz"
      sha256 "8ba9006cf03271dcfcc8533ab97fa6d18bbbbee8f026be44ee50f3726b616b4d"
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
