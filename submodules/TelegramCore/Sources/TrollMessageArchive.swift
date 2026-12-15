import Foundation
import Postbox
import SwiftSignalKit

/// Local-only archive of deleted and edited messages (TrollGram Anti-Delete /
/// Edit History).
///
/// Everything is written as JSON under `Documents/TrollArchive/`. Nothing is
/// ever sent to the server and the archive survives app restarts.
public final class TrollMessageArchive {
    public static let shared = TrollMessageArchive()

    public struct Entry: Codable {
        public let peerId: Int64
        public let messageId: Int32
        public let date: Int32
        public let authorId: Int64?
        public let text: String
        public let kind: String
        public let savedAt: Int32
        /// Absent in archives written by earlier builds.
        public let namespace: Int32?
        /// Photos and files of a deleted message, Postbox-encoded.
        public let media: [Data]?

        public func decodedMedia() -> [EngineRawMedia] {
            return (self.media ?? []).compactMap { data in
                return PostboxDecoder(buffer: MemoryBuffer(data: data)).decodeRootObject() as? Media
            }
        }
    }

    private let queue = DispatchQueue(label: "app.trollgram.ios.archive")
    private let fileURL: URL
    private let cacheLock = NSLock()
    /// Deleted cloud messages: peerId -> messageId -> entry. Loaded on first use.
    private var deletedCache: [Int64: [Int32: Entry]]?

    /// The per-chat switch wins over the global Anti-Delete flag once the user has set it.
    public static func isAntiDeleteEnabled(peerId: Int64) -> Bool {
        let defaults = UserDefaults(suiteName: "app.trollgram.ios.privacy") ?? .standard
        return (defaults.object(forKey: "tg_privacy_antidelete_peer_\(peerId)") as? Bool) ?? TrollPrivacyRuntime.antiDeleteEnabled
    }

    public func deletedEntry(peerId: Int64, messageId: Int32) -> Entry? {
        return self.deletedEntries(peerId: peerId)[messageId]
    }

    public func deletedEntries(peerId: Int64) -> [Int32: Entry] {
        self.cacheLock.lock()
        defer { self.cacheLock.unlock() }
        self.loadCacheIfNeeded()
        return self.deletedCache?[peerId] ?? [:]
    }

    /// Must be called with `cacheLock` held.
    private func loadCacheIfNeeded() {
        if self.deletedCache != nil {
            return
        }
        self.deletedCache = [:]
        self.cache(self.queue.sync { self.load() })
    }

    /// Must be called with `cacheLock` held.
    private func cache(_ entries: [Entry]) {
        for entry in entries where entry.kind == "deleted" && (entry.namespace ?? Namespaces.Message.Cloud) == Namespaces.Message.Cloud {
            self.deletedCache?[entry.peerId, default: [:]][entry.messageId] = entry
        }
    }

    private init() {
        let documents = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first ?? NSTemporaryDirectory()
        let directory = documents + "/TrollArchive"
        try? FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
        self.fileURL = URL(fileURLWithPath: directory + "/messages.json")
    }

    /// Snapshots the given messages. Safe to call from a postbox transaction:
    /// the actual disk write is asynchronous.
    public func capture(transaction: Transaction, ids: [MessageId]) {
        var entries: [Entry] = []
        for id in ids {
            guard let message = transaction.getMessage(id) else {
                continue
            }
            entries.append(Entry(
                peerId: message.id.peerId.toInt64(),
                messageId: message.id.id,
                date: message.timestamp,
                authorId: message.author?.id.toInt64(),
                text: message.text,
                kind: "deleted",
                savedAt: Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970),
                namespace: message.id.namespace,
                media: message.media.compactMap { media -> Data? in
                    guard media is TelegramMediaImage || media is TelegramMediaFile else {
                        return nil
                    }
                    let encoder = PostboxEncoder()
                    encoder.encodeRootObject(media)
                    return encoder.makeData()
                }
            ))
        }
        if !entries.isEmpty {
            // Cached before the transaction commits, so the history update already sees it.
            self.cacheLock.lock()
            self.loadCacheIfNeeded()
            self.cache(entries)
            self.cacheLock.unlock()
            self.append(entries)
        }
    }

    /// Records the previous version of an edited message.
    public func captureEdit(transaction: Transaction, id: MessageId, previousText: String) {
        guard let message = transaction.getMessage(id) else {
            return
        }
        self.append([Entry(
            peerId: message.id.peerId.toInt64(),
            messageId: message.id.id,
            date: message.timestamp,
            authorId: message.author?.id.toInt64(),
            text: previousText,
            kind: "edited",
            savedAt: Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970),
            namespace: message.id.namespace,
            media: nil
        )])
    }

    /// Previous versions of an edited message, oldest first.
    public func editEntries(peerId: Int64, messageId: Int32) -> [Entry] {
        let entries = self.queue.sync { self.load() }
        return entries.filter { entry in
            return entry.kind == "edited" && entry.peerId == peerId && entry.messageId == messageId && (entry.namespace ?? Namespaces.Message.Cloud) == Namespaces.Message.Cloud
        }
    }

    private func append(_ entries: [Entry]) {
        self.queue.async {
            var stored = self.load()
            stored.append(contentsOf: entries)
            if stored.count > 20000 {
                stored.removeFirst(stored.count - 20000)
            }
            if let data = try? JSONEncoder().encode(stored) {
                try? data.write(to: self.fileURL)
            }
        }
    }

    public func load() -> [Entry] {
        guard let data = try? Data(contentsOf: self.fileURL),
              let entries = try? JSONDecoder().decode([Entry].self, from: data) else {
            return []
        }
        return entries
    }

    public func clear() {
        self.cacheLock.lock()
        self.deletedCache = [:]
        self.cacheLock.unlock()
        self.queue.async {
            try? FileManager.default.removeItem(at: self.fileURL)
        }
    }

    public var archivePath: String {
        return self.fileURL.path
    }
}

/// Archives those of `ids` whose chat has Anti-Delete on. Returns the media resources
/// that must stay cached so that the ghosts can still show them.
func trollArchiveDeletedMessages(transaction: Transaction, ids: [MessageId]) -> Set<MediaResourceId> {
    let archivedIds = ids.filter { TrollMessageArchive.isAntiDeleteEnabled(peerId: $0.peerId.toInt64()) }
    if archivedIds.isEmpty {
        return Set()
    }
    TrollMessageArchive.shared.capture(transaction: transaction, ids: archivedIds)
    var resourceIds: [MediaResourceId] = []
    for id in archivedIds {
        if let message = transaction.getMessage(id) {
            addMessageMediaResourceIdsToRemove(message: message, resourceIds: &resourceIds)
        }
    }
    return Set(resourceIds)
}
