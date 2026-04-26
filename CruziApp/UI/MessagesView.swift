// MARK: - MessagesView.swift
// Messages list + chat (dark theme).

import SwiftUI

struct MessagesView: View {
    @EnvironmentObject private var messagesVM: MessagesViewModel
    @State private var showingChat: Conversation? = nil
    @State private var didAppear = false

    var body: some View {
        NavigationStack {
            ZStack {
                CruziTheme.background.ignoresSafeArea()

                if messagesVM.conversations.isEmpty {
                    EmptyMessagesView()
                } else {
                    List {
                        ForEach(messagesVM.conversations.sorted(by: { $0.lastUpdated > $1.lastUpdated })) { conv in
                            ConversationRowView(conversation: conv)
                                .onTapGesture {
                                    messagesVM.markAsRead(conversationId: conv.id)
                                    showingChat = conv
                                }
                                .opacity(didAppear ? 1 : 0)
                                .offset(y: didAppear ? 0 : 10)
                                .animation(.spring(response: 0.42, dampingFraction: 0.85).delay(0.03), value: didAppear)
                                .listRowSeparator(.hidden)
                                .listRowBackground(CruziTheme.background)
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Messages")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbarColorScheme(.dark, for: .navigationBar)
            .navigationDestination(item: $showingChat) { conv in
                ChatView(conversation: conv)
                    .environmentObject(messagesVM)
            }
            .onAppear { didAppear = true }
        }
    }
}

// MARK: - CONVERSATION ROW
private struct ConversationRowView: View {
    var conversation: Conversation

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(CruziTheme.accentSoft)
                    .frame(width: 52, height: 52)
                CruziNeonSideCarView(width: 44, height: 30, showGlow: false, accent: CruziTheme.neonGreen)

                Circle()
                    .fill(Color.green)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().stroke(CruziTheme.cardBackground, lineWidth: 2))
                    .offset(x: 18, y: 18)
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(conversation.participant.name)
                        .font(.system(size: 15, weight: conversation.unreadCount > 0 ? .bold : .semibold))
                        .foregroundColor(CruziTheme.textPrimary)
                    Spacer()
                    Text(conversation.lastUpdated.chatTimeString)
                        .font(.system(size: 12))
                        .foregroundColor(CruziTheme.textSecondary)
                }
                HStack {
                    Text(conversation.lastMessage?.text ?? "")
                        .font(.system(size: 13, weight: conversation.unreadCount > 0 ? .medium : .regular))
                        .foregroundColor(conversation.unreadCount > 0 ? CruziTheme.textPrimary : CruziTheme.textSecondary)
                        .lineLimit(1)
                    Spacer()

                    if conversation.unreadCount > 0 {
                        Text("\(conversation.unreadCount)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.black)
                            .frame(width: 20, height: 20)
                            .background(CruziTheme.neonGreen)
                            .clipShape(Circle())
                    }
                }
            }
        }
        .padding(14)
        .crCardStyle(corner: 16)
    }
}

private struct EmptyMessagesView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "message.fill")
                .font(.system(size: 48))
                .foregroundColor(CruziTheme.neonGreen.opacity(0.45))
            Text("No messages yet")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(CruziTheme.textPrimary)
            Text("Book a ride to start chatting\nwith your driver.")
                .font(.system(size: 14))
                .foregroundColor(CruziTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: - CHAT VIEW
struct ChatView: View {
    var conversation: Conversation
    @EnvironmentObject private var messagesVM: MessagesViewModel
    @FocusState private var inputFocused: Bool

    var body: some View {
        ZStack {
            CruziTheme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                ChatHeaderBar(driver: conversation.participant)

                Divider()
                    .background(CruziTheme.border)

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            Text("Today")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(CruziTheme.textSecondary)
                                .padding(.vertical, 8)

                            let messages = messagesVM.conversations.first(where: { $0.id == conversation.id })?.messages ?? conversation.messages

                            ForEach(messages) { message in
                                ChatBubbleView(message: message)
                                    .padding(.horizontal, 14)
                                    .id(message.id)
                            }
                        }
                        .padding(.vertical, 12)
                    }
                    .onAppear {
                        scrollToBottom(proxy: proxy, messages: conversation.messages)
                    }
                    .onChange(of: messagesVM.conversations) {
                        let msgs = messagesVM.conversations.first(where: { $0.id == conversation.id })?.messages ?? []
                        scrollToBottom(proxy: proxy, messages: msgs)
                    }
                }

                Divider()
                    .background(CruziTheme.border)

                MessageInputBar(
                    text: $messagesVM.newMessageText,
                    isFocused: $inputFocused,
                    onSend: { messagesVM.sendMessage(to: conversation.id) }
                )
            }
        }
        #if os(iOS)
        .navigationBarHidden(true)
        #endif
    }

    private func scrollToBottom(proxy: ScrollViewProxy, messages: [Message]) {
        if let last = messages.last {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
            }
        }
    }
}

private struct ChatHeaderBar: View {
    var driver: Driver
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack(spacing: 12) {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(CruziTheme.textPrimary)
            }

            ZStack {
                Circle()
                    .fill(CruziTheme.accentSoft)
                    .frame(width: 38, height: 38)
                CruziNeonSideCarView(width: 32, height: 22, showGlow: false, accent: CruziTheme.neonGreen)
            }

            VStack(alignment: .leading, spacing: 1) {
                Text(driver.name)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(CruziTheme.textPrimary)
                Text(driver.vehicleModel)
                    .font(.system(size: 11))
                    .foregroundColor(CruziTheme.textSecondary)
            }

            Spacer()

            HStack(spacing: 3) {
                Image(systemName: "star.fill")
                    .font(.system(size: 11))
                    .foregroundColor(CruziTheme.warningYellow)
                Text(String(format: "%.1f", driver.rating))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(CruziTheme.textPrimary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(CruziTheme.cardBackground)
    }
}

private struct MessageInputBar: View {
    @Binding var text: String
    var isFocused: FocusState<Bool>.Binding
    var onSend: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            TextField("Message...", text: $text, axis: .vertical)
                .font(.system(size: 15))
                .foregroundColor(CruziTheme.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(CruziTheme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .focused(isFocused)
                .lineLimit(1...4)

            Button(action: onSend) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 34))
                    .foregroundColor(text.trimmingCharacters(in: .whitespaces).isEmpty
                                     ? CruziTheme.textSecondary.opacity(0.4)
                                     : CruziTheme.neonGreen)
            }
            .disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(CruziTheme.cardBackground)
    }
}

#Preview("Messages List") {
    MessagesView()
        .environmentObject(MessagesViewModel())
}

#Preview("Chat View") {
    NavigationStack {
        ChatView(conversation: MockData.conversations[0])
            .environmentObject(MessagesViewModel())
    }
}
