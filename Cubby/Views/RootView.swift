//
//  RootView.swift
//  Cubby
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        if state.account == nil {
            LoginView()
        } else {
            MainView()
        }
    }
}

struct MainView: View {
    var body: some View {
        TabView {
            NavigationStack {
                TimelineView()
            }
            .tabItem { Label("Home", systemImage: "house.fill") }

            NavigationStack {
                SettingsView()
            }
            .tabItem { Label("Server", systemImage: "server.rack") }
        }
        .tint(Theme.accent)
    }
}
