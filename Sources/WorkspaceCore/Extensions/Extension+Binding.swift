//
//  Extension+Binding.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/2/26.
//

import ActionKit
import SwiftUI

/// Sound for the controls that change a value and have no action of their own to play it
/// from: toggles, pickers and segmented controls.
public extension Binding where Value: Equatable {

    /// The same binding, which plays a cue each time a control gives it a new value.
    ///
    /// - A value written from code goes to the property itself, not through this binding, so
    ///   it stays silent.
    /// - Writing the value it already has plays nothing.
    ///
    /// `sound`: The cue to play. `nil` returns the binding as it is.
    @MainActor
    func playing(_ sound: ActionSound?) -> Binding<Value> {
        guard let sound else { return self }
        return Binding(
            get: { wrappedValue },
            set: { newValue in
                if newValue != wrappedValue { sound.play() }
                wrappedValue = newValue
            }
        )
    }
}
