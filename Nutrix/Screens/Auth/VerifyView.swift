//
//  VerifyView.swift
//  Nutrix
//
//  Ports apps/mobile/src/app/(auth)/verify.tsx. Any 6-digit code is accepted
//  (mock mode). The 60-second resend countdown matches the RN source exactly.
//

import SwiftUI

struct VerifyView: View {
    @Binding var path: [AuthRoute]
    @Environment(AuthStore.self) private var auth

    let verificationId: String
    let email: String
    let name: String?

    @State private var code = ""
    @State private var loading = false
    @State private var submitting = false
    @State private var error: String?
    @State private var resendSeconds = 60
    @State private var currentVerificationId: String
    @State private var resendTimer: Timer?

    init(path: Binding<[AuthRoute]>, verificationId: String, email: String, name: String?) {
        _path = path
        self.verificationId = verificationId
        self.email = email
        self.name = name
        _currentVerificationId = State(initialValue: verificationId)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            NxButton(variant: .ghost, size: .iconMd, startIcon: "arrow.left") {
                path.removeLast()
            }

            VStack(alignment: .leading, spacing: 8) {
                NxText("CHECK YOUR INBOX", variant: .overline, color: .subtle)
                NxText("Enter the\n6-digit code", variant: .h1)
                NxText("Sent to \(email)", variant: .bodySm, color: .muted)
            }
            .padding(.bottom, 16)

            VStack(spacing: 24) {
                PasscodeField(value: $code, error: error, onComplete: handleSubmit)

                NxButton(
                    variant: .text,
                    size: .sm,
                    label: resendSeconds > 0 ? "Resend in \(resendSeconds)s" : "Resend code",
                    loading: loading,
                    disabled: resendSeconds > 0
                ) { handleResend() }
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Colors.background.ignoresSafeArea())
        .navigationBarBackButtonHidden()
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { startCountdown() }
        .onDisappear { resendTimer?.invalidate() }
    }

    private func startCountdown() {
        resendTimer?.invalidate()
        resendTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if resendSeconds > 0 {
                resendSeconds -= 1
            } else {
                resendTimer?.invalidate()
            }
        }
    }

    private func handleSubmit(_ submittedCode: String) {
        guard !submitting else { return }
        submitting = true
        error = nil
        Task {
            do {
                let payload = VerifyPayload(
                    verificationId: currentVerificationId,
                    email: email,
                    name: name,
                    verificationCode: submittedCode
                )
                let session = try await AuthService().verify(payload)

                await MainActor.run {
                    auth.setSession(access: session.access, refresh: session.refresh)
                    auth.setUser(session.user)
                    // RootView will re-route automatically via AuthStore observation.
                    path = []
                }
            } catch {
                await MainActor.run {
                    submitting = false
                    self.error = error.localizedDescription
                    self.code = ""
                }
            }
        }
    }

    private func handleResend() {
        guard resendSeconds == 0 else { return }
        loading = true
        error = nil
        code = ""
        Task {
            do {
                let resp = try await AuthService().initiate(InitiatePayload(email: email))
                await MainActor.run {
                    currentVerificationId = resp.verificationId
                    resendSeconds = 60
                    startCountdown()
                }
            } catch {
                await MainActor.run { self.error = "Failed to resend code. Please try again." }
            }
            await MainActor.run { loading = false }
        }
    }
}
