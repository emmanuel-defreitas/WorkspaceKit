//
//  Store+WorkspacePersistence.swift
//  WorkspaceKit
//
//  Created by Emmanuel De Freitas on 12/14/26.
//

import Boutique
import Observation
import Foundation

/// Boutique adapter retained by the controller's read/write closures when persistence is requested.
@Observable
final class WorkspacePersistence {
    @ObservationIgnored @StoredValue var collection: WorkspaceCollection

    init(storage: UserDefaults) {
        _collection = StoredValue(wrappedValue: .starter(), key: "workspace.collection", storage: storage)
    }
}
