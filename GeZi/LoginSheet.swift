import SwiftUI
import WebKit
import Combine

/// 在 App 内直接登录夸克 / UC 网页版，登录完成后自动抓 Cookie。
/// 抓的是整站 Cookie（含 __pus / __puus），写入设置后取直链就不再受游客限制。
struct LoginSheet: View {
    let pan: PanKind
    let onDone: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @StateObject private var catcher: CookieCatcher
    @State private var hint = "登录成功后会自动保存，然后关闭这一页"

    init(pan: PanKind, onDone: @escaping (String) -> Void) {
        self.pan = pan
        self.onDone = onDone
        _catcher = StateObject(wrappedValue: CookieCatcher(domain: pan == .uc ? "uc.cn" : "quark.cn"))
    }

    private var startURL: URL {
        URL(string: pan == .uc ? "https://drive.uc.cn/" : "https://pan.quark.cn/")!
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 12))
                    Text(hint)
                        .font(.system(size: 12))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(Theme.ink3)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Theme.brandSoft)

                WebLoginView(url: startURL)
            }
            .navigationTitle(pan == .uc ? "登录 UC 网盘" : "登录夸克")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if let text = catcher.cookieText {
                        Button("保存并关闭") {
                            onDone(text)
                            dismiss()
                        }
                        .fontWeight(.semibold)
                    }
                }
            }
            .onReceive(catcher.$cookieText) { text in
                if text != nil {
                    hint = "已经拿到登录 Cookie，点右上角「保存并关闭」"
                }
            }
        }
    }
}

private struct WebLoginView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        let web = WKWebView(frame: .zero, configuration: config)
        web.allowsBackForwardNavigationGestures = true
        web.load(URLRequest(url: url))
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {}
}

final class CookieCatcher: ObservableObject {
    @Published var cookieText: String?

    private let domain: String
    private var timer: Timer?

    init(domain: String) {
        self.domain = domain
        start()
    }

    deinit {
        timer?.invalidate()
    }

    private func start() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.sniff()
        }
    }

    private func sniff() {
        WKWebsiteDataStore.default().httpCookieStore.getAllCookies { [weak self] cookies in
            guard let self = self else { return }
            if self.cookieText != nil { return }
            let scoped = cookies.filter { $0.domain.contains(self.domain) }
            let hasCredential = scoped.contains { ($0.name == "__puus" || $0.name == "__pus") && !$0.value.isEmpty }
            guard hasCredential else { return }
            let text = scoped
                .map { "\($0.name)=\($0.value)" }
                .joined(separator: "; ")
            DispatchQueue.main.async {
                self.cookieText = text
            }
        }
    }
}
