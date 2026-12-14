class Fastretrieval < Formula
  desc "Multi-model retrieval runtime for ONNX and GGUF embeddings and reranking"
  homepage "https://github.com/n24q02m/fastretrieval"
  url "https://files.pythonhosted.org/packages/14/76/e4ab1f04578df0f5eff1dbb6dbeb9807e8b6a1860c41736cf6f84de8f3a7/fastretrieval-1.18.4-py3-none-any.whl", using: :nounzip
  sha256 "48bd9ea35555536580b98601160aaea4b049c5eeae8578c4f6ffd77200560ca5"
  license "Apache-2.0"

  depends_on "python@3.13"
  depends_on "uv"

  on_macos do
    # onnxruntime publishes macOS wheels for arm64 on macOS 14 or later only.
    depends_on arch: :arm64
    depends_on macos: :sonoma
  end

  # Every dependency is pinned by hash: `lock` is the release tag's uv.lock exported as
  # requirements, `build-lock` the build backends of dependencies that publish only an
  # sdist. scripts/bump.py regenerates both on each bump.
  resource "lock" do
    url "https://raw.githubusercontent.com/n24q02m/homebrew-tap/main/locks/fastretrieval-1.18.4.txt"
    sha256 "8ae36b33587bc99976d3b7d473948d747acba158a6bd39e3729c2d87de371b41"
  end

  resource "build-lock" do
    url "https://raw.githubusercontent.com/n24q02m/homebrew-tap/main/locks/fastretrieval-1.18.4.build.txt"
    sha256 "e4c1d2accc409d371bba838a4cc75cbbf6983236549e88fd52b22133c854058e"
  end

  def install
    libexec.install Dir["*.whl"]
    resource("lock").stage { libexec.install Dir["*.txt"].first => "requirements.txt" }
    resource("build-lock").stage { libexec.install Dir["*.txt"].first => "build-requirements.txt" }
    venv = var/"fastretrieval/venv"
    bin.write_exec_script venv/"bin/fastretrieval-server"
  end

  # The environment lives outside the keg: prebuilt native extensions in the dependency
  # tree leave no Mach-O header room for keg relocation. The lock already is the release's
  # resolved environment (including its uv overrides), so there is no `uv pip check`.
  post_install_steps do
    remove "{{var}}/fastretrieval/venv", recursive: true
    run "{{HOMEBREW_PREFIX}}/opt/uv/bin/uv",
        args: ["venv", "--quiet", "--python", "{{HOMEBREW_PREFIX}}/opt/python@3.13/bin/python3.13",
               "{{var}}/fastretrieval/venv"],
        env:  { "UV_PYTHON_DOWNLOADS" => "never" }
    run "{{HOMEBREW_PREFIX}}/opt/uv/bin/uv",
        args: ["pip", "install", "--python", "{{var}}/fastretrieval/venv/bin/python", "--require-hashes",
               "--only-binary", ":all:", "--no-deps", "--quiet", "-r", "{{libexec}}/build-requirements.txt"]
    run "{{HOMEBREW_PREFIX}}/opt/uv/bin/uv",
        args: ["pip", "install", "--python", "{{var}}/fastretrieval/venv/bin/python", "--require-hashes",
               "--only-binary", ":all:", "--no-deps", "--quiet", "--no-build-isolation",
               "-r", "{{libexec}}/requirements.txt"]
    run "{{HOMEBREW_PREFIX}}/opt/uv/bin/uv",
        args: ["pip", "install", "--python", "{{var}}/fastretrieval/venv/bin/python", "--no-deps", "--no-index",
               "--quiet", "--find-links", "{{libexec}}", "fastretrieval=={{version}}"]
  end

  def caveats
    <<~EOS
      fastretrieval-server runs from a Python environment in #{var}/fastretrieval/venv, rebuilt on each install
      or upgrade. `brew uninstall fastretrieval` leaves it; delete that directory to reclaim space.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fastretrieval-server --version")
  end
end
