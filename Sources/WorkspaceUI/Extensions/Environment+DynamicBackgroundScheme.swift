//
//  Environment+DynamicBackgroundScheme.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/23/26.
//

import SwiftUI

public extension EnvironmentValues {
    /// The perceived color scheme of the content currently behind floating UI.
    ///
    /// `AutoSamplingScrollContainer` keeps this value up to date by sampling the
    /// luminance of the scroll content beneath a detection region. A value of
    /// `.dark` means the sampled background is dark, so floating elements should
    /// use light foregrounds; `.light` means the opposite.
    @Entry var dynamicBackgroundScheme: ColorScheme = .light
}
