//
//  SettingsView.swift
//  Cubby
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var state: AppState
    @State private var confirmLogout = false

    var body: some View {
        List {
            Section {
                LabeledContent("Host", value: state.account?.host ?? "—")
                LabeledContent("Memos", value: "\(state.memos.count) loaded")
            } header: {
                Text("Server")
            }
            .listRowBackground(Theme.surface)

            Section {
                Button(role: .destructive) {
                    confirmLogout = true
                } label: {
                    Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                }
            }
            .listRowBackground(Theme.surface)

            Section {
                HStack(alignment: .top, spacing: 12) {
                    Text(Theme.cubby)
                        .font(.title2)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Cubby")
                            .font(.headline)
                            .foregroundStyle(Theme.ink)
                        Text("An unofficial client for Memos.")
                            .font(.caption)
                            .foregroundStyle(Theme.inkSecondary)
                    }
                }
                .padding(.vertical, 4)
            }
            .listRowBackground(Theme.surface)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.canvas.ignoresSafeArea())
        .navigationTitle("Server")
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackground(Theme.canvas, for: .navigationBar)
        .confirmationDialog("Sign out of this server?",
                            isPresented: $confirmLogout,
                            titleVisibility: .visible) {
            Button("Sign out", role: .destructive) { state.logOut() }
            Button("Cancel", role: .cancel) { }
        }
    }
}
