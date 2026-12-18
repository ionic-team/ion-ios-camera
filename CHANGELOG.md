## [2.0.2](https://github.com/ionic-team/ion-ios-camera/compare/2.0.1...2.0.2) (2026-12-18)


### Bug Fixes

* apply targetWidth, targetHeight and quality when choosing pictures from the gallery ([#16](https://github.com/ionic-team/ion-ios-camera/issues/16)) ([27a3a89](https://github.com/ionic-team/ion-ios-camera/commit/27a3a8902ed31b74fc2c0b7cf9f0e1363e480169)), closes [ionic-team/capacitor-camera#48](https://github.com/ionic-team/capacitor-camera/issues/48)

## [2.0.1](https://github.com/ionic-team/ion-ios-camera/compare/2.0.0...2.0.1) (2026-12-04)


### Bug Fixes

* keep crop when the device rotates in the image editor ([#27](https://github.com/ionic-team/ion-ios-camera/issues/27)) ([9c46fce](https://github.com/ionic-team/ion-ios-camera/commit/9c46fcecef7f7e05a4b3ad97a805624526054739))
* resolve flaky editor-cancel tests racing against async gallery/picker success ([#25](https://github.com/ionic-team/ion-ios-camera/issues/25)) ([3a37244](https://github.com/ionic-team/ion-ios-camera/commit/3a372448e6e0d03d22ecf808419e2c8c71925468))
* resolve legacy_swiftui_aspect_ratio SwiftLint violation ([#24](https://github.com/ionic-team/ion-ios-camera/issues/24)) ([3968f7e](https://github.com/ionic-team/ion-ios-camera/commit/3968f7ebb71f38efa0e9c68ff3fdc331d714deb0))

# [2.0.0](https://github.com/ionic-team/ion-ios-camera/compare/1.0.5...2.0.0) (2026-08-28)


### Features

* bump minimum deployment target to iOS 15 ([#19](https://github.com/ionic-team/ion-ios-camera/issues/19)) ([16ade64](https://github.com/ionic-team/ion-ios-camera/commit/16ade64095d1e0349defabde879566329e549c85))


### BREAKING CHANGES

* the minimum supported iOS version is now 15.0. Apps
with a deployment target of iOS 14 can no longer consume this library.

## [1.0.5](https://github.com/ionic-team/ion-ios-camera/compare/1.0.4...1.0.5) (2026-07-30)


### Bug Fixes

* adopt scene-aware UIWindow lookup for UIScene lifecycle ([#18](https://github.com/ionic-team/ion-ios-camera/issues/18)) ([05128d6](https://github.com/ionic-team/ion-ios-camera/commit/05128d65c775aa56a5f2002f603b76cd82ad4362))

## [1.0.4](https://github.com/ionic-team/ion-ios-camera/compare/1.0.3...1.0.4) (2026-04-23)


### Bug Fixes

* **ios:** apply presentationStyle in chooseFromGallery ([#15](https://github.com/ionic-team/ion-ios-camera/issues/15)) ([05241b8](https://github.com/ionic-team/ion-ios-camera/commit/05241b8235556b535bf6349277a66408ce3bf403))

## [1.0.3](https://github.com/ionic-team/ion-ios-camera/compare/1.0.2...1.0.3) (2026-04-21)


### Bug Fixes

* build IONCameraLib as a dynamic framework to prevent SwiftUICore crash on iOS 15/16 ([123ba38](https://github.com/ionic-team/ion-ios-camera/commit/123ba380ba06720bb9885c5706f225c6602cf4bf))

## [1.0.2](https://github.com/ionic-team/ion-ios-camera/compare/1.0.1...1.0.2) (2026-04-20)


### Bug Fixes

* **spm:** revert IONCameraLibShim — unsafeFlags are blocked in remote SPM dependencies ([f1b24e5](https://github.com/ionic-team/ion-ios-camera/commit/f1b24e53cc46ca44dbb0c5eb9114cfe25c470021))

## [1.0.1](https://github.com/ionic-team/ion-ios-camera/compare/1.0.0...1.0.1) (2026-04-20)


### Bug Fixes

* **ci:** remove npm cache from release workflow ([666219e](https://github.com/ionic-team/ion-ios-camera/commit/666219e169c3b2dab8773c20216b1de0986b66aa))
* weak-link SwiftUICore to restore iOS 15/16 compatibility ([#14](https://github.com/ionic-team/ion-ios-camera/issues/14)) ([dab3312](https://github.com/ionic-team/ion-ios-camera/commit/dab3312832dd4ce95b77fd6ed4ff2c013a7a84a1))

## 1.0.0 (2026-04-10)


### Features
- Add complete implementation, including `takePhoto`, `recordVideo`, `cleanTemporaryFiles`, `editPhoto`, `chooseFromGallery` and `playVideo`.
- Create repository.
