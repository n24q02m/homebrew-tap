class Bsr < Formula
  desc "Drop-in python-semantic-release fork with built-in release-safety guards"
  homepage "https://github.com/n24q02m/better-semantic-release"
  url "https://files.pythonhosted.org/packages/80/40/f12ca7d199a3799a6c1c51b37f85283ee54962ce1973e3fea728740f9e0d/better_semantic_release-1.18.0-py3-none-any.whl", using: :nounzip
  sha256 "e7f7668bd9f51bfcaf3104490a1dc29805c024fda4b4d890208bdd82f662018c"
  license "Apache-2.0"

  depends_on "python@3.13"
  depends_on "uv"

  # Every dependency is pinned by hash: `lock` is the release tag's uv.lock exported as
  # requirements, `build-lock` the build backends of dependencies that publish only an
  # sdist. scripts/bump.py regenerates both on each bump.
  resource "lock" do
    url "https://raw.githubusercontent.com/n24q02m/homebrew-tap/main/locks/bsr-1.18.0.txt"
    sha256 "1baf79cfcfa1f4531abc17e25d66993ead1a588a208cf3688743d7ac0ee18b0d"
  end

  resource "build-lock" do
    url "https://raw.githubusercontent.com/n24q02m/homebrew-tap/main/locks/bsr-1.18.0.build.txt"
    sha256 "811696eb1d361e631e1f0c3845cd6f8f01d92f874c379c14df74319fdba9aa8a"
  end

  def install
    libexec.install Dir["*.whl"]
    resource("lock").stage { libexec.install Dir["*.txt"].first => "requirements.txt" }
    resource("build-lock").stage { libexec.install Dir["*.txt"].first => "build-requirements.txt" }
    venv = var/"bsr/venv"
    bin.write_exec_script venv/"bin/bsr"
  end

  # The environment lives outside the keg: prebuilt native extensions in the dependency
  # tree leave no Mach-O header room for keg relocation. The lock already is the release's
  # resolved environment (including its uv overrides), so there is no `uv pip check`.
  post_install_steps do
    remove "{{var}}/bsr/venv", recursive: true
    run "{{HOMEBREW_PREFIX}}/opt/uv/bin/uv",
        args: ["venv", "--quiet", "--python", "{{HOMEBREW_PREFIX}}/opt/python@3.13/bin/python3.13",
               "{{var}}/bsr/venv"],
        env:  { "UV_PYTHON_DOWNLOADS" => "never" }
    run "{{HOMEBREW_PREFIX}}/opt/uv/bin/uv",
        args: ["pip", "install", "--python", "{{var}}/bsr/venv/bin/python", "--require-hashes",
               "--only-binary", ":all:", "--no-deps", "--quiet", "-r", "{{libexec}}/build-requirements.txt"]
    run "{{HOMEBREW_PREFIX}}/opt/uv/bin/uv",
        args: ["pip", "install", "--python", "{{var}}/bsr/venv/bin/python", "--require-hashes",
               "--only-binary", ":all:", "--no-deps", "--quiet", "--no-build-isolation",
               "-r", "{{libexec}}/requirements.txt"]
    run "{{HOMEBREW_PREFIX}}/opt/uv/bin/uv",
        args: ["pip", "install", "--python", "{{var}}/bsr/venv/bin/python", "--no-deps", "--no-index",
               "--quiet", "--find-links", "{{libexec}}", "better-semantic-release=={{version}}"]
  end

  def caveats
    <<~EOS
      bsr runs from a Python environment in #{var}/bsr/venv, rebuilt on each install
      or upgrade. `brew uninstall bsr` leaves it; delete that directory to reclaim space.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bsr --version")
  end
end
