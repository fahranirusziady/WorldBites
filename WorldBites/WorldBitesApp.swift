//
//  WorldBitesApp.swift
//  WorldBites
//
//

import SwiftUI

@main
struct WorldBitesApp: App {
    @State private var dataManager = DataManager()

    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Home", systemImage: "house") {
                    HomeView()
                }
                Tab("Map", systemImage: "map") {
                    FoodMapView()
                }
                Tab("Favorites", systemImage: "heart") {
                    FavoritesView()
                }
            }
            .environment(dataManager)
        }
    }
}
