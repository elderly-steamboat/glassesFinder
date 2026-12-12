fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## iOS

### ios test

```sh
[bundle exec] fastlane ios test
```

PR gate: unit tests on the simulator, no signing, UI tests skipped

### ios unlock

```sh
[bundle exec] fastlane ios unlock
```

Unlock the login keychain so codesign works with nobody logged in

### ios build_release

```sh
[bundle exec] fastlane ios build_release
```

Archive once, then export the App Store and ad hoc .ipa files from that archive

### ios verify_release

```sh
[bundle exec] fastlane ios verify_release
```

Check signing, versions and the export compliance flag before anything is kept or uploaded

### ios upload_testflight

```sh
[bundle exec] fastlane ios upload_testflight
```

Upload the verified App Store .ipa to TestFlight (internal testers)

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
