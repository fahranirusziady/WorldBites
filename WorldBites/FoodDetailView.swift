//
//  FoodDetailView.swift
//  WorldBites
//
//

import MapKit
import FoundationModels
import SwiftUI

struct FoodDetailView: View {

    @Environment(DataManager.self) var dataManager

    @State private var session = LanguageModelSession()
    @State private var output = ""
    @State private var isGenerating = false

    // AI Chef Animation
    @State private var rotateChef = false

    // Rating Animation
    @State private var animateStars = false

    let item: FoodItem
    var isFavoriteEnabled: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {

                // Description
                Text(item.description)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                // Map
                Map(initialPosition: .region(item.mapRegion))
                    .frame(height: 200)
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 16
                        )
                    )

                // Rating
                VStack(spacing: 4) {
                    HStack(spacing: 4) {

                        ForEach(1...item.rating, id: \.self) { index in
                            Image(systemName: "star.fill")
                                .foregroundStyle(.orange)
                                .font(.title2)
                                .scaleEffect(
                                    animateStars ? 1 : 0
                                )
                                .rotationEffect(
                                    .degrees(
                                        animateStars ? 0 : 180
                                    )
                                )
                                .animation(
                                    .spring(
                                        response: 0.45,
                                        dampingFraction: 0.6
                                    )
                                    .delay(
                                        Double(index) * 0.15
                                    ),
                                    value: animateStars
                                )
                        }

                        Text("\(item.rating)/5")
                            .foregroundStyle(.secondary)
                            .padding(.leading, 4)
                            .opacity(
                                animateStars ? 1 : 0
                            )
                            .animation(
                                .easeIn.delay(
                                    Double(item.rating) * 0.15
                                ),
                                value: animateStars
                            )
                    }
                }
                .onAppear {
                    animateStars = false

                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.1
                    ) {
                        animateStars = true
                    }
                }

                // Generate Recipe Button
                Button {
                    generateRecipe()
                } label: {
                    Label(
                        isGenerating
                        ? "Generating..."
                        : "Generate Recipe",
                        systemImage: "sparkles"
                    )
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.glassProminent)
                .disabled(isGenerating)

                // AI Chef Animation
                if isGenerating {

                    VStack(spacing: 16) {

                        ZStack {

                            Circle()
                                .fill(.orange.opacity(0.15))
                                .frame(width: 100, height: 100)

                            Image(systemName: "frying.pan.fill")
                                .font(.system(size: 50))
                                .rotationEffect(
                                    .degrees(
                                        rotateChef ? 360 : 0
                                    )
                                )
                                .animation(
                                    .linear(duration: 2)
                                    .repeatForever(
                                        autoreverses: false
                                    ),
                                    value: rotateChef
                                )

                            Image(systemName: "sparkles")
                                .font(.title)
                                .offset(x: 40, y: -35)
                                .symbolEffect(
                                    .pulse,
                                    options: .repeating
                                )
                        }

                        Text(
                            "👨‍🍳 AI Chef is cooking your recipe..."
                        )
                        .font(.headline)

                        Text(
                            "Please wait a moment"
                        )
                        .foregroundStyle(.secondary)
                    }
                    .padding(.vertical)
                    .onAppear {
                        rotateChef = true
                    }
                }

                // AI Output
                if !output.isEmpty {

                    VStack(alignment: .leading, spacing: 12) {

                        Label(
                            "Generated Recipe",
                            systemImage: "sparkles"
                        )
                        .font(.headline)

                        Text(output)
                            .frame(
                                maxWidth: .infinity,
                                alignment: .leading
                            )
                    }
                    .padding()
                    .background(
                        Color(.systemGray6)
                    )
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 16
                        )
                    )
                    .transition(
                        .move(edge: .bottom)
                        .combined(with: .opacity)
                    )
                }

                Spacer()
            }
            .padding()
        }
        .navigationTitle(item.name)
        .navigationBarTitleDisplayMode(.inline)

        .toolbar {

            if isFavoriteEnabled {

                ToolbarItem(
                    placement: .topBarTrailing
                ) {

                    Button {
                        dataManager.toggleFavorite(item)
                    } label: {

                        Image(
                            systemName:
                                dataManager.isFavorite(item)
                                ? "heart.fill"
                                : "heart"
                        )
                        .foregroundStyle(
                            dataManager.isFavorite(item)
                            ? .red
                            : .primary
                        )
                        .symbolEffect(
                            .bounce,
                            value: dataManager.isFavorite(item)
                        )
                    }
                }
            }
        }
    }

    private func generateRecipe() {

        isGenerating = true
        rotateChef = true
        output = ""

        Task {

            do {

                let customSession =
                    LanguageModelSession(
                        instructions: """
                        You are a professional chef.

                        Generate recipes that are:
                        - Creative
                        - Easy to cook
                        - Short and concise
                        - Under 150 words

                        Always respond in English.

                        Use this format:

                        🍽 Recipe Name:
                        🥕 Ingredients:
                        👨‍🍳 Steps:
                        ❤️ Why You'll Love It:
                        """
                    )

                let response =
                    try await customSession.respond(
                        to: """
                        Create a recipe for \(item.name).

                        Make it delicious and suitable for home cooking.
                        """
                    )

                await MainActor.run {

                    withAnimation(.spring()) {
                        output = response.content
                    }

                    isGenerating = false
                    rotateChef = false
                }

            } catch {

                await MainActor.run {

                    output = """
                    Failed to generate recipe.

                    Error:
                    \(error.localizedDescription)
                    """

                    isGenerating = false
                    rotateChef = false
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        FoodDetailView(
            item: FoodItem(
                name: "Nasi Goreng",
                description:
                    "Indonesia's iconic fried rice dish.",
                rating: 4,
                latitude: -6.2,
                longitude: 106.8
            ),
            isFavoriteEnabled: true
        )
        .environment(DataManager())
    }
}
