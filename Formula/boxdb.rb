class Boxdb < Formula
  desc "SQLite with validated types, exact decimals, and readable YAML storage"
  homepage "https://github.com/lebedev-nikita/boxdb"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/lebedev-nikita/boxdb/releases/download/v0.11.0/boxdb-0.11.0-aarch64-apple-darwin.tar.gz"
      sha256 "7c407a704fc152720293730e078b6ec4610434857ad73fd3c848d8d377d0d0fc"
    end

    on_intel do
      url "https://github.com/lebedev-nikita/boxdb/releases/download/v0.11.0/boxdb-0.11.0.crate"
      sha256 "680b824a227cfceebb8f997d8c3f8076b8068e8905efe090ba6b2f34db53414d"

      depends_on "cmake" => :build
      depends_on "rust" => :build
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/lebedev-nikita/boxdb/releases/download/v0.11.0/boxdb-0.11.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "934d1e3fb28d38fadc15317da1dde04cbc3da6f565442acfc3be3e8e4b8385b9"
    end

    on_arm do
      url "https://github.com/lebedev-nikita/boxdb/releases/download/v0.11.0/boxdb-0.11.0.crate"
      sha256 "680b824a227cfceebb8f997d8c3f8076b8068e8905efe090ba6b2f34db53414d"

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
