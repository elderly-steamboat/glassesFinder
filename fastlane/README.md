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

### ios signing

```sh
[bundle exec] fastlane ios signing
```

Signing from match: temporary keychain, then the distribution certificate and both profiles

### ios cleanup_signing

```sh
[bundle exec] fastlane ios cleanup_signing
```

Delete the temporary keychain from signing and make the login keychain the default again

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

### ios add_device

```sh
[bundle exec] fastlane ios add_device
```

Admin: register a test device and regenerate the ad hoc profile (pushed to the certs repo)

### ios refresh_profiles

```sh
[bundle exec] fastlane ios refresh_profiles
```

Admin: regenerate App Store and ad hoc profiles, e.g. after enabling a capability on the App ID

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
