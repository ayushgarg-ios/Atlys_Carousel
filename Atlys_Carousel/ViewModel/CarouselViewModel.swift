//
//  CarouselViewModel.swift
//  Atlys_Carousel
//
//  Created by Ayush Garg on 10/30/25.
//

import Foundation

final class CarouselViewModel: ObservableObject {
    @Published var items: [Carousel] = []
    
    func loadItems() {
        items = [Carousel(image: "dubai"),
                 Carousel(image: "malaysia"),
                 Carousel(image: "singapore")]
    }
}
