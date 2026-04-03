class Same < Formula
  desc "Cross-agent memory engine with provenance and trust state"
  homepage "https://statelessagent.com"
  version "0.12.5"
  license "BSL-1.1"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/sgx-labs/statelessagent/releases/download/v#{version}/same-darwin-arm64"
    sha256 "519b1327aa9077d508b50f297f0a2c4ebcaa5e54409dbdef022e108f53e2cb4f"
  end

  on_linux do
    on_arm do
      url "https://github.com/sgx-labs/statelessagent/releases/download/v#{version}/same-linux-arm64"
      sha256 "9098475bf45413be3951e8500134f1c8e01cace292babfc412fa45ed8ba1f684"
    end
    on_intel do
      url "https://github.com/sgx-labs/statelessagent/releases/download/v#{version}/same-linux-amd64"
      sha256 "18cf3ec18b877221329d3c228f7e9f82e5c74b08292e30defb7fcd81a7776235"
    end
  end

  def install
    binary_name = stable.url.split("/").last
    bin.install binary_name => "same"
  end

  def post_install
    ohai "SAME installed! Get started:"
    ohai "  same init        # set up a vault in your project"
    ohai "  same demo        # interactive walkthrough"
    ohai "  same search ...  # search your knowledge base"
  end

  test do
    assert_match "same version", shell_output("#{bin}/same version")
  end
end
