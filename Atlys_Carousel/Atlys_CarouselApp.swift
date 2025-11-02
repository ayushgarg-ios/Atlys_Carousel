//
//  Atlys_CarouselApp.swift
//  Atlys_Carousel
//
//  Created by Ayush Garg on 10/30/25.
//

import SwiftUI

@main
struct Atlys_CarouselApp: App {
    var body: some Scene {
        WindowGroup {
            CarouselView(viewModel: CarouselViewModel())
        }
    }
}
