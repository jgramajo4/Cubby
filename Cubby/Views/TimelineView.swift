//
//  TimelineView.swift
//  Cubby
//

import SwiftUI

struct TimelineView: View {
    @EnvironmentObject var state: AppState
    @State private var showCompose = false

    var body: some View {
        Group {
            if state.isLoading && state.memos.isEmpty {
                ProgressView("Loading your timeline…")
                    .tint(Theme.accent)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if state.memos.isEmpty, let error = state.errorMessage {
                errorState(error)
            } else if state.memos.isEmpty {
                emptyState
            } else {
                List {
                    ForEach(state.memos) { memo in
                        NavigationLink(value: memo) {
                            MemoRow(memo: memo)
                        }
                        .buttonStyle(.plain)
                        .navigationLinkIndicatorVisibility(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .task { await state.loadMoreIfNeeded(current: memo) }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                Task { await state.delete(memo) }
                            } label: { Label("Delete", systemImage: "trash") }

                            Button {
                                Task { await state.togglePin(memo) }
                            } label: {
                                Label(memo.isPinned ? "Unpin" : "Pin", systemImage: "pin")
                            }
                            .tint(.orange)
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .navigationDestination(for: Memo.self) { MemoDetailView(memo: $0) }
            }
        }
        .background(Theme.canvas.ignoresSafeArea())
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackground(Theme.canvas, for: .navigationBar)
        .refreshable { await state.refresh() }
        .task { await state.loadInitialIfNeeded() }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack {
                Spacer()
                Button {
                    showCompose = true
                } label: {
                    Label("MEMO!", systemImage: "square.and.pencil")
                }
                .buttonStyle(MemoButtonStyle())
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 10)
            .background(Theme.canvas.opacity(0.94))
        }
        .sheet(isPresented: $showCompose) {
            ComposeView()
        }
    }

    private func errorState(_ message: String) -> some View {
        VStack(spacing: 14) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 36))
                .foregroundStyle(Theme.inkFaint)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Theme.inkSecondary)
                .multilineTextAlignment(.center)
            Button {
                Task { await state.refresh() }
            } label: {
                Label("Retry", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.bordered)
            .tint(Theme.accent)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Text(Theme.cubby).font(.system(size: 44))
            Text("No memos yet")
                .font(.headline)
                .foregroundStyle(Theme.ink)
            Text("Tap **MEMO!** to capture your first thought.")
                .font(.subheadline)
                .foregroundStyle(Theme.inkSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
