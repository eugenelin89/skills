// macOS. Run with swift scout.swift SONG NEW_REVIEW_FOLDER PHOTO_FOLDER [...]
import AppKit
import AVFoundation
import CoreText
import ImageIO

let fm = FileManager.default
func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data(("scout: " + message + "\n").utf8))
    exit(1)
}
func path(_ arg: String) -> URL {
    URL(fileURLWithPath: (arg as NSString).expandingTildeInPath).standardizedFileURL.resolvingSymlinksInPath()
}
let args = CommandLine.arguments.dropFirst().map(path)
guard args.count >= 3 else { fail("usage: swift scout.swift SONG NEW_REVIEW_FOLDER PHOTO_FOLDER [...]") }
let song = args[0], output = args[1]
guard !fm.fileExists(atPath: output.path) else { fail("choose a new review folder, already exists: \(output.path)") }
guard fm.isReadableFile(atPath: song.path) else { fail("cannot read song \(song.path)") }
let track = AVURLAsset(url: song, options: [AVURLAssetPreferPreciseDurationAndTimingKey: true])
let seconds = track.duration.seconds
guard seconds.isFinite, seconds > 0, !track.tracks(withMediaType: .audio).isEmpty else {
    fail("no usable audio track in \(song.lastPathComponent)")
}

let imageTypes: Set<String> = ["jpg","jpeg","heic","heif","tif","tiff","png","webp","avif","bmp"]
var files = Set<String>()
for folder in args.dropFirst(2) {
    let prefix = folder.path.hasSuffix("/") ? folder.path : folder.path + "/"
    guard !output.path.hasPrefix(prefix) else { fail("keep the review folder outside the source folders") }
    var directory: ObjCBool = false
    guard fm.fileExists(atPath: folder.path, isDirectory: &directory), directory.boolValue,
          let walker = fm.enumerator(at: folder, includingPropertiesForKeys: [.isRegularFileKey, .isSymbolicLinkKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants],
            errorHandler: { url, err in fail("cannot scan \(url.path): \(err.localizedDescription)") })
    else { fail("cannot open photo folder \(folder.path)") }
    var found = false
    for case let file as URL in walker where imageTypes.contains(file.pathExtension.lowercased()) {
        let attributes = try file.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
        if attributes.isRegularFile == true && attributes.isSymbolicLink != true {
            files.insert(file.path)
            found = true
        }
    }
    guard found else { fail("no supported photos in \(folder.path)") }
}

let paths = files.sorted()
let cols = 5, perPage = 40, w = 300, h = 206, labelHeight = 22
let font = NSFont.monospacedDigitSystemFont(ofSize: 14, weight: .semibold)
let thumbOptions: CFDictionary = [kCGImageSourceCreateThumbnailFromImageAlways: true,
    kCGImageSourceThumbnailMaxPixelSize: 420,
    kCGImageSourceCreateThumbnailWithTransform: true] as CFDictionary
var records = [[String: Any]]()
var bad = 0
try fm.createDirectory(at: output, withIntermediateDirectories: false)
for base in stride(from: 0, to: paths.count, by: perPage) {
    let count = min(perPage, paths.count - base)
    let height = ((count + cols - 1) / cols) * h
    let page = String(format: "sheet-%03d.jpg", base / perPage + 1)
    guard let canvas = CGContext(data: nil, width: cols*w, height: height, bitsPerComponent: 8,
        bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
    else { fail("cannot allocate the contact sheet") }
    canvas.setFillColor(gray: 0.10, alpha: 1)
    canvas.fill(CGRect(x: 0, y: 0, width: cols*w, height: height))
    for i in 0..<count {
        autoreleasepool {
            let n = base + i, x = (i % cols)*w, y = height - (i / cols + 1)*h
            var row: [String: Any] = ["id": n, "path": paths[n], "sheet": page, "readable": false]
            var label = String(format: "%03d", n)
            if let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: paths[n]) as CFURL, nil),
               let photo = CGImageSourceCreateThumbnailAtIndex(src, 0, thumbOptions) {
                let meta = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any]
                let exif = meta?[kCGImagePropertyExifDictionary] as? [CFString: Any]
                if let taken = exif?[kCGImagePropertyExifDateTimeOriginal] as? String { row["taken"] = taken }
                let rotated = (meta?[kCGImagePropertyOrientation] as? Int ?? 1) >= 5
                if let a = meta?[kCGImagePropertyPixelWidth] as? Int,
                   let b = meta?[kCGImagePropertyPixelHeight] as? Int {
                    let (mw, mh) = rotated ? (b, a) : (a, b)
                    row["width"] = mw
                    row["height"] = mh
                    label += "    \(mw) × \(mh)"
                }
                let scale = min(CGFloat(w-4) / CGFloat(photo.width), CGFloat(h-labelHeight-4) / CGFloat(photo.height))
                let tw = CGFloat(photo.width) * scale, th = CGFloat(photo.height) * scale
                canvas.draw(photo, in: CGRect(x: CGFloat(x)+(CGFloat(w)-tw)/2,
                    y: CGFloat(y+labelHeight)+(CGFloat(h-labelHeight)-th)/2, width: tw, height: th))
                row["readable"] = true
            } else {
                bad += 1
                label += "    UNREADABLE"
            }
            let title = NSAttributedString(string: label, attributes: [.font: font, .foregroundColor: NSColor.white])
            canvas.textPosition = CGPoint(x: x+6, y: y+5)
            CTLineDraw(CTLineCreateWithAttributedString(title), canvas)
            records.append(row)
        }
    }
    guard let outputImage = canvas.makeImage(),
          let jpeg = NSBitmapImageRep(cgImage: outputImage).representation(using: .jpeg,
            properties: [.compressionFactor: 0.88]) else { fail("cannot encode \(page)") }
    try jpeg.write(to: output.appendingPathComponent(page), options: .withoutOverwriting)
}
let manifest: [String: Any] = ["song": song.path, "seconds": seconds, "photos": records, "unreadable": bad]
try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
    .write(to: output.appendingPathComponent("manifest.json"), options: .withoutOverwriting)
print("\(seconds) s, \(paths.count - bad) readable photos, \(bad) unreadable, \((paths.count+perPage-1)/perPage) contact sheets")
if bad == paths.count { fail("no readable photos") }
