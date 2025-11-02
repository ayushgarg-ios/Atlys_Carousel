//
//  CarouselView.swift
//  Atlys_Carousel
//
//  Created by Ayush Garg on 10/30/25.
//

import SwiftUI

struct CarouselView: View {
    
    // MARK: - Properties
    
    @ObservedObject var viewModel: CarouselViewModel
    
    /// Index of the currently centered item
    @State private var currentIndex = 0
    
    /// Tracks horizontal drag offset during user interaction
    @State private var dragOffset: CGFloat = 0
    
    /// Whether the user is currently dragging
    @GestureState private var isDragging = false
    
    /// Dimensions of each card in the carousel
    private let cardSize = CGSize(width: 250, height: 250)
    
    /// Space between cards (set to 0 for overlapping look)
    private let spacing: CGFloat = 0
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 24) {
            
            // MARK: Carousel Section
            GeometryReader { geo in
                let screenWidth = geo.size.width
                
                ZStack {
                    ForEach(viewModel.items.indices, id: \.self) { index in
                        carouselCard(at: index, screenWidth: screenWidth)
                    }
                }
                .frame(width: screenWidth, height: cardSize.height)
                .contentShape(Rectangle()) // makes the whole area draggable
                .gesture(carouselDragGesture)
            }
            .frame(height: cardSize.height + 40) // extra height for zoomed center card
            
            // MARK: Page Control Section
            pageControl
        }
        .padding(.vertical, 20)
        .onAppear {
            viewModel.loadItems()
        }
        .onChange(of: viewModel.items) { oldValue, newValue in
            guard oldValue != newValue else { return }
            currentIndex = newValue.count / 2
        }
    }
}

// MARK: - Subviews
private extension CarouselView {
    
    /// A single card view representing one item in the carousel.
    func carouselCard(at index: Int, screenWidth: CGFloat) -> some View {
        // Calculate base position for each card relative to current index
        let baseOffset = CGFloat(index - currentIndex) * (cardSize.width + spacing)
        
        // Apply drag offset (real-time movement during drag)
        let totalOffset = baseOffset + dragOffset
        
        // Calculate scaling based on distance from center
        let distance = abs(totalOffset)
        let scale = max(0.9, 1.25 - (distance / screenWidth))
        
        return Image(viewModel.items[index].image)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: cardSize.width, height: cardSize.height)
            .clipped()
            .cornerRadius(20)
            .scaleEffect(scale)
            .offset(x: totalOffset)
            .zIndex(Double(scale)) // ensures the largest (center) card stays on top
            .animation(
                isDragging ? nil : .spring(response: 0.4, dampingFraction: 0.8),
                value: currentIndex
            )
    }
    
    /// Displays small circles to indicate the current page position.
    var pageControl: some View {
        HStack(spacing: 8) {
            ForEach(viewModel.items.indices, id: \.self) { index in
                Circle()
                    .fill(index == currentIndex
                          ? Color.gray.opacity(0.9)   // active
                          : Color.gray.opacity(0.4))  // inactive
                    .frame(width: 8, height: 8)
                    .animation(.easeInOut(duration: 0.25), value: currentIndex)
            }
        }
    }
}

// MARK: - Gestures
private extension CarouselView {
    
    /// Gesture logic for dragging the carousel horizontally.
    var carouselDragGesture: some Gesture {
        DragGesture()
            .updating($isDragging) { _, state, _ in
                state = true
            }
            .onChanged { value in
                // Update the offset as the user drags
                dragOffset = value.translation.width
            }
            .onEnded { value in
                // Determine whether the drag passes the threshold to change pages
                let threshold = cardSize.width / 2
                var newIndex = currentIndex
                
                if value.translation.width < -threshold {
                    newIndex = min(currentIndex + 1, viewModel.items.count - 1)
                } else if value.translation.width > threshold {
                    newIndex = max(currentIndex - 1, 0)
                }
                
                // Smoothly animate to the new position
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    currentIndex = newIndex
                    dragOffset = 0
                }
            }
    }
}

#Preview {
    CarouselView(viewModel: CarouselViewModel())
}
