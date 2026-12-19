//
//  MemoDetailView.swift
//  Cubby
//

import SwiftUI

struct MemoDetailView: View {
    @EnvironmentObject var state: AppState
    let memo: Memo

    @State private var comments: [Memo] = []
    @State private var loadingComments = true
    @State private var newComment = ""
    @State private var posting = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                MemoRow(memo: memo)

                if let reactions = memo.reactions, !reactions.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(groupedReactions, id: \.emoji) { item in
                                Pill(text: "\(item.emoji) \(item.count)")
                            }
                        }
                    }
                }

                Text("Comments")
                    .font(.headline)
                    .foregroundStyle(Theme.ink)

                if loadingComments {
                    ProgressView()
                        .tint(Theme.accent)
                        .frame(maxWidth: .infinity)
                } else if comments.isEmpty {
                    Text("No comments yet.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.inkSecondary)
                } else {
                    ForEach(comments) { c in
                        HStack(alignment: .top, spacing: 10) {
                            Avatar(handle: c.creatorHandle, size: 28)
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(c.creatorHandle)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(Theme.ink)
                                    Spacer()
                                    Text(Theme.relative(c.createTime))
                                        .font(.caption2)
                                        .foregroundStyle(Theme.inkFaint)
                                }
                                Text(Theme.markdown(c.content))
                                    .font(.subheadline)
                                    .foregroundStyle(Theme.ink)
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(Theme.line, lineWidth: 1)
                        )
                    }
                }
            }
            .padding(16)
        }
        .background(Theme.canvas.ignoresSafeArea())
        .navigationTitle("Memo")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.canvas, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
        .safeAreaInset(edge: .bottom) { composer }
        .task { await loadComments() }
    }

    private var composer: some View {
        HStack(spacing: 10) {
            TextField("Add a comment…", text: $newComment, axis: .vertical)
                .lineLimit(1...4)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Theme.well, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            Button {
                Task { await postComment() }
            } label: {
                Image(systemName: "arrow.up")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(Theme.accent, in: Circle())
            }
            .disabled(newComment.trimmingCharacters(in: .whitespaces).isEmpty || posting)
            .opacity(newComment.trimmingCharacters(in: .whitespaces).isEmpty || posting ? 0.4 : 1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private struct GroupedReaction { var emoji: String; var count: Int }

    private var groupedReactions: [GroupedReaction] {
        let types = (memo.reactions ?? []).compactMap { $0.reactionType }
        let counts = Dictionary(grouping: types, by: { $0 }).mapValues(\.count)
        return counts.map { GroupedReaction(emoji: $0.key, count: $0.value) }
            .sorted { $0.count > $1.count }
    }

    private func loadComments() async {
        guard let client = state.client else { return }
        loadingComments = true
        defer { loadingComments = false }
        comments = (try? await client.listComments(uid: memo.uid)) ?? []
    }

    private func postComment() async {
        guard let client = state.client else { return }
        posting = true
        defer { posting = false }
        let body = newComment
        do {
            let created = try await client.addComment(uid: memo.uid, content: body, visibility: memo.vis)
            comments.append(created)
            newComment = ""
        } catch {
            state.errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
        }
    }
}
