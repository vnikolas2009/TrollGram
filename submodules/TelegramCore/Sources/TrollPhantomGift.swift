import Foundation
import Postbox
import SwiftSignalKit

/// A "phantom gift": a service line stored only on this device. Nothing is sent to
/// the server or to the other person, and the text itself says so.
public func trollAddPhantomGift(account: Account, peerId: PeerId, emoji: String) -> Signal<Never, NoError> {
    let accountPeerId = account.peerId
    return account.postbox.transaction { transaction -> Void in
        let text = "\(emoji) Фантомный подарок — виден только вам, ничего не отправлено"
        let message = StoreMessage(
            peerId: peerId, namespace: Namespaces.Message.Local, customStableId: nil,
            globallyUniqueId: Int64.random(in: Int64.min ... Int64.max), groupingKey: nil, threadId: nil,
            timestamp: Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970), flags: [], tags: [], globalTags: [], localTags: [],
            forwardInfo: nil, authorId: accountPeerId, text: "", attributes: [],
            media: [TelegramMediaAction(action: .customText(text: text, entities: [], additionalAttributes: nil))]
        )
        let _ = transaction.addMessages([message], location: .Random)
    }
    |> ignoreValues
}
