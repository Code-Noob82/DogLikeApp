//
//  Comparable.swift
//  DogLike
//
//  Created by Dominik Baki on 10.04.25.
//

import Foundation

extension Comparable {
    /// Beschränkt einen Wert auf die angegebenen Grenzen.
    /// - Parameter limits: Der Bereich (inklusive Ober- und Untergrenze), auf den der Wert beschränkt wird.
    /// - Returns: Der beschränkte Wert.
    func clamped(to limits: ClosedRange<Self>) -> Self {
        return min(max(self, limits.lowerBound), limits.upperBound)
    }
}
