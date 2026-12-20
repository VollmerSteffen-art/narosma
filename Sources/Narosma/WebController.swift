// WebController.swift
// Owns the web view and the small bridge between the page and macOS:
//   page → app: "sichern" (save state), "drucken" (print), "kopieren" (copy text)
//   app → page: the saved state as window.NAROSMA_START before the page script runs.

import AppKit
import SwiftUI
import WebKit

@MainActor
final class WebController: NSObject, WKScriptMessageHandler, WKUIDelegate, WKNavigationDelegate {
    static let shared = WebController()
    let webView: WKWebView

    private override init() {
        let content = WKUserContentController()
        let config = WKWebViewConfiguration()
        config.userContentController = content
        webView = WKWebView(frame: .zero, configuration: config)
        super.init()

        let start = "window.NAROSMA_APP = true; window.NAROSMA_START = \(Storage.load());"
        content.addUserScript(WKUserScript(source: start, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        content.add(self, name: "narosma")
        webView.uiDelegate = self
        webView.navigationDelegate = self
        webView.setValue(false, forKey: "drawsBackground")

        if let page = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "Web") {
            webView.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
        }
    }

    // MARK: Messages from the page

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any], let kind = body["art"] as? String else { return }
        switch kind {
        case "sichern":
            if let json = body["daten"] as? String { Storage.save(json) }
        case "drucken":
            printPlan()
        case "kopieren":
            if let text = body["text"] as? String {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(text, forType: .string)
            }
        default:
            break
        }
    }

    // MARK: Printing (the print panel also offers "Save as PDF")

    func printPlan() {
        let op = makePrintOperation()
        op.showsPrintPanel = true
        op.showsProgressPanel = true
        if let window = webView.window {
            op.runModal(for: window, delegate: nil, didRun: nil, contextInfo: nil)
        } else {
            op.run()
        }
    }

    /// A4 with 2.54 cm margins on every side.
    func makePrintOperation(info base: NSPrintInfo = NSPrintInfo.shared) -> NSPrintOperation {
        let info = base.copy() as! NSPrintInfo
        info.paperSize = NSSize(width: 595.28, height: 841.89)
        let inch: CGFloat = 72
        info.topMargin = inch; info.bottomMargin = inch
        info.leftMargin = inch; info.rightMargin = inch
        info.horizontalPagination = .automatic
        info.verticalPagination = .automatic
        info.isHorizontallyCentered = false
        info.isVerticallyCentered = false
        let op = webView.printOperation(with: info)
        // Without a frame WebKit prints empty pages.
        op.view?.frame = webView.bounds
        return op
    }

    // MARK: JavaScript dialogs (confirm before deleting everything)

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let alert = NSAlert()
        alert.messageText = message
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Löschen")
        alert.addButton(withTitle: "Abbrechen")
        completionHandler(alert.runModal() == .alertFirstButtonReturn)
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let alert = NSAlert()
        alert.messageText = message
        alert.runModal()
        completionHandler()
    }

    // MARK: Links to the internet open in the normal browser, never inside the app

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let url = action.request.url, url.scheme == "http" || url.scheme == "https" || url.scheme == "mailto" {
            NSWorkspace.shared.open(url)
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        SelfTest.runIfRequested(self)
    }
}

/// SwiftUI wrapper for the shared web view.
struct WebContainer: NSViewRepresentable {
    func makeNSView(context: Context) -> WKWebView { WebController.shared.webView }
    func updateNSView(_ nsView: WKWebView, context: Context) {}
}
