cask "fourdv-player" do
  version "0.1.2"
  sha256 "61f14794b4162189ec15cca24af48c604fc45a07eb929e141e2c750374a7ff70"

  url "https://github.com/danieljprice/4dv/releases/download/v#{version}/FourDVPlayer.zip"
  name "4DV Player"
  desc "Player and Finder Quick Look for 4DV parametric video"
  homepage "https://github.com/danieljprice/4dv"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "FourDVPlayer.app"

  # An ad-hoc signature plus the download quarantine flag makes macOS
  # report the app as damaged. Then register the .4dv file type and the
  # Quick Look preview and thumbnail extensions, so they work before the
  # app is first launched.
  postflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{appdir}}/FourDVPlayer.app"],
        must_succeed: false
    run "/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister",
        args:         ["-f", "{{appdir}}/FourDVPlayer.app"],
        must_succeed: false
    run "/usr/bin/pluginkit",
        args:         ["-a", "{{appdir}}/FourDVPlayer.app/Contents/PlugIns/FourDVPreview.appex"],
        must_succeed: false
    run "/usr/bin/pluginkit",
        args:         ["-a", "{{appdir}}/FourDVPlayer.app/Contents/PlugIns/FourDVThumbnail.appex"],
        must_succeed: false
    run "/usr/bin/qlmanage", args: ["-r"], must_succeed: false
    run "/usr/bin/qlmanage", args: ["-r", "cache"], must_succeed: false
  end

  # Drop the Quick Look extensions from PlugInKit before the app is removed,
  # so System Settings → Login Items & Extensions → Quick Look clears.
  uninstall_preflight_steps do
    terminate_process "FourDVPlayer", must_succeed: false
    terminate_process "FourDVPreview", must_succeed: false
    terminate_process "FourDVThumbnail", must_succeed: false
    run "/usr/bin/pluginkit",
        args:         ["-r", "{{appdir}}/FourDVPlayer.app/Contents/PlugIns/FourDVPreview.appex"],
        must_succeed: false
    run "/usr/bin/pluginkit",
        args:         ["-r", "{{appdir}}/FourDVPlayer.app/Contents/PlugIns/FourDVThumbnail.appex"],
        must_succeed: false
    run "/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister",
        args:         ["-u", "{{appdir}}/FourDVPlayer.app"],
        must_succeed: false
  end

  uninstall_postflight_steps do
    run "/usr/bin/qlmanage", args: ["-r"], must_succeed: false
    run "/usr/bin/qlmanage", args: ["-r", "cache"], must_succeed: false
  end

  zap trash: [
    "~/Library/Containers/org.open4dv.player.preview",
    "~/Library/Containers/org.open4dv.player.thumbnail",
  ]

  caveats <<~EOS
    Double-click a .4dv file to play it, or press space on one in Finder
    for a Quick Look preview.
  EOS
end
