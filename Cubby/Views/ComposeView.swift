//
//  ComposeView.swift
//  Cubby
//

import SwiftUI

struct ComposeView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var text = ""
    @State private var visibility: Visibility = .priv
    @State private var isPosting = false
    @State private var error: String?
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 0) {
                TextEditor(text: $text)
                    .focused($focused)
                    .font(.body)
                    .foregroundStyle(Theme.ink)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .overlay(alignment: .topLeading) {
                        if text.isEmpty {
                            Text("What's on your mind? Markdown welcome.")
                                .foregroundStyle(Theme.inkFaint)
                                .padding(.horizontal, 21)
                                .padding(.vertical, 16)
                                .allowsHitTesting(false)
                        }
                    }

                HStack {
                    Menu {
                        Picker("Visibility", selection: $visibility) {
                            ForEach(Visibility.allCases) { v in
                                Label(v.label, systemImage: v.icon).tag(v)
                            }
                        }
                    } label: {
                        Pill(text: visibility.label, systemImage: visibility.icon)
                    }
                    Spacer()
                    Text("\(text.count)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(Theme.inkFaint)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                if let error {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                }
            }
            .background(Theme.canvas.ignoresSafeArea())
            .navigationTitle("New memo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.canvas, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task { await post() }
                    } label: {
                        if isPosting { ProgressView() } else { Text("MEMO!").fontWeight(.semibold) }
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isPosting)
                }
            }
            .onAppear { focused = true }
        }
    }

    private func post() async {
        isPosting = true
        error = nil
        defer { isPosting = false }
        do {
            try await state.compose(content: text, visibility: visibility)
            dismiss()
        } catch {
            self.error = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
