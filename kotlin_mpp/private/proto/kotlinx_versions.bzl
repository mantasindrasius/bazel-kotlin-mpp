"""Libraries of kotlinx that more than one generator needs. One version of each, so that a program does not get two."""

load("//kotlin_mpp/private:library_repository.bzl", "published_library")

def kotlinx_repositories():
    published_library(
        name = "kotlin_mpp_atomicfu",
        artifact = "org.jetbrains.kotlinx:atomicfu:0.32.1",
        sha256 = {
            "ios_arm64": "44411dbb0e4a3efdd4cc2d74db7ef18477f65fdba0d4b7956e1658546fcd947d",
            "ios_arm64:cinterop-interop": "3b82332d088c938714510256d812bec5c7e3406475aec80cea32c91089dd137f",
            "ios_simulator_arm64": "10100e1e68f25dd209fa089bbc9344c3aa8430e87122f1dd9c8b85e1cc46c7f2",
            "ios_simulator_arm64:cinterop-interop": "c6ba3b588ffae909ac021105ba87dfde5a80de19e2679413f36f05b87e7fa8e2",
            "js": "2c80e14dbc3db08c28c0983c289def85c41756107971746f1c144924218a8476",
            "jvm": "ed751540ac22c78abf14d1aeb5ab1866f4f2809e6ee635f5dcf0fecbcd226c62",
            "linux_arm64": "6a1eb2a3c7b8d17df3f67a269a0aba6543e39dd51d86f424d106d10997513a34",
            "linux_arm64:cinterop-interop": "f81d84b11a9d54c56982ff75c5cd396ef6462717a0d4f327a254c2a0f9d2376a",
            "linux_x64": "631adf176c0959758a190d43aa02b8e6481e8377a88f189715c512aac697ca18",
            "linux_x64:cinterop-interop": "2308bbe2c11e97548fdd85d810b9b48e6c871d1acf192144226697f2614c20d4",
            "macos_arm64": "368865987bfa5da765e40b15b4df60fd12f257688ed65a96ca71ebf2cf1a5261",
            "macos_arm64:cinterop-interop": "165c584c77f7c716cdc5a083093ef235c9bacfeabad6ed32ca9f7b928acbe292",
            "mingw_x64": "347bdccaf9d5635ef4cb0dab12ea32704bf32f5614a6d550fc7e847969abbd07",
            "mingw_x64:cinterop-interop": "6a3e2279711ba548fea53a7c04ea2242b1f4228e87b3050435965963a4fb0df8",
        },
    )
    published_library(
        name = "kotlin_mpp_coroutines_core",
        artifact = "org.jetbrains.kotlinx:kotlinx-coroutines-core:1.11.0",
        sha256 = {
            "ios_arm64": "9d071a8f57b5bf31487bac7568ec4fd852fc2fd4c2416876df4df3ebb0129ed4",
            "ios_simulator_arm64": "3200d59215e7f4c6ffccc32d30d05e5425d80144a8a7bafb70f99d86b9402379",
            "js": "bc7fb914a83606b79a798070fe22495fd5a2795620a73e2a31cee0b0b82695bb",
            "jvm": "d1d75aa01dffbb4d1c520e67e4c4e7f5f6174718e7cb4632412503f2f0e604fa",
            "linux_arm64": "8672f07a82877c8a5f8134fd3dd424ef41d4d868f90d63624a9f245c88dc41a2",
            "linux_x64": "730dfd3def8b19ec7f03b77c6f227fd205c19b638c7988b9cba9292dda830784",
            "macos_arm64": "782a837c8593af70135378fb90b999cf0cb9880dc746619f64d6c5c224d014d0",
            "mingw_x64": "371cff91d0dd0cd2dccacaa53468554276b85f64fad1c0f607ef2d7af55548dd",
        },
        deps = ["@kotlin_mpp_atomicfu"],
    )
