//
//  FavoritesView.swift
//  WorldBites
//
//

import SwiftUI

struct FavoritesView: View {
    @Environment(DataManager.self) var dataManager
    
    var favoriteFood: [FoodItem]{
        dataManager.food.filter{item in
            dataManager.isFavorite(item)}
    }
    
    var body: some View {
        NavigationStack{
            Group {
                if favoriteFood.isEmpty{
                    ContentUnavailableView ("No Favorites", systemImage: "heart.slash", description: Text("Favorite foods will go here"))
                } else {
                    List(favoriteFood, id: \.self) { item in
                        NavigationLink(value: item) {
                            Text(item.name)
                        }
                        .swipeActions {
                            Button {
                                dataManager.toggleFavorite(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    
                    }
                    .navigationDestination(for: FoodItem.self) {
                        item in
                        FoodDetailView(item: item, isFavoriteEnabled: false)

                    }
                    
                }
            }
            .navigationTitle(Text("Favorites"))
        }
    }
}

#Preview {
    FavoritesView()
        .environment(DataManager())
}
