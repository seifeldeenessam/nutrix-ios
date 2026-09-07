//
//  NutrixApp.swift
//  Nutrix
//

import SwiftUI

@main
struct NutrixApp: App {
    @State private var auth = AuthStore.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(auth)
        }
    }
}
