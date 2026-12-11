# Builds from source, so no Apple Developer ID or notarization is needed.
class Pult < Formula
  desc "Apply one palette across your terminal apps, and undo every change"
  homepage "https://pult.subcult.tv"
  url "https://git.subcult.tv/subculture-collective/pult/releases/download/v0.5.0/pult-0.5.0-src.tar.gz"
  sha256 "5926d6219426c9a03d61c798eda636808e616af939a7dd9740c4d56f0b86e38d"
  license all_of: ["GPL-3.0-only", "MIT", "BSD-3-Clause"]

  depends_on "go" => :build

  resource "catalog" do
    # Homebrew would decompress a .zst on staging; Pult embeds it compressed.
    url "https://git.subcult.tv/subculture-collective/pult/releases/download/v0.5.0/pult-0.5.0-catalog.db.zst",
        using: :nounzip
    sha256 "c06e0ee31b054225d55c36931ab29a26c55ec1414b136b3fc409964eb7444b10"
  end

  def install
    resource("catalog").stage { cp Dir["*"].first, buildpath/"builtin/catalog.db.zst" }
    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(ldflags: "-s -w -X main.version=#{version} -X git.subcult.tv/subculture-collective/pult.BuiltinVersion=2026.12.10.0", output: bin/"pult"), "./cmd/pult"
    (prefix/"LICENSES").install "LICENSES/HuJSON-BSD-3-Clause.txt"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pult version")
    assert_match "catalog included", shell_output("#{bin}/pult doctor -state #{testpath}/state")
  end
end
