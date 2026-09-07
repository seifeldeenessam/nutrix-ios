//
//  NutrixApp.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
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
