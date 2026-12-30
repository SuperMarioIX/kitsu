// swift-tools-version: 6.4
import PackageDescription
let package = Package(name: "Kitsu",
  products: [.library(name:"Kitsu",type:.dynamic,targets:["Game"])],
  targets: [
    .target(name:"KitsuNative",path:"Host",publicHeadersPath:"include",
      linkerSettings:[.linkedLibrary("GLESv3"),.linkedLibrary("log"),.linkedLibrary("jnigraphics")]),
    .target(name:"Game",dependencies:["KitsuNative"],path:"Game",swiftSettings:[.define("KITSU_TOUCH")])
  ],swiftLanguageModes:[.v5],cxxLanguageStandard:.cxx17)
