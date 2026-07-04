//
//  ContentView.swift
//  WorldBites
//
//
import MapKit
import SwiftUI


struct FoodItem: Hashable, Codable {
    let name: String
    let description: String
    let rating: Int
    let latitude: Double
    let longitude: Double
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    var mapRegion: MKCoordinateRegion {
        MKCoordinateRegion(center: coordinate, span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05))
    }
    
}

struct HomeView: View {
    @Environment(DataManager.self) var dataManager
    @State var searchText = ""
    
    var filteredFood: [FoodItem] { //to store they type on filter
            if searchText.isEmpty {
            dataManager.food
        } else {
            dataManager.food.filter { item in
                item.name.localizedStandardContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            List(filteredFood, id: \.self) {item in
                NavigationLink(value: item){
                    VStack() {
                        Image(item.name)
                            .resizable()
                            .scaledToFit()
                            .clipShape(.rect(cornerRadius: 16))
                                        
                        Text(item.name)
                        }
                                    
                    }
                               
                }
                .navigationTitle("World Bites")
                .navigationDestination(for: FoodItem.self){
                item in
                    FoodDetailView(item: item, isFavoriteEnabled: true)
            }
            .searchable(text: $searchText) //read and write the data
        }
    }
}

#Preview {
    HomeView()
        .environment(DataManager())
}
