//
//  AnimatedCircles.swift
//  Magneto
//
//  Created by syan on 08/12/2026.
//  Copyright © 2026 Syan. All rights reserved.
//


import SwiftUI

struct AnimatedCircles: View {
    var numberOfCircles: Int
    var color: Color
    var duration: TimeInterval
    var circleSizeReference: CGFloat?

    @State private var circles: [MovingCircle]
    @State private var start = Date()

    init(numberOfCircles: Int = 3, color: Color = .white, duration: TimeInterval = 120, circleSizeReference: CGFloat? = nil) {
        self.numberOfCircles = numberOfCircles
        self.color = color
        self.duration = duration
        self.circleSizeReference = circleSizeReference
        _circles = State(initialValue: MovingCircle.random(count: numberOfCircles))
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let elapsed = timeline.date.timeIntervalSince(start)
                let progress = elapsed.truncatingRemainder(dividingBy: duration) / duration
                let side = circleSizeReference ?? min(size.width, size.height)

                for circle in circles {
                    let center = circle.position(at: progress)
                    let diameter = circle.size * side
                    let rect = CGRect(
                        x: center.x * size.width - diameter / 2,
                        y: center.y * size.height - diameter / 2,
                        width: diameter,
                        height: diameter
                    )
                    context.fill(Path(ellipseIn: rect), with: .color(color.opacity(circle.opacity)))
                }
            }
        }
        .onChange(of: numberOfCircles) {
            circles = MovingCircle.random(count: numberOfCircles)
        }
    }
}

private struct MovingCircle {
    let size: CGFloat       // in % of min(width, height)
    let opacity: Double     // multiplied with the color's opacity
    let points: [CGPoint]   // closed loop, in % of the view's size
    let keyTimes: [Double]  // points.count + 1 values, from 0 to 1

    static func random(count: Int, framesCount: Int = 30) -> [MovingCircle] {
        let positions = (0..<framesCount).map { _ in
            CGPoint(x: CGFloat.random(in: 0..<1), y: CGFloat.random(in: 0..<1))
        }
        let spacing = (0..<framesCount).map { _ in Double.random(in: 1..<3) }
        let cumulative = spacing.reduce(into: [0.0]) { $0.append($0.last! + $1) }
        let keyTimes = cumulative.map { $0 / cumulative.last! }

        return (0..<count).map { _ in
            MovingCircle(
                size: .random(in: 0.5..<1),
                opacity: .random(in: 0.3...1),
                points: positions.shuffled(),
                keyTimes: keyTimes
            )
        }
    }

    func position(at progress: Double) -> CGPoint {
        let n = points.count
        var i = 0
        while i < n - 1 && keyTimes[i + 1] <= progress { i += 1 }
        let t = CGFloat((progress - keyTimes[i]) / (keyTimes[i + 1] - keyTimes[i]))

        let p0 = points[(i - 1 + n) % n], p1 = points[i], p2 = points[(i + 1) % n], p3 = points[(i + 2) % n]
        return CGPoint(
            x: Self.catmullRom(p0.x, p1.x, p2.x, p3.x, t),
            y: Self.catmullRom(p0.y, p1.y, p2.y, p3.y, t)
        )
    }

    private static func catmullRom(_ p0: CGFloat, _ p1: CGFloat, _ p2: CGFloat, _ p3: CGFloat, _ t: CGFloat) -> CGFloat {
        let t2 = t * t, t3 = t2 * t
        return 0.5 * ((2 * p1) + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (3 * p1 - p0 - 3 * p2 + p3) * t3)
    }
}
