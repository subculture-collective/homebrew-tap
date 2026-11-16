# Builds from source, so no Apple Developer ID or notarization is needed.
class Pult < Formula
  desc "Apply one palette across your terminal apps, and undo every change"
  homepage "https://pult.subcult.tv"
  url "https://git.subcult.tv/subculture-collective/pult/releases/download/v0.4.1/pult-0.4.1-src.tar.gz"
  sha256 "1b36bbe8c10475b2b60127e313253bf972a7c9cf70c3ca791deadadeceb0a300"
  license all_of: ["GPL-3.0-only", "MIT"]

  depends_on "go" => :build

  resource "catalog" do
    # Homebrew would decompress a .zst on staging; Pult embeds it compressed.
    url "https://git.subcult.tv/subculture-collective/pult/releases/download/v0.4.1/pult-0.4.1-catalog.db.zst",
        using: :nounzip
    sha256 "c05372aa5f627d8875d6be499babe73abe30afa909b3557f9d520b356e1c4cc3"
  end

  def install
    resource("catalog").stage { cp Dir["*"].first, buildpath/"builtin/catalog.db.zst" }
    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(ldflags: "-s -w -X main.version=#{version} -X git.subcult.tv/subculture-collective/pult.BuiltinVersion=2026.11.16.0", output: bin/"pult"), "./cmd/pult"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pult version")
    assert_match "catalog included", shell_output("#{bin}/pult doctor -state #{testpath}/state")
  end
end
