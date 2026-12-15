import Foundation
import UIKit
import AsyncDisplayKit
import Display
import SwiftSignalKit
import TelegramCore
import AccountContext
import TelegramPresentationData
import PresentationDataUtils
import PhotoResources
import AnimatedStickerNode
import TelegramAnimatedStickerNode
import SGTrollPrivacy
import SGTrollPrivacyCore

/// Telegram's animated 👻 sticker with a short explanation, the header of the Ghost Mode menu.
private final class TrollGhostStickerItem: ActionSheetItem {
    let context: AccountContext
    let text: String

    init(context: AccountContext, text: String) {
        self.context = context
        self.text = text
    }

    func node(theme: ActionSheetControllerTheme) -> ActionSheetItemNode {
        return TrollGhostStickerItemNode(theme: theme, context: self.context, text: self.text)
    }

    func updateNode(_ node: ActionSheetItemNode) {
    }
}

private final class TrollGhostStickerItemNode: ActionSheetItemNode {
    private let context: AccountContext

    private let placeholderNode: ImmediateTextNode
    private let stickerNode: DefaultAnimatedStickerNodeImpl
    private let textNode: ImmediateTextNode

    private var stickerDisposable: Disposable?
    private let fetchDisposable = MetaDisposable()

    init(theme: ActionSheetControllerTheme, context: AccountContext, text: String) {
        self.context = context

        self.placeholderNode = ImmediateTextNode()
        self.placeholderNode.attributedText = NSAttributedString(string: "👻", font: Font.regular(80.0), textColor: theme.primaryTextColor)

        self.stickerNode = DefaultAnimatedStickerNodeImpl()

        self.textNode = ImmediateTextNode()
        self.textNode.maximumNumberOfLines = 0
        self.textNode.textAlignment = .center
        self.textNode.attributedText = NSAttributedString(string: text, font: Font.regular(14.0), textColor: theme.secondaryTextColor)

        super.init(theme: theme)

        self.addSubnode(self.placeholderNode)
        self.addSubnode(self.stickerNode)
        self.addSubnode(self.textNode)

        self.stickerDisposable = (context.animatedEmojiStickers
        |> deliverOnMainQueue).startStrict(next: { [weak self] stickers in
            guard let self, let item = stickers["👻"]?.first else {
                return
            }
            let file = item.file._parse()
            self.fetchDisposable.set(freeMediaFileInteractiveFetched(account: self.context.account, userLocation: .other, fileReference: .standalone(media: file)).startStrict())
            self.stickerNode.setup(source: AnimatedStickerResourceSource(account: self.context.account, resource: file.resource, fitzModifier: nil), width: 384, height: 384, playbackMode: .loop, mode: .direct(cachePathPrefix: nil))
            self.stickerNode.visibility = true
            self.placeholderNode.isHidden = true
        })
    }

    deinit {
        self.stickerDisposable?.dispose()
        self.fetchDisposable.dispose()
    }

    override func updateLayout(constrainedSize: CGSize, transition: ContainedViewLayoutTransition) -> CGSize {
        let stickerSize = CGSize(width: 128.0, height: 128.0)
        let textSize = self.textNode.updateLayout(CGSize(width: constrainedSize.width - 32.0, height: .greatestFiniteMagnitude))
        let size = CGSize(width: constrainedSize.width, height: 16.0 + stickerSize.height + 10.0 + textSize.height + 16.0)

        let stickerFrame = CGRect(origin: CGPoint(x: floor((size.width - stickerSize.width) / 2.0), y: 16.0), size: stickerSize)
        self.stickerNode.frame = stickerFrame
        self.stickerNode.updateLayout(size: stickerSize)

        let placeholderSize = self.placeholderNode.updateLayout(stickerSize)
        self.placeholderNode.frame = CGRect(origin: CGPoint(x: floor((size.width - placeholderSize.width) / 2.0), y: stickerFrame.midY - placeholderSize.height / 2.0), size: placeholderSize)

        self.textNode.frame = CGRect(origin: CGPoint(x: floor((size.width - textSize.width) / 2.0), y: stickerFrame.maxY + 10.0), size: textSize)

        self.updateInternalLayout(size, constrainedSize: constrainedSize)
        return size
    }
}

extension PeerInfoScreenNode {
    func openTrollGhostMenu() {
        let isEnabled = TrollPrivacyOptions.flag("tg_privacy_ghost_mode")
        let actionSheet = ActionSheetController(presentationData: self.presentationData)
        let text = isEnabled ? "Режим призрака включён: статус «в сети», прочтения и набор текста скрыты." : "В режиме призрака другие не видят, что вы в сети, прочитали сообщение или печатаете."
        actionSheet.setItemGroups([
            ActionSheetItemGroup(items: [
                TrollGhostStickerItem(context: self.context, text: text),
                ActionSheetButtonItem(title: isEnabled ? "Выйти из режима призрака" : "Войти в режим призрака", color: isEnabled ? .destructive : .accent, action: { [weak actionSheet] in
                    actionSheet?.dismissAnimated()
                    TrollPrivacyOptions.setFlag("tg_privacy_ghost_mode", !isEnabled)
                    TrollPrivacyBootstrap.mirror()
                })
            ]),
            ActionSheetItemGroup(items: [
                ActionSheetButtonItem(title: self.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                    actionSheet?.dismissAnimated()
                })
            ])
        ])
        self.controller?.present(actionSheet, in: .window(.root))
    }
}
