//
//  DataManager.swift
//  WorldBites
//

import Foundation
@Observable
class DataManager {
    var food = [FoodItem]()
    var favoriteFood = [String]()
    
    init() {
        if let url = Bundle.main.url(forResource: "world-bites", withExtension: "json") {
            if let data = try? Data(contentsOf: url) {
                if let decodedFood = try? JSONDecoder().decode([FoodItem].self, from: data) {
                    food = decodedFood
                }
            }
        }
        favoriteFood = UserDefaults.standard.stringArray(forKey: "favoriteFood") ?? []
    }
    
    func isFavorite(_ item: FoodItem) -> Bool {
        favoriteFood.contains(item.name)
    }
    
    func toggleFavorite(_ item: FoodItem) {
        if isFavorite(item) {
            favoriteFood.removeAll { name in
                item.name == name
            }
        } else {
            favoriteFood.append(item.name)
        }
        
        UserDefaults.standard.set(favoriteFood, forKey: "favoriteFood")
    }
}
