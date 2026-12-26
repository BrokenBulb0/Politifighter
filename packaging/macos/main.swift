import AppKit
import JavaScriptCore
import WebKit

let gameRoot = Bundle.main.resourceURL!.appendingPathComponent("web", isDirectory:true)

// Exercise the shipped logic and resources even on a headless Mac.
if CommandLine.arguments.contains("--self-test") {
    let engine = JSContext()!
    engine.exceptionHandler = { _, error in
        print(error?.toString() ?? "Script error")
        exit(1)
    }
    let code = try String(contentsOf:gameRoot.appendingPathComponent("bundle.js"), encoding:.utf8)
    _ = engine.evaluateScript(code)
    let paths=engine.evaluateScript("Object.values(PF_ASSETS.images)")!.toArray() as! [String]
    for file in paths + ["runtime.js", "index.html"] {
        let url=gameRoot.appendingPathComponent(file)
        guard (try url.resourceValues(forKeys:[.fileSizeKey]).fileSize ?? 0) > 50 else {
            fatalError("Missing \(file)")
        }
    }
    let status=engine.evaluateScript("""
      (() => {
        const {app,commands:C,cpu}=PF;
        const g=app.create(PF_ASSETS.league,PF_ASSETS.atlas,false);
        app.start(g);
        const bot=cpu.init();
        for(let n=0;n<36000&&g.screen==='fight';n++)
          app.tick(g,cpu.choose(bot,g.s,g.db,0,1),0);
        if(g.screen!=='result'||g.cfg.history.length!==1)throw Error("No result");
        return JSON.stringify({ticks:g.s.ticks,score:g.s.points,assets:Object.keys(PF_ASSETS.images).length});
      })()
    """)!
    print("Politifighter · JavaScriptCore",status.toString()!)
    exit(0)
}

final class LocalGame:NSObject, NSApplicationDelegate, WKNavigationDelegate, NSWindowDelegate {
    private var window:NSWindow!
    private var surface:WKWebView!

    func applicationDidFinishLaunching(_ note:Notification){
        let menu=NSMenu(), rootItem=NSMenuItem()
        menu.addItem(rootItem)
        let app=NSMenu()
        app.addItem(withTitle:"Pantalla completa",action:#selector(NSWindow.toggleFullScreen(_:)),keyEquivalent:"f").keyEquivalentModifierMask=[.command,.control]
        app.addItem(.separator())
        app.addItem(withTitle:"Salir de Politifighter",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
        rootItem.submenu=app
        NSApp.mainMenu=menu
        let visible=NSScreen.main?.visibleFrame ?? NSRect(x:0,y:0,width:1280,height:800)
        let w=min(1280,visible.width*0.92,visible.height*1.52)
        let rect=NSRect(x:0,y:0,width:w,height:w*9/16)
        window=NSWindow(contentRect:rect,styleMask:[.titled,.resizable,.closable,.miniaturizable],backing:.buffered,defer:false)
        window.title="POLITIFIGHTER • Sesión extraordinaria"
        window.contentMinSize=NSSize(width:640,height:360)
        window.delegate=self
        window.backgroundColor=NSColor(calibratedRed:0.05,green:0.06,blue:0.15,alpha:1)
        let cfg=WKWebViewConfiguration()
        cfg.mediaTypesRequiringUserActionForPlayback=[]
        surface=WKWebView(frame:rect,configuration:cfg)
        surface.navigationDelegate=self
        surface.allowsBackForwardNavigationGestures=false
        window.contentView=surface
        window.center()
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(surface)
        NSApp.activate(ignoringOtherApps:true)
        surface.loadFileURL(gameRoot.appendingPathComponent("index.html"),allowingReadAccessTo:gameRoot)
    }
    func webView(_ webView:WKWebView, decidePolicyFor action:WKNavigationAction,decisionHandler:@escaping (WKNavigationActionPolicy)->Void){
        guard let url=action.request.url,url.isFileURL,url.standardizedFileURL.path.hasPrefix(gameRoot.standardizedFileURL.path+"/") else {
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }
    func windowDidResignKey(_ note:Notification){
        surface.evaluateJavaScript("window.dispatchEvent(new Event('blur'))")
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool {true}
}
let delegate=LocalGame()
let application=NSApplication.shared
application.setActivationPolicy(.regular)
application.delegate=delegate
application.run()
