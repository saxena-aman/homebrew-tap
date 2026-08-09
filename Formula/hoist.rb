# Homebrew formula for Hoist.
#
# Builds from source deliberately. There is no paid Apple Developer identity behind
# this project, so a downloaded .app cannot be notarized and Gatekeeper would
# quarantine it — every user would have to right-click-Open or run xattr. Compiling
# locally sidesteps that entirely: Gatekeeper does not apply to something you built.
class Hoist < Formula
  desc "Fast drag-and-drop uploads over SSH, using several connections at once"
  homepage "https://github.com/saxena-aman/hoist"
  url "https://github.com/saxena-aman/hoist/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "1b6a5ff7e1ef43dcd7f07a348285ece03a8196a19d9bd46e1c6a3d51963e61ed"
  license "MIT"
  head "https://github.com/saxena-aman/hoist.git", branch: "main"

  # Deliberately no `depends_on xcode:`. That would demand a full ~10 GB Xcode of
  # every user, and `make-app.sh` runs nothing but `swift build` and `lipo` — the
  # Command Line Tools Homebrew already requires are enough. Building each slice
  # separately is precisely what avoids `--arch arm64 --arch x86_64`, which is the
  # one step that would have needed xcbuild.
  depends_on macos: :ventura

  def install
    # No `.git` in a release tarball, so the script cannot work the version out for
    # itself and would stamp the bundle 0.0.0.
    system({ "HOIST_VERSION" => version.to_s }, "./Scripts/make-app.sh")
    prefix.install ".build/bundle/Hoist.app"
    bin.write_exec_script prefix/"Hoist.app/Contents/MacOS/Hoist"
  end

  def caveats
    <<~EOS
      Put Hoist in your Applications folder:
        ln -sfn #{opt_prefix}/Hoist.app /Applications/Hoist.app

      Then open it:
        open -a Hoist

      It drives your existing ssh, so your keys, ~/.ssh/config, agent and
      known_hosts all work as they already do.
    EOS
  end

  test do
    assert_predicate prefix/"Hoist.app/Contents/MacOS/Hoist", :executable?
    # Both slices must be present; an arm64-only build silently excludes Intel Macs.
    archs = shell_output("lipo -archs #{prefix}/Hoist.app/Contents/MacOS/Hoist")
    assert_match "arm64", archs
    assert_match "x86_64", archs
  end
end
