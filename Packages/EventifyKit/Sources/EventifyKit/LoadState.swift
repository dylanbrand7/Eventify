/// The state of one independently loading section of a screen.
///
/// Every store publishes its data through `LoadState` so each view renders
/// loading, empty, loaded and failed states explicitly.
public enum LoadState<Value: Sendable>: Sendable {
    case idle
    case loading(previous: Value?)
    case loaded(Value)
    case empty
    case failed(LoadFailure, previous: Value?)

    /// The most recent value, including stale data shown during a reload or after a failure.
    public var value: Value? {
        switch self {
        case .loaded(let value): value
        case .loading(let previous), .failed(_, let previous): previous
        case .idle, .empty: nil
        }
    }

    public var isLoading: Bool {
        if case .loading = self { true } else { false }
    }
}

/// Why a load failed, in terms the UI can explain to people.
public enum LoadFailure: Error, Sendable, Equatable {
    case offline
    case rateLimited(retryAfter: Duration?)
    case unavailable
    case invalidResponse
}
