// Turns index.html into the brand guidelines PDF. One <section class="page"> is one 1920 x 1080 page.
//   swift design_system/guidelines/build.swift
// Optional: swift build.swift <url or file> <out.pdf | out.png> <width> <height>
import AppKit
import PDFKit
import WebKit

let here = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let args = Array(CommandLine.arguments.dropFirst())
let input = args.count > 0 ? args[0] : here.appendingPathComponent("index.html").path
let output = URL(fileURLWithPath: args.count > 1 ? args[1] : here.appendingPathComponent("../cho-house-brand-guidelines.pdf").path)
let width = args.count > 2 ? Double(args[2])! : 1920
let height = args.count > 3 ? Double(args[3])! : 1080

func fail(_ message: String) -> Never {
  FileHandle.standardError.write(Data((message + "\n").utf8))
  exit(1)
}

final class Builder: NSObject, WKNavigationDelegate {
  let web = WKWebView(frame: NSRect(x: 0, y: 0, width: width, height: height))
  let document = PDFDocument()

  func start() {
    web.navigationDelegate = self
    if input.hasPrefix("http") {
      web.load(URLRequest(url: URL(string: input)!))
    } else {
      // Read access covers the repository: the page uses the site's fonts and photographs.
      let file = URL(fileURLWithPath: input).standardizedFileURL
      let repository = file.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
      web.loadFileURL(file, allowingReadAccessTo: repository)
    }
  }

  func webView(_ w: WKWebView, didFail n: WKNavigation!, withError e: Error) { fail("\(e)") }
  func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError e: Error) { fail("\(e)") }

  func webView(_ w: WKWebView, didFinish n: WKNavigation!) {
    let ready = "await document.fonts.ready; await Promise.all([...document.images].map(i => i.decode().catch(() => {}))); return Math.max(1, document.querySelectorAll('.page').length)"
    w.callAsyncJavaScript(ready, arguments: [:], in: nil, in: .page) { result in
      guard case .success(let value) = result, let count = value as? Int else { fail("The page did not load") }
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
        output.pathExtension == "png" ? self.snapshot() : self.page(0, of: count)
      }
    }
  }

  func page(_ i: Int, of count: Int) {
    if i == count {
      document.documentAttributes = [PDFDocumentAttribute.titleAttribute: web.title ?? ""]
      if !document.write(to: output) { fail("Could not write \(output.path)") }
      print("\(count) pages: \(output.standardizedFileURL.path)")
      exit(0)
    }
    let c = WKPDFConfiguration()
    c.rect = CGRect(x: 0, y: Double(i) * height, width: width, height: height)
    web.createPDF(configuration: c) { result in
      guard case .success(let data) = result, let p = PDFDocument(data: data)?.page(at: 0) else { fail("Page \(i + 1) failed") }
      self.document.insert(p, at: i)
      self.page(i + 1, of: count)
    }
  }

  func snapshot() {
    web.takeSnapshot(with: nil) { image, error in
      guard let tiff = image?.tiffRepresentation, let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:]) else { fail("\(String(describing: error))") }
      try! png.write(to: output)
      exit(0)
    }
  }
}

DispatchQueue.main.asyncAfter(deadline: .now() + 60) { fail("Gave up after 60 seconds") }
let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
let builder = Builder()
builder.start()
app.run()
