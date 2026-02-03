import UIKit

final class ImageCache: @unchecked Sendable {
    static let shared = ImageCache()

    private let cache = Cache<URL, UIImage>(
        entryLifetime: 12 * 60 * 60,
        maximumEntryCount: 200
    )

    func image(for url: URL) -> UIImage? {
        cache[url]
    }

    func store(_ image: UIImage, for url: URL) {
        cache[url] = image
    }
}

// MARK: - Generic Cache (Swift by Sundell pattern)

/// Thread-safety: all operations delegate to NSCache (thread-safe per Apple docs).
/// `dateProvider` and `entryLifetime` are immutable after init.
final class Cache<Key: Hashable, Value>: @unchecked Sendable {
    private let wrapped = NSCache<WrappedKey, Entry>()
    private let dateProvider: () -> Date
    private let entryLifetime: TimeInterval

    init(
        dateProvider: @escaping () -> Date = Date.init,
        entryLifetime: TimeInterval = 12 * 60 * 60,
        maximumEntryCount: Int = 50
    ) {
        self.dateProvider = dateProvider
        self.entryLifetime = entryLifetime
        wrapped.countLimit = maximumEntryCount
    }

    subscript(key: Key) -> Value? {
        get { value(forKey: key) }
        set {
            guard let value = newValue else {
                removeValue(forKey: key)
                return
            }
            insert(value, forKey: key)
        }
    }

    func insert(_ value: Value, forKey key: Key) {
        let expiration = dateProvider().addingTimeInterval(entryLifetime)
        let entry = Entry(value: value, expirationDate: expiration)
        wrapped.setObject(entry, forKey: WrappedKey(key))
    }

    func value(forKey key: Key) -> Value? {
        guard let entry = wrapped.object(forKey: WrappedKey(key)) else {
            return nil
        }
        guard dateProvider() < entry.expirationDate else {
            removeValue(forKey: key)
            return nil
        }
        return entry.value
    }

    func removeValue(forKey key: Key) {
        wrapped.removeObject(forKey: WrappedKey(key))
    }
}

private extension Cache {
    final class WrappedKey: NSObject {
        let key: Key
        init(_ key: Key) { self.key = key }
        override var hash: Int { key.hashValue }
        override func isEqual(_ object: Any?) -> Bool {
            guard let other = object as? WrappedKey else { return false }
            return other.key == key
        }
    }

    final class Entry {
        let value: Value
        let expirationDate: Date
        init(value: Value, expirationDate: Date) {
            self.value = value
            self.expirationDate = expirationDate
        }
    }
}
