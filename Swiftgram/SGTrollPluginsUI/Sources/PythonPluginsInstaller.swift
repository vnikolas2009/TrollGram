import Foundation
import UIKit
import Display
import UniformTypeIdentifiers
import AccountContext
import PythonPlugins

public final class PythonPluginsInstaller {
    private var delegate: PickerDelegate?

    public init() {}

    /// Presents a Files picker and installs the selection. It is not filtered by type: iOS reserves
    /// `.plugin` for its own bundle type, so `installPlugin` checks the extension instead.
    public func present(from context: AccountContext) {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)
        picker.allowsMultipleSelection = true
        picker.shouldShowFileExtensions = true

        let delegate = PickerDelegate(onPick: { urls in
            for url in urls {
                _ = PythonPluginManager.shared.installPlugin(at: url.path)
            }
        })
        picker.delegate = delegate
        self.delegate = delegate

        context.sharedContext.mainWindow?.presentNative(picker)
    }
}

private final class PickerDelegate: NSObject, UIDocumentPickerDelegate {
    private let onPick: ([URL]) -> Void

    init(onPick: @escaping ([URL]) -> Void) {
        self.onPick = onPick
    }

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        self.onPick(urls)
    }
}
