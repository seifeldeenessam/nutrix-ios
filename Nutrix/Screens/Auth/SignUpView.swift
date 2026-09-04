//
//  SignUpView.swift
//  Nutrix
//
//  Ports apps/mobile/src/app/(auth)/sign-up.tsx.
//

import SwiftUI

struct SignUpView: View {
    @Binding var path: [AuthRoute]

    @State private var name = ""
    @State private var email = ""
    @State private var loading = false
    @State private var error: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            NxButton(variant: .ghost, size: .iconMd, startIcon: "arrow.left") {
                path.removeLast()
            }

            VStack(alignment: .leading, spacing: 8) {
                NxText("NEW ATHLETE", variant: .overline, color: .subtle)
                NxText("Create your\naccount", variant: .h1)
                NxText("We'll personalize your plan next", variant: .bodySm, color: .muted)
            }
            .padding(.bottom, 16)

            VStack(spacing: 16) {
                NxTextField(text: $name, placeholder: "John Doe",
                            state: error != nil ? .error : .default)
                NxTextField(text: $email, placeholder: "email@example.com",
                            state: error != nil ? .error : .default,
                            helperText: error,
                            keyboardType: .emailAddress,
                            textContentType: .emailAddress)
            }

            Spacer()

            NxButton(label: "Continue", loading: loading, fullWidth: true, action: handleSend)
        }
        .padding(.horizontal, 16)
        .padding(.top, 0)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Colors.background.ignoresSafeArea())
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
    }

    private func handleSend() {
        guard !loading else { return }
        loading = true
        error = nil
        Task {
            do {
                let resp = try await AuthService().initiate(InitiatePayload(email: email))
                await MainActor.run {
                    path.append(.verify(verificationId: resp.verificationId, email: email, name: name))
                }
            } catch {
                await MainActor.run { self.error = error.localizedDescription }
            }
            await MainActor.run { loading = false }
        }
    }
}
