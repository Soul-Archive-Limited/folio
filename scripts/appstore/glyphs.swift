import CoreText; import Foundation; import CoreGraphics
let url = URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL
CTFontManagerRegisterFontsForURL(url, .process, nil)
let desc = (CTFontManagerCreateFontDescriptorsFromURL(url) as! [CTFontDescriptor])[0]
let font = CTFontCreateWithFontDescriptor(desc, 1000, nil)
var out: [String: Any] = [:]
for word in CommandLine.arguments.dropFirst(2) {
  let line = CTLineCreateWithAttributedString(NSAttributedString(string: word, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]))
  var glyphs: [[String: Any]] = []
  for run in CTLineGetGlyphRuns(line) as! [CTRun] {
    let n = CTRunGetGlyphCount(run); var g = [CGGlyph](repeating: 0, count: n), p = [CGPoint](repeating: .zero, count: n)
    CTRunGetGlyphs(run, CFRange(), &g); CTRunGetPositions(run, CFRange(), &p)
    for i in 0..<n { guard let path = CTFontCreatePathForGlyph(font, g[i], nil) else { continue }
      var cmds: [[Any]] = []
      path.applyWithBlock { e in let q = e.pointee.points; func f(_ k: Int) -> [Double] { [Double(q[k].x), Double(q[k].y)] }
        switch e.pointee.type { case .moveToPoint: cmds.append(["M"] + f(0)); case .addLineToPoint: cmds.append(["L"] + f(0))
        case .addQuadCurveToPoint: cmds.append(["Q"] + f(0) + f(1)); case .addCurveToPoint: cmds.append(["C"] + f(0) + f(1) + f(2)); case .closeSubpath: cmds.append(["Z"]); @unknown default: break } }
      glyphs.append(["x": Double(p[i].x), "c": cmds]) } }
  out[word] = ["w": CTLineGetTypographicBounds(line, nil, nil, nil), "g": glyphs] }
print(String(data: try! JSONSerialization.data(withJSONObject: out), encoding: .utf8)!)
