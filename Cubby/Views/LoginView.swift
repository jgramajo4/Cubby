//
//  LoginView.swift
//  Cubby
//

import SwiftUI
import UIKit

struct LoginView: View {
    @EnvironmentObject var state: AppState
    @State private var server = ""
    @State private var token = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    VStack(spacing: 10) {
                        Text(Theme.cubby).font(.system(size: 52))
                        Text("Cubby")
                            .font(.largeTitle.weight(.bold))
                            .foregroundStyle(Theme.ink)
                        Text("A cozy little client for your Memos server.")
                            .font(.subheadline)
                            .foregroundStyle(Theme.inkSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 36)

                    VStack(alignment: .leading, spacing: 16) {
                        field(title: "Server URL",
                              placeholder: "memos.example.com",
                              text: $server,
                              keyboard: .URL)

                        field(title: "Access token",
                              placeholder: "eyJ… (from your account settings)",
                              text: $token,
                              secure: true)

                        Text("Create a token on your server: **Settings → My Account → Access Tokens**, then paste it here.")
                            .font(.caption)
                            .foregroundStyle(Theme.inkSecondary)
                            .fixedSize(horizontal: false, vertical: true)

                        if let error = state.errorMessage {
                            Text(error)
                                .font(.footnote)
                                .foregroundStyle(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        Button {
                            Task { await state.logIn(serverURL: server, token: token) }
                        } label: {
                            if state.isLoading {
                                ProgressView().tint(.white)
                            } else {
                                Text("Connect")
                            }
                        }
                        .buttonStyle(MemoButtonStyle(fillsWidth: true))
                        .disabled(server.isEmpty || token.isEmpty || state.isLoading)
                        .opacity(server.isEmpty || token.isEmpty ? 0.45 : 1)
                    }
                    .padding(18)
                    .cubbyCard()

                    Spacer(minLength: 20)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Theme.canvas.ignoresSafeArea())
        }
    }

    @ViewBuilder
    private func field(title: String,
                       placeholder: String,
                       text: Binding<String>,
                       keyboard: UIKeyboardType = .default,
                       secure: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.inkSecondary)
            Group {
                if secure {
                    SecureField(placeholder, text: text)
                } else {
                    TextField(placeholder, text: text)
                        .keyboardType(keyboard)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(Theme.well, in: RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous))
        }
    }
}
