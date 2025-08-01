//
//  ContentView.swift
//  CustomCarousel
//
//  Created by Suresh Kumar on 30/07/25.
//

import SwiftUI
import CoreData

struct CarouselView: View {
    let colors: [Color]
    @State private var dragOffset: CGFloat = 0.0
    @GestureState private var isDragging = false
    @State private var currentIndex: Int

    private let itemSpacing: CGFloat = -20
    private let itemScale: CGFloat = 0.75
    private let zoomScale: CGFloat = 1.1

    init(colors: [Color]) {
        self.colors = colors
        _currentIndex = State(initialValue: colors.count / 2)
    }

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                let itemWidth = min(geo.size.width * 0.55, geo.size.height)
                let totalSpacing = itemSpacing * CGFloat(colors.count - 1)
                let totalContentWidth = CGFloat(colors.count) * itemWidth + totalSpacing
                let xOffsetToCenter = (geo.size.width - itemWidth) / 2
                let contentOffset = -CGFloat(currentIndex) * (itemWidth + itemSpacing) + dragOffset + xOffsetToCenter

                ZStack {
                    HStack(spacing: itemSpacing) {
                        ForEach(colors.indices, id: \.self) { idx in
                            let offset = CGFloat(idx - currentIndex)
                            let distance = abs(offset + dragOffset / (itemWidth + itemSpacing))
                            let scale = distance == 0
                                ? zoomScale
                                : itemScale + (1 - distance) * (zoomScale - itemScale)

                            Rectangle()
                                .fill(colors[idx])
                                .aspectRatio(1, contentMode: .fit)
                                .frame(width: itemWidth, height: itemWidth)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .scaleEffect(max(itemScale, min(scale, zoomScale)))
                                .shadow(radius: distance == 0 ? 12 : 2)
                                .zIndex(-distance)
                                .animation(
                                    .spring(response: 0.3, dampingFraction: 0.8, blendDuration: 0.9),
                                    value: scale
                                )
                        }
                    }
                    .frame(width: totalContentWidth)
                    .offset(x: contentOffset)
                    .highPriorityGesture(
                        DragGesture()
                            .updating($isDragging) { _, state, _ in state = true }
                            .onChanged { value in dragOffset = value.translation.width }
                            .onEnded { value in
                                let progress = -value.translation.width / (itemWidth + itemSpacing)
                                let proposed = Int((CGFloat(currentIndex) + progress).rounded())
                                currentIndex = min(max(0, proposed), colors.count - 1)
                                dragOffset = 0
                            }
                    )
                }
                .frame(height: geo.size.height)
            }
            .frame(minHeight: 150, maxHeight: 250)

            HStack(spacing: 8) {
                ForEach(0..<colors.count, id: \.self) { idx in
                    Circle()
                        .frame(width: 8, height: 8)
                        .foregroundColor(idx == currentIndex ? .blue : .gray.opacity(0.4))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .edgesIgnoringSafeArea(.all)
        .accessibilityElement(children: .contain)
    }
}

struct ContentView: View {
    var body: some View {
        VStack {
            CarouselView(colors: [.red, .green, .blue])
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}



