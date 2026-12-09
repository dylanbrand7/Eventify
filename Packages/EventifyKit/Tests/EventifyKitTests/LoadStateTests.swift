import Testing

@testable import EventifyKit

@Suite("LoadState")
struct LoadStateTests {
    @Test("value keeps the previous data while reloading and after a failure")
    func valueKeepsPreviousData() {
        #expect(LoadState<Int>.loaded(3).value == 3)
        #expect(LoadState<Int>.loading(previous: 2).value == 2)
        #expect(LoadState<Int>.failed(.offline, previous: 1).value == 1)
        #expect(LoadState<Int>.empty.value == nil)
    }

    @Test("isLoading is true only while loading")
    func isLoading() {
        #expect(LoadState<Int>.loading(previous: nil).isLoading)
        #expect(!LoadState<Int>.idle.isLoading)
        #expect(!LoadState<Int>.loaded(1).isLoading)
    }
}
