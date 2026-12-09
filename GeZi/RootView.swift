import SwiftUI

struct RootView: View {
    @EnvironmentObject private var center: DownloadCenter
    @State private var tab = 0

    var body: some View {
        TabView(selection: $tab) {
            ParseView()
                .tabItem { Label("解析", systemImage: "link") }
                .tag(0)

            DownloadsView()
                .tabItem { Label("下载", systemImage: "arrow.down.circle") }
                .tag(1)

            LibraryView()
                .tabItem { Label("文件", systemImage: "folder") }
                .tag(2)

            SettingsView()
                .tabItem { Label("设置", systemImage: "gearshape") }
                .tag(3)
        }
    }
}
