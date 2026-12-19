//
//  MemoRow.swift
//  Cubby
//

import SwiftUI

struct MemoRow: View {
    @EnvironmentObject var state: AppState
    let memo: Memo
    var showsCard: Bool = true

    private var serverURL: URL? { state.account?.url }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 10) {
                Avatar(handle: memo.creatorHandle)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(memo.creatorHandle)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                        if memo.isPinned {
                            Image(systemName: "pin.fill")
                                .font(.caption2)
                                .foregroundStyle(.orange)
                        }
                    }
                    HStack(spacing: 6) {
                        Image(systemName: memo.vis.icon)
                        Text(Theme.relative(memo.createTime))
                    }
                    .font(.caption)
                    .foregroundStyle(Theme.inkFaint)
                }
                Spacer(minLength: 0)
            }

            Text(Theme.markdown(memo.content))
                .font(.body)
                .foregroundStyle(Theme.ink)
                .textSelection(.enabled)

            if let images = memo.attachments?.filter(\.isImage), !images.isEmpty {
                attachmentGrid(images)
            }

            if let tags = memo.tags, !tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(tags, id: \.self) { Pill(text: "#\($0)") }
                    }
                }
            }

            HStack(spacing: 18) {
                actionButton("bubble.left", label: reactionSummary)
                Button { Task { await state.react(memo) } } label: {
                    Label("React", systemImage: "hand.thumbsup")
                }
                Button { Task { await state.togglePin(memo) } } label: {
                    Label(memo.isPinned ? "Unpin" : "Pin",
                          systemImage: memo.isPinned ? "pin.slash" : "pin")
                }
                Spacer()
            }
            .buttonStyle(.borderless)
            .font(.caption.weight(.semibold))
            .foregroundStyle(Theme.icon)
            .labelStyle(.iconOnly)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(OptionalCard(enabled: showsCard))
    }

    private var reactionSummary: String {
        let count = memo.reactions?.count ?? 0
        return count > 0 ? "\(count)" : ""
    }

    private func actionButton(_ system: String, label: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: system)
            if !label.isEmpty { Text(label) }
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func attachmentGrid(_ images: [Attachment]) -> some View {
        let columns = [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)]
        LazyVGrid(columns: images.count == 1 ? [GridItem(.flexible())] : columns, spacing: 6) {
            ForEach(images) { att in
                if let server = serverURL, let url = att.url(server: server) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image.resizable().scaledToFill()
                        case .failure:
                            Theme.well
                                .overlay(Image(systemName: "photo").foregroundStyle(Theme.inkFaint))
                        default:
                            Theme.well
                                .overlay(ProgressView())
                        }
                    }
                    .frame(height: images.count == 1 ? 200 : 130)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
    }
}

private struct OptionalCard: ViewModifier {
    let enabled: Bool

    func body(content: Content) -> some View {
        if enabled {
            content.cubbyCard()
        } else {
            content
        }
    }
}
