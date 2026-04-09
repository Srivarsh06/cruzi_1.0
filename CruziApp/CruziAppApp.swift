//
//  CruziAppApp.swift
//  CruziApp
//

import SwiftUI

@main
struct CruziAppApp: App {
    @StateObject private var authVM = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authVM)
                .preferredColorScheme(.dark)
        }
    }
}
