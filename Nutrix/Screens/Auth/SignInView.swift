//
//  SignInView.swift
//  Nutrix
//
//  Ports apps/mobile/src/app/(auth)/sign-in.tsx.
//

import SwiftUI

struct SignInView: View {
    @Binding var path: [AuthRoute]

    @State private var email = ""
    @State private var loading = false
    @State private var error: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            NxButton(variant: .ghost, size: .iconMd, startIcon: "arrow.left") {
                path.removeLast()
            }

            VStack(alignment: .leading, spacing: 8) {
                NxText("WELCOME BACK", variant: .overline, color: .subtle)
                NxText("Sign in to your\naccount", variant: .h1)
                NxText("Pick up where you left off", variant: .bodySm, color: .muted)
            }
            .padding(.bottom, 16)

            NxTextField(text: $email, placeholder: "email@example.com",
                        state: error != nil ? .error : .default,
                        helperText: error,
                        keyboardType: .emailAddress,
                        textContentType: .emailAddress)

            Spacer()

            NxButton(label: "Continue", loading: loading, fullWidth: true, action: handleSend)
        }
        .padding(.horizontal, 16)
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
                    path.append(.verify(verificationId: resp.verificationId, email: email, name: nil))
                }
            } catch {
                await MainActor.run { self.error = error.localizedDescription }
            }
            await MainActor.run { loading = false }
        }
    }
}
