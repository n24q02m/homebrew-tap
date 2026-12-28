class Email < Formula
  desc "Unified IMAP and SMTP email MCP server and CLI"
  homepage "https://github.com/n24q02m/email"
  url "https://registry.npmjs.org/@n24q02m/email/-/email-1.54.3.tgz"
  sha256 "d25aa9a37b30e8352f5d6796fc0b3a18ae34c37c449e6a46eb970ab475bebfdb"
  license "Apache-2.0"

  depends_on "node"

  # Every dependency is pinned by integrity hash: the release tarball's npm-shrinkwrap.json
  # (the tree its release was tested with) or, for a release without one, a package-lock.json
  # resolved from the published package.json as of its publish time. scripts/bump.py
  # regenerates it.
  resource "lock" do
    url "https://raw.githubusercontent.com/n24q02m/homebrew-tap/main/locks/email-1.54.3.package-lock.json"
    sha256 "4e1938d9a88d6158c5df785faa58aeb63473fe15257256e3ab6f12fb12336d23"
  end

  def install
    resource("lock").stage { buildpath.install Dir["*.json"].first => "package-lock.json" }
    pkg = JSON.parse(File.read("package.json"))
    pkg.delete("devDependencies")
    File.write("package.json", "#{JSON.pretty_generate(pkg)}\n")
    system "npm", "ci", "--omit=dev", "--ignore-scripts", "--no-audit", "--no-fund",
           "--cache=#{HOMEBREW_CACHE}/npm_cache"
    libexec.install Dir["*"]
    (bin/"email").write_env_script formula_opt_bin("node")/"node", "#{libexec}/bin/cli.mjs", {}
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/email --version")
  end
end
