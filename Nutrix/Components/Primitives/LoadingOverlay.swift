//
//  LoadingOverlay.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Colors.background.ignoresSafeArea()
            ProgressView()
        }
    }
}
