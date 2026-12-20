// SelfTest.swift
// Automated check used by scripts/selftest.sh. Only active when the environment variable
// NAROSMA_SELFTEST points to a folder. It fills in example answers, opens the result,
// prints the plan to a PDF in that folder and quits. Normal starts never run this.

import AppKit
import WebKit

@MainActor
enum SelfTest {
    private static var done = false

    static func runIfRequested(_ controller: WebController) {
        guard !done, let folder = ProcessInfo.processInfo.environment["NAROSMA_SELFTEST"] else { return }
        done = true
        let out = URL(fileURLWithPath: folder, isDirectory: true)
        NSApp.appearance = NSAppearance(named: .aqua)   // light mode for comparable pictures

        let fill = """
        (function(){
          document.getElementById('branche').value='Handwerk';
          document.getElementById('satz').value='45';
          document.querySelector('[data-geh="2"]').click();
          const werte={mail:[40,5,'gleich','digital'],angebote:[8,45,'mal','teils'],rechnungen:[15,10,'gleich','digital']};
          document.querySelectorAll('.bereich').forEach((karte,i)=>{
            const id=BEREICHE[i].id, v=werte[id];
            if(!v) return;
            karte.querySelector('.schalter button').click();
            karte.querySelector('[id$=-oft]').value=v[0];
            karte.querySelector('[id$=-min]').value=v[1];
            karte.querySelector('[id$=-ae]').value=v[2];
            karte.querySelector('[id$=-di]').value=v[3];
            karte.querySelector('.felder').dispatchEvent(new Event('input',{bubbles:true}));
          });
          document.getElementById('auswerten').click();
          document.querySelector('.aufgabe input').click();
          return document.getElementById('zahlen').innerText;
        })()
        """
        controller.webView.evaluateJavaScript(fill) { result, error in
            let report = (result as? String) ?? "Fehler: \(String(describing: error))"
            try? report.write(to: out.appendingPathComponent("ergebnis.txt"), atomically: true, encoding: .utf8)
            controller.webView.evaluateJavaScript("window.scrollTo(0,0)", completionHandler: nil)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                // Picture of the result screen, e.g. for the website.
                controller.webView.takeSnapshot(with: nil) { image, _ in
                    if let image, let tiff = image.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff),
                       let png = rep.representation(using: .png, properties: [:]) {
                        try? png.write(to: out.appendingPathComponent("fenster.png"))
                    }
                }
                let info = NSPrintInfo.shared.copy() as! NSPrintInfo
                info.jobDisposition = .save
                info.dictionary()[NSPrintInfo.AttributeKey.jobSavingURL] = out.appendingPathComponent("plan.pdf")
                let op = controller.makePrintOperation(info: info)
                op.showsPrintPanel = false
                op.showsProgressPanel = false
                // WebKit prints asynchronously: it has to run modal for the window, then we quit.
                guard let window = controller.webView.window else { NSApp.terminate(nil); return }
                op.runModal(for: window, delegate: Finisher.shared,
                            didRun: #selector(Finisher.printOperationDidRun(_:success:contextInfo:)), contextInfo: nil)
            }
        }
    }
}

/// Quits the app once the test PDF is written.
final class Finisher: NSObject {
    static let shared = Finisher()
    @objc func printOperationDidRun(_ op: NSPrintOperation, success: Bool, contextInfo: UnsafeMutableRawPointer?) {
        NSApp.terminate(nil)
    }
}
