import SwiftUI
import WebKit

struct ContentView: View {
    @State private var textFieldValue: String = ""
    @State private var selection: Int = 0
    @State public var presentationMode: UIModalPresentationStyle = .fullScreen
    
    var htmlString : String = ""
 
    // Default spacing for different element types
    var defaultPadding = 20.0
    var mediumPadding = 10.0
    var narrowPadding = 5.0
    var pickerPadding = 100.0
    var pickerScale = 0.8
    var defaultHeaderPadding = -5.0
    
    // Define default settings for the configuration options
    
        // Container Settings
        @State public var showCloseButton = true
    
        // Options for CardUpdatr
            // Config
            @State private var topSites: String = "spotify.com,statefarm.com,starbucks.com"
            @State public var merchantSiteTags: String = "prod"
    
            // User
    
    
            // Style
            @State public var showDropShadow: Bool = false
            @State public var borderColor: String = "#FF9500"
            @State public var buttonColor: String = "#FF9500"
            @State public var landingPageURL: String = ""
    
    
        
    var body: some View {
        VStack {
            VStack(alignment: .center) {
                Text("CardUpdatr")
                    .font(.title)
                    .fontWeight(.bold)
                Text("Overlay Examples")
                    .font(.subheadline)
                    .fontWeight(.bold)
            }
            .padding(.top, 0) // Removes top spacing
            .padding(defaultPadding * 2)
            
                var disableCloseButtonToggle: Bool {
                    presentationMode == .overCurrentContext
                }
                
                VStack() {
                    Text("WebKit PresentationMode")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, defaultPadding)
                        .padding(.horizontal, defaultPadding)
                    
                    Picker(selection: $presentationMode, label: Text("")) {
                        Text(".popover").tag(UIModalPresentationStyle.fullScreen)
                        Text(".overCurrentContext").tag(UIModalPresentationStyle.overCurrentContext)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.top, defaultHeaderPadding)
                    .padding(.horizontal, defaultPadding)
                    .onChange(of: presentationMode) { newValue in
                        showCloseButton = true
                    }
                    
                    HStack(alignment: .center) {
                        Toggle(isOn: $showCloseButton) {
                            Text("Show Toolbar?")
                                .font(.callout)
                                .fontWeight(.bold)
                        }
                        .pickerStyle(InlinePickerStyle())
                        .disabled(disableCloseButtonToggle) // Disable the toggle based on computed property
                    }
                    .padding(.top, narrowPadding)
                    .padding(.horizontal, pickerPadding)
                    .scaleEffect(pickerScale)
                    
                }
                
                Button(action: {
                    let htmlString = generateCardUpdatrURL(topSites: topSites, merchantSiteTags: merchantSiteTags, buttonColor: buttonColor, borderColor: borderColor, showCloseButton: showCloseButton)
                    
                    let webView = WKWebView()
                    webView.isInspectable = true
                    webView.loadHTMLString(htmlString, baseURL: URL(string: "https://acmecu.ss01.cardupdatr.app/"))

// presentation mode set via UIModalPresentationStyle set to .popover shows the underling app that loaded CardUpdatr

                    if presentationMode == UIModalPresentationStyle.fullScreen {
                        let hostingController = UIHostingController(rootView: WebViewContainer(webView: webView, showCloseButton: showCloseButton, buttonColor: buttonColor))
                        hostingController.modalPresentationStyle = .popover
                        
                        if let windowScene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
                            if let window = windowScene.windows.first(where: { $0.isKeyWindow }) {
                                window.rootViewController?.present(hostingController, animated: true, completion: nil)
                            }
                        }
                        
// presentation mode set via UIModalPresentationStyle set to .overCurrentContext, and then set to the maximum size of the phone's screen
                        
                    } else if presentationMode == UIModalPresentationStyle.overCurrentContext {
                        let hostingController = UIHostingController(rootView: WebViewContainer(webView: webView, showCloseButton: showCloseButton, buttonColor: buttonColor))
                        hostingController.modalPresentationStyle = .overCurrentContext
                        
                        if let windowScene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
                            if let window = windowScene.windows.first(where: { $0.isKeyWindow }) {
                                window.rootViewController?.present(hostingController, animated: true, completion: nil)
                            }
                        }
                    }
                }) {
                    Text("Launch WKWebview")
                        .foregroundColor(.white)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 24)
                        .background(Color.blue)
                        .cornerRadius(6)
                }
                Spacer()
        } // Primary VStack
    } // Body
} // ContentView Struct


