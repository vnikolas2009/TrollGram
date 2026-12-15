import Foundation
import UIKit
import Display
import SwiftSignalKit
import TelegramCore
import AccountContext
import TelegramPresentationData
import PresentationDataUtils
import ContextUI
import UndoUI
import SGTrollPrivacy

extension PeerInfoScreenNode {
    /// TrollGram rows of the profile's "more" menu.
    func trollContextMenuItems(peer: EnginePeer) -> [ContextMenuItem] {
        var items: [ContextMenuItem] = []
        let peerId = self.peerId

        let keepsDeleted = TrollPrivacyOptions.antiDelete(peerId: peerId.toInt64())
        items.append(.action(ContextMenuActionItem(text: keepsDeleted ? "Сохранять удалённые: вкл" : "Сохранять удалённые: выкл", icon: { theme in
            generateTintedImage(image: UIImage(bundleImageName: keepsDeleted ? "Chat/Context Menu/Check" : "Chat/Context Menu/Delete"), color: theme.contextMenu.primaryColor)
        }, action: { _, f in
            f(.default)
            TrollPrivacyOptions.setAntiDelete(peerId: peerId.toInt64(), !keepsDeleted)
        })))

        if case let .user(user) = peer, user.id != self.context.account.peerId, user.botInfo == nil, !user.isDeleted, peerId.namespace == Namespaces.Peer.CloudUser {
            items.append(.action(ContextMenuActionItem(text: "Отправить фантомный подарок", icon: { theme in
                generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Gift"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] _, f in
                f(.dismissWithoutContent)
                self?.openTrollPhantomGift()
            })))
        }
        return items
    }

    private func openTrollPhantomGift() {
        let actionSheet = ActionSheetController(presentationData: self.presentationData)
        let gifts: [(emoji: String, title: String)] = [("🎁", "Подарок"), ("🧸", "Мишка"), ("💝", "Сердце"), ("🌹", "Роза"), ("🏆", "Кубок"), ("💎", "Алмаз")]

        var buttons: [ActionSheetItem] = [ActionSheetTextItem(title: "Фантомный подарок виден только вам на этом устройстве. Собеседнику ничего не отправляется.")]
        for gift in gifts {
            buttons.append(ActionSheetButtonItem(title: "\(gift.emoji) \(gift.title)", color: .accent, action: { [weak self, weak actionSheet] in
                actionSheet?.dismissAnimated()
                guard let self else {
                    return
                }
                let _ = (trollAddPhantomGift(account: self.context.account, peerId: self.peerId, emoji: gift.emoji)
                |> deliverOnMainQueue).startStandalone(completed: { [weak self] in
                    guard let self else {
                        return
                    }
                    self.controller?.present(UndoOverlayController(presentationData: self.presentationData, content: .succeed(text: "Фантомный подарок добавлен в чат", timeout: nil, customUndoText: nil), elevatedLayout: false, action: { _ in return false }), in: .current)
                })
            }))
        }

        actionSheet.setItemGroups([
            ActionSheetItemGroup(items: buttons),
            ActionSheetItemGroup(items: [
                ActionSheetButtonItem(title: self.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                    actionSheet?.dismissAnimated()
                })
            ])
        ])
        self.controller?.present(actionSheet, in: .window(.root))
    }
}
