//
//  Segmented.swift
//  Nutrix
//
//  Ports apps/mobile/src/components/ui/segmented.tsx.
//

import SwiftUI

struct SegmentedOption: Identifiable {
    var label: String
    var value: String
    var id: String { value }
}

struct Segmented: View {
    var options: [SegmentedOption]
    @Binding var value: String

    var body: some View {
        Picker("", selection: $value) {
            ForEach(options) { opt in
                Text(opt.label).tag(opt.value)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
    }
}