struct WebView: UIViewRepresentable {
    let htmlString: String
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        let baseURL = URL(string: "https://acmecu.ss01.cardupdatr.app/")
        uiView.loadHTMLString(htmlString, baseURL: baseURL)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, WKNavigationDelegate, UIScrollViewDelegate {
        func scrollViewWillBeginZooming(_ scrollView: UIScrollView, with view: UIView?) {
            scrollView.maximumZoomScale = 1.0
            scrollView.minimumZoomScale = 1.0
        }
    }
    
}


struct WebViewContainer: UIViewControllerRepresentable {
    var webView: WKWebView
    var showCloseButton: Bool = true
    var buttonColor: String
    
    func makeUIViewController(context: Context) -> UIViewController {
        let viewController = UIViewController()
        viewController.view = webView
        
        if showCloseButton {
            let buttonTitleColor = UIColor(hex: buttonColor)
            let doneButton = UIBarButtonItem(title: "Close", style: .plain, target: context.coordinator, action: #selector(Coordinator.dismiss))
            doneButton.tintColor = buttonTitleColor

            let toolbar = UIToolbar(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 44))
            toolbar.items = [UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil), doneButton]
            viewController.view.addSubview(toolbar)
            
            // Set the toolbar tint color to a lighter version of the button color
            let lighterTintColor = buttonTitleColor.withAlphaComponent(0.2)
            toolbar.tintColor = lighterTintColor
        }
        return viewController
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // No need to update the view controller
    }
    
    func makeCoordinator() -> Coordinator {
        return Coordinator(self)
    }
    
    class Coordinator: NSObject {
        var parent: WebViewContainer
        
        init(_ parent: WebViewContainer) {
            self.parent = parent
        }

        @objc func dismiss() {
            parent.webView.stopLoading()
            parent.webView.configuration.userContentController.removeScriptMessageHandler(forName: "callbackHandler")
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            UIApplication.shared.windows.first?.rootViewController?.dismiss(animated: true, completion: nil)
        }
    }
}


func generateCardUpdatrURL(topSites: String, merchantSiteTags: String, buttonColor: String, borderColor: String, showCloseButton: Bool) -> String {
    var closeButtonHeight = "40px"
    
    let jsonString = """
        {
            "config": {
                "app_container_id": "cardupdatr-frame",
                "hostname": "https://acmecu.ss01.cardupdatr.app/",
                "top_sites": ["\(topSites)"],
                "merchant_site_tags": ["\(merchantSiteTags)"]
            },
            "style": {
                "button_color": "\(buttonColor)",
                "border_color": "\(borderColor)"
            }
        }
    """
    if showCloseButton {
            closeButtonHeight = "42px"
        } else {
            closeButtonHeight = "0px"
    }

    let startingHTML = """
        <html>
            <head>
                <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=no">
                <script src="https://acmecu.ss01.cardupdatr.app/cardupdatr-client-v2.js"></script>
            </head>
            <body>
                <!-- Empty div to initialize the iFrame which loads CardUpdatr. -->
                <div class="cardupdatr-frame" id="cardupdatr-frame"></div>
                <script>
                    window.embedCardUpdatr(settings = \(jsonString));
                </script>
            </body>
        </html>
    """
    
    return startingHTML
}

extension UIColor {
    convenience init(hex: String) {
        var hexString = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()

        if hexString.hasPrefix("#") {
            hexString.remove(at: hexString.startIndex)
        }

        var rgbValue: UInt64 = 0
        Scanner(string: hexString).scanHexInt64(&rgbValue)

        let red = CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgbValue & 0x0000FF) / 255.0

        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}


