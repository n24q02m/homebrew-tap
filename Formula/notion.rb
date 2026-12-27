class Notion < Formula
  desc "Workspace and document MCP server and CLI for Notion"
  homepage "https://github.com/n24q02m/notion"
  url "https://registry.npmjs.org/@n24q02m/notion/-/notion-2.50.1.tgz"
  sha256 "d579e0325096558cea6b84a2b7c03e4cc58f37b8a3aa6e20cd16190fd1ebe51e"
  license "Apache-2.0"

  depends_on "node"

  # Every dependency is pinned by integrity hash: the release tarball's npm-shrinkwrap.json
  # (the tree its release was tested with) or, for a release without one, a package-lock.json
  # resolved from the published package.json as of its publish time. scripts/bump.py
  # regenerates it.
  resource "lock" do
    url "https://raw.githubusercontent.com/n24q02m/homebrew-tap/main/locks/notion-2.50.1.package-lock.json"
    sha256 "acd3d342b6d1133cdc7387b1d3f54591dfb3d41e6cae0467fbf8d58831e566f7"
  end

  def install
    resource("lock").stage { buildpath.install Dir["*.json"].first => "package-lock.json" }
    pkg = JSON.parse(File.read("package.json"))
    pkg.delete("devDependencies")
    File.write("package.json", "#{JSON.pretty_generate(pkg)}\n")
    system "npm", "ci", "--omit=dev", "--ignore-scripts", "--no-audit", "--no-fund",
           "--cache=#{HOMEBREW_CACHE}/npm_cache"
    libexec.install Dir["*"]
    (bin/"notion").write_env_script formula_opt_bin("node")/"node", "#{libexec}/bin/cli.mjs", {}
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/notion --version")
  end
end
