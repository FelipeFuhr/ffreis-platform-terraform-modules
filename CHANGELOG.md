# Changelog

## [2.19.0](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/compare/v2.18.0...v2.19.0) (2026-12-21)


### Features

* **iam-policy-templates:** add shared per-project IAM policy template module ([#117](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/issues/117)) ([62816ea](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/commit/62816ea374fd482856d0148ac6e844dd4d9ada63))

## [2.18.0](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/compare/v2.17.1...v2.18.0) (2026-12-20)


### Features

* **budget:** add an optional enforcement action, so a budget can stop spend ([#113](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/issues/113)) ([58d8945](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/commit/58d8945ca41b2defb4986ba57db3241a554dbf29))
* **cloudfront-website:** add opt-in signed-URL private download ([#116](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/issues/116)) ([918fde5](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/commit/918fde54779cbb4591b2ae5d07dd36b67dd2fe37))
* **tagging:** allow paysim.ffreis.com in the domain allowlist ([#115](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/issues/115)) ([4413f72](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/commit/4413f7285ce0f88102e18acdd6c84909c879c6e9))

## [2.17.1](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/compare/v2.17.0...v2.17.1) (2026-11-09)


### Bug Fixes

* **api-gateway-http:** sanitize every character AWS rejects in a statement_id ([#111](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/issues/111)) ([55dfbc4](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/commit/55dfbc45801d71bdff37103e8d7e91fd28fd1b47))

## [2.17.0](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/compare/v2.16.0...v2.17.0) (2026-11-08)


### Features

* **s3-bucket:** let a caller own the bucket policy ([#109](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/issues/109)) ([c480900](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/commit/c48090093820e588ba9019cd265ed93d041cb69d))

## [2.16.0](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/compare/v2.15.1...v2.16.0) (2026-11-03)


### Features

* **cloudfront-viewer-request:** flat-mode skips language routing ([#107](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/issues/107)) ([f7056d0](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/commit/f7056d0f5a981a9b416a12183b8507fd56f7c76c))

## [2.15.1](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/compare/v2.15.0...v2.15.1) (2026-10-28)


### Bug Fixes

* **cloudfront-viewer-request:** carry the query string through every generated redirect ([#105](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/issues/105)) ([9eaa853](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/commit/9eaa853082ad0bbc903fe7c0a82e455a5e3584a4))
* **make:** move pin comments off the assignment line ([#102](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/issues/102)) ([b11a912](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/commit/b11a912a3b3bfff670264933d7f9e20a35b6bd4a))

## [2.15.0](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/compare/v2.14.0...v2.15.0) (2026-10-11)


### Features

* **tagging:** allow knowalchemy.com as a Domain cost tag ([#98](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/issues/98)) ([44173f2](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/commit/44173f22aa1236992a3827b0494b828929951aef))

## [2.14.0](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/compare/v2.13.0...v2.14.0) (2026-09-27)


### Features

* **tagging:** allow ondemoro.app as a Domain cost tag ([#95](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/issues/95)) ([81f3491](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/commit/81f3491439a24fbd8a429822fc4f69d1ef10820e))


### Bug Fixes

* **release:** advance the manifest past the already-existing v2.13.0 tag ([#96](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/issues/96)) ([42cf1a9](https://github.com/FelipeFuhr/ffreis-platform-terraform-modules/commit/42cf1a9aba741c216d9cbdac9950780549308d35))
