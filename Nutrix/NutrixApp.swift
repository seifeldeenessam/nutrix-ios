//
//  NutrixApp.swift
//  Nutrix
//

import SwiftUI

@main
struct NutrixApp: App {
    @State private var auth = AuthStore.shared

    init() {
        Fonts.register()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(auth)
        }
    }
}
