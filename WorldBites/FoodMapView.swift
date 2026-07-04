    //
    //  FoodMapView.swift
    //  WorldBites
    //

    import MapKit
    import SwiftUI

    struct FoodMapView: View {
        @Environment(DataManager.self) var dataManager
        
        var body: some View {
            NavigationStack {
                Map {
                    ForEach(dataManager.food, id: \.self) {
                        item in
                        Marker(item.name, coordinate: item.coordinate)
                    }
                }
                .navigationTitle("Map")
            }
        }
    }

    #Preview {
        FoodMapView()
            .environment(DataManager())
    }
