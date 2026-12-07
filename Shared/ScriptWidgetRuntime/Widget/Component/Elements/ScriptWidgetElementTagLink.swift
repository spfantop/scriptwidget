//
//  ScriptWidgetElementTagLink.swift
//  ScriptWidget
//
//  Created by everettjf on 2021/4/12.
//

import SwiftUI
#if os(macOS)
import AppIntents
import AppKit

@available(macOS 14.0, *)
struct OpenWidgetWebsiteIntent: AppIntent {
    static var title: LocalizedStringResource = "Open Widget Website"
    static var isDiscoverable: Bool { false }
    static var openAppWhenRun: Bool { false }

    @Parameter(title: "Website") var website: URL

    init() {}
    init(_ url: URL) { website = url }

    static func accepts(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased() else { return false }
        return ["http", "https"].contains(scheme) && url.host != nil && url.user == nil && url.password == nil
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        guard Self.accepts(website) else { throw URLError(.badURL) }
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        _ = try await NSWorkspace.shared.open(website, configuration: configuration)
        return .result()
    }
}
#endif


struct ScriptWidgetElementTagLink {
    
    static func buildView(_ element: ScriptWidgetRuntimeElement, _ context: ScriptWidgetElementContext) -> AnyView {
        
        return AnyView(ScriptWidgetElementTagLink.buildVStack(
            element: element,
            context: context
        ))
    }
    
    @ViewBuilder static func buildVStack(element: ScriptWidgetRuntimeElement, context: ScriptWidgetElementContext) -> some View {
        let url = getDestination("url", element)
        #if os(macOS)
        if #available(macOS 14.0, *), context.isWidgetPresentation, OpenWidgetWebsiteIntent.accepts(url) {
            Button(intent: OpenWidgetWebsiteIntent(url)) {
                label(element, context).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .modifier(ScriptWidgetAttributeGeneralModifier(element, context))
        } else {
            ordinaryLink(url, element, context)
        }
        #else
        ordinaryLink(url, element, context)
        #endif
    }

    private static func ordinaryLink(_ url: URL, _ element: ScriptWidgetRuntimeElement, _ context: ScriptWidgetElementContext) -> some View {
        Link(destination: url) { label(element, context) }
            .buttonStyle(.plain)
            .modifier(ScriptWidgetAttributeGeneralModifier(element, context))
    }

    private static func label(_ element: ScriptWidgetRuntimeElement, _ context: ScriptWidgetElementContext) -> some View {
        ForEach(element.childrenAsElements()) { item -> AnyView in
            ScriptWidgetElementView.buildView(element: item, context: context)
        }
    }

    static func getDestination(_ attrName: String, _ element: ScriptWidgetRuntimeElement) -> URL {
        
        guard let urlString = element.getPropString(attrName) else {
            return kDeepLinkDefaultURL
        }
        
        guard let url = URL(string: urlString) else {
            return kDeepLinkDefaultURL
        }
        
        return url
    }
    
}
struct ScriptWidgetElementTagLinkSample: View {
    var body: some View {
        VStack {
            Link(destination: URL(string: "widget-deeplink://standingsAAA")!) {
                Text("Link Test1")
                Text("Link Test2")
            }
            Link(destination: URL(string: "widget-deeplink://standingsBBB")!) {
                VStack {
                    Text("Link Test3")
                    Text("Link Test4")
                }
            }
            Link("Hello", destination: URL(string: "widget-deeplink://standingsBBB")!)
        }
    }
}

struct ScriptWidgetElementTagLinkSample_Previews: PreviewProvider {
    static var previews: some View {
        ScriptWidgetElementTagLinkSample()
    }
}
