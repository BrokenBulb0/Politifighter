// Frame renderer for hosts where graphical processes are unavailable.
// Build with swiftc tools/render.swift -o /tmp/pf-render and run from the repo root.
import Foundation
import CoreGraphics
import CoreText
import ImageIO
import JavaScriptCore

let vm = JSContext()!
vm.exceptionHandler = { _, err in
    print("JS",err!.toString()!,err!.forProperty("stack")?.toString() ?? "")
    exit(2)
}
let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
for item in ["builds/web/bundle.js","tools/showcase.js"] {
    let url = root.appendingPathComponent(item)
    _ = vm.evaluateScript(try String(contentsOf:url,encoding:.utf8),withSourceURL:url)
}
let assets = vm.evaluateScript("PF_ASSETS.images")!.toDictionary() as! [String:String]
var art:[String:CGImage] = [:]
for (name,file) in assets {
    let source = CGImageSourceCreateWithURL(root.appendingPathComponent(file) as CFURL,nil)!
    art[name] = CGImageSourceCreateImageAtIndex(source,0,[kCGImageSourceShouldCacheImmediately:true] as CFDictionary)!
}
let space = CGColorSpaceCreateDeviceRGB()
let faceURL=root.appendingPathComponent("assets/ui/Cabildo.ttf")
let cabildo=CGFont(CGDataProvider(url:faceURL as CFURL)!)!
var fonts:[String:CTFont] = [:]
var colors:[String:CGColor] = [:]
func color(_ s:String) -> CGColor {
    if let c=colors[s] {return c}
    let rgb = UInt32(s.dropFirst(),radix:16)!
    let c = CGColor(red:CGFloat(rgb >> 16)/255,green:CGFloat(rgb >> 8 & 255)/255,blue:CGFloat(rgb & 255)/255,alpha:1)
    colors[s]=c
    return c
}
func render(_ frame:[Any],scale:Int=2) -> CGImage {
    let margin = (frame[0] as! NSNumber).intValue
    let w = (640+margin*2)*scale, h = 360*scale
    let c = CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:4*w,space:space,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.interpolationQuality = .none
    c.translateBy(x:CGFloat(margin*scale),y:CGFloat(h))
    c.scaleBy(x:CGFloat(scale),y:-CGFloat(scale))
    c.setLineJoin(.round)
    for op in frame.dropFirst() {
        let a = op as! [Any]
        func n(_ i:Int,_ fallback:Double = 0) -> CGFloat {
            CGFloat((i<a.count ? (a[i] as? NSNumber)?.doubleValue : nil) ?? fallback)
        }
        func paint(_ i:Int) {
            let col=color(a[i] as! String)
            c.setFillColor(col);c.setStrokeColor(col);c.setAlpha(n(i+1,1))
        }
        if a[0] as? String == "lens" {
            if n(1) == 1 {
                c.restoreGState()
            } else {
                c.saveGState()
                c.translateBy(x:n(2),y:n(3))
                c.scaleBy(x:n(1),y:n(1))
                c.translateBy(x:-n(2),y:-n(3))
            }
            continue
        }
        c.saveGState()
        switch a[0] as! String {
        case "box":
            paint(5)
            c.fill(CGRect(x:n(1),y:n(2),width:n(3),height:n(4)))
        case "edge":
            paint(6);c.setLineWidth(n(5))
            c.move(to:CGPoint(x:n(1),y:n(2)));c.addLine(to:CGPoint(x:n(3),y:n(4)));c.strokePath()
        case "ring":
            paint(5);c.setLineWidth(n(4))
            c.strokeEllipse(in:CGRect(x:n(1)-n(3),y:n(2)-n(3),width:n(3)*2,height:n(3)*2))
        case "oval":
            paint(5);c.fillEllipse(in:CGRect(x:n(1)-n(3),y:n(2)-n(4),width:n(3)*2,height:n(4)*2))
        case "poly":
            paint(2)
            let xy = a[1] as! [NSNumber]
            for i in stride(from:0,to:xy.count,by:2) {
                let pt = CGPoint(x:xy[i].doubleValue,y:xy[i+1].doubleValue)
                if i==0 { c.move(to:pt) } else { c.addLine(to:pt) }
            }
            c.closePath(); c.fillPath()
        case "image":
            c.setAlpha(n(8,1))
            let rect = a[2] as! [NSNumber]
            var img=art[a[1] as! String]!
            if !rect.isEmpty {
                img=img.cropping(to:CGRect(x:rect[0].doubleValue,y:rect[1].doubleValue,width:rect[2].doubleValue,height:rect[3].doubleValue))!
            }
            let flip=n(7) != 0
            c.translateBy(x:n(3)+(flip ? n(5):0),y:n(4)+n(6))
            c.scaleBy(x:flip ? -1:1,y:-1)
            c.draw(img,in:CGRect(x:0,y:0,width:n(5),height:n(6)))
        case "label":
            let fg = color(a[5] as! String)
            let size=n(4),align=n(6),maxWidth=n(7),style=n(8)
            let display = style>=3
            let fontName = display ? "CabildoPF" : (style>0 ? "HelveticaNeue-CondensedBlack" : "HelveticaNeue-Bold")
            let k = fontName+String(Double(size))
            if fonts[k]==nil {fonts[k]=display ? CTFontCreateWithGraphicsFont(cabildo,size,nil,nil) : CTFontCreateWithName(fontName as CFString,size,nil)}
            let font = fonts[k]!
            let str=a[1] as! String
            let attributes=[kCTFontAttributeName as String: font as Any, kCTForegroundColorFromContextAttributeName as String:true] as CFDictionary
            let line=CTLineCreateWithAttributedString(CFAttributedStringCreate(nil,str as CFString,attributes))
            let width=CGFloat(CTLineGetTypographicBounds(line,nil,nil,nil))
            let frac=maxWidth>0 && width>maxWidth ? maxWidth/width : 1
            c.translateBy(x:n(2)-(align+1)*0.5*width*frac,y:n(3)+size*(display ? 0.408:0.36))
            c.scaleBy(x:frac,y:-1)
            c.textMatrix = CGAffineTransform(a:1,b:0,c:style>0 && !display ? 0.15:0,d:1,tx:0,ty:0)
            c.textPosition = .zero
            if style==2 || style==4 {
                c.setTextDrawingMode(.stroke);c.setLineWidth(max(size*0.18,2.5))
                c.setStrokeColor(color("#0b0c21"));CTLineDraw(line,c)
                c.textPosition = .zero
            }
            c.setFillColor(fg);c.setTextDrawingMode(.fill);CTLineDraw(line,c)
        default: fatalError("Unknown drawing operation")
        }
        c.restoreGState()
    }
    return c.makeImage()!
}
let output = URL(fileURLWithPath:ProcessInfo.processInfo.environment["PF_OUT"] ?? "docs/qa",isDirectory:true)
try FileManager.default.createDirectory(at:output,withIntermediateDirectories:true)
func save(_ name:String,_ img:CGImage){
    let url=output.appendingPathComponent(name+".png")
    let dest=CGImageDestinationCreateWithURL(url as CFURL,"public.png" as CFString,1,nil)!
    CGImageDestinationAddImage(dest,img,nil)
    precondition(CGImageDestinationFinalize(dest))
}
if CommandLine.arguments.contains("--capture") {
    let tick=vm.objectForKeyedSubscript("videoFrame")!
    let file=FileHandle.standardOutput
    for n in 0..<900 {
        autoreleasepool {
            let frame=tick.call(withArguments:[n])!.toArray()!
            let pic=render(frame)
            precondition(pic.width==1280 && pic.height==720 && pic.bytesPerRow==1280*4)
            let bytes=pic.dataProvider!.data!
            file.write(bytes as Data)
        }
    }
    exit(0)
}
for name in CommandLine.arguments.dropFirst(){
    let frame=vm.objectForKeyedSubscript("scene")!.call(withArguments:[name])!.toArray()!
    let pic=render(frame)
    save(name,pic)
    print(name,frame.count-1,pic.width,pic.height)
}
