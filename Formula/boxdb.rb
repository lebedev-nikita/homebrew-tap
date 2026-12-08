class Boxdb < Formula
  desc "SQLite with validated types, exact decimals, and readable YAML storage"
  homepage "https://github.com/lebedev-nikita/boxdb"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lebedev-nikita/boxdb/releases/download/v0.10.0/boxdb-0.10.0-aarch64-apple-darwin.tar.gz"
      sha256 "583096f5eb0b0dc2cf64b09e806ffecb5a0fe002960b26caf5e75de70348ab74"
    end

    on_intel do
      url "https://github.com/lebedev-nikita/boxdb/releases/download/v0.10.0/boxdb-0.10.0.crate"
      sha256 "5e87b887457dbb02fdbca3bef5ef235cf6465444105a22af7a4745e9cba6556c"

      depends_on "cmake" => :build
      depends_on "rust" => :build
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/lebedev-nikita/boxdb/releases/download/v0.10.0/boxdb-0.10.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "4f889e0e984928311d4aea54a1437e28717076b015391d1846f8d2ae1eea6be1"
    end

    on_arm do
      url "https://github.com/lebedev-nikita/boxdb/releases/download/v0.10.0/boxdb-0.10.0.crate"
      sha256 "5e87b887457dbb02fdbca3bef5ef235cf6465444105a22af7a4745e9cba6556c"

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
