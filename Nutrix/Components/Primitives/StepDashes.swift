//
//  StepDashes.swift
//  Nutrix
//
//  Created by Seif Essam on 04/09/2026.
//

import SwiftUI

struct StepDashes: View {
    var total: Int
    var current: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<total, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(i <= current ? Colors.text : Colors.grayLight)
                    .frame(width: 28, height: 3)
            }
        }
    }
}
