//
//  CustomCarouselApp.swift
//  CustomCarousel
//
//  Created by Suresh Kumar on 30/07/25.
//

import SwiftUI

@main
struct CustomCarouselApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
