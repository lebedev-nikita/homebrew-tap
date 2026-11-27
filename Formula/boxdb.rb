class Boxdb < Formula
  desc "SQLite with validated types, exact decimals, and readable YAML storage"
  homepage "https://github.com/lebedev-nikita/boxdb"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lebedev-nikita/boxdb/releases/download/v0.9.0/boxdb-0.9.0-aarch64-apple-darwin.tar.gz"
      sha256 "1393cd95c01cd861fd35e9e5ec568e17687d9a5102d6bd00fcfff81b1d3b8647"
    end

    on_intel do
      url "https://github.com/lebedev-nikita/boxdb/releases/download/v0.9.0/boxdb-0.9.0.crate"
      sha256 "8fe21eaa8b0d809108fb1ac9579f421489d7b0567d8f7f37277c319edec85614"

      depends_on "cmake" => :build
      depends_on "rust" => :build
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/lebedev-nikita/boxdb/releases/download/v0.9.0/boxdb-0.9.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "0cb6f7f23eb64af2e8961d33326cd37bd6995be7722fb34c809f8aa101a86d71"
    end

    on_arm do
      url "https://github.com/lebedev-nikita/boxdb/releases/download/v0.9.0/boxdb-0.9.0.crate"
      sha256 "8fe21eaa8b0d809108fb1ac9579f421489d7b0567d8f7f37277c319edec85614"

      depends_on "cmake" => :build
      depends_on "rust" => :build
    end
  end

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args if (buildpath/"Cargo.toml").exist?
  end

  def install
    if (buildpath/"Cargo.toml").exist?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "boxdb"
    end
    doc.install "README.md"
    (doc/"docs").install "docs/replication.md"
    (doc/"assets").install "assets/icon.svg"
  end

  test do
    assert_equal "boxdb #{version}\n", shell_output("#{bin}/boxdb --version")
    readable = testpath/"readable.yaml"
    binary = testpath/"binary.boxdb"
    system bin/"boxdb", readable, "--format", "readable", "-e",
           "CREATE TABLE items(id INTEGER); INSERT INTO items VALUES(7)"
    assert_equal "id\n7\n", shell_output("#{bin}/boxdb #{readable} -e 'SELECT id FROM items'")
    assert_match "cannot store TEXT value in INTEGER column",
                 shell_output("#{bin}/boxdb #{readable} -e \"INSERT INTO items VALUES('invalid')\" 2>&1", 1)
    system bin/"boxdb", "convert", readable, binary, "--format", "binary"
    assert_equal "id\n7\n", shell_output("#{bin}/boxdb #{binary} -e 'SELECT id FROM items'")
  end
end
