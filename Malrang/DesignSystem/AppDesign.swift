import CoreText
import SwiftUI

extension Color {
    /// 기존 호출부의 호환 이름. 공통 UI 역할은 MIB로 연결하고 장식·콘텐츠 색은 유지한다.
    enum a {
        static let paper = Color.mib.bg.screen
        static let card = Color.mib.bg.surface
        static let brown = Color.mib.text.primary
        static let line = Color.mib.line.default
        static let soft = Color.mib.text.secondary
        static let cream = Color(uiColor: Palette.uiColor(AppColor.brand.cream))
        static let creamText = Color.mib.text.onPrimary
        static let pink = Color(uiColor: Palette.uiColor(AppColor.brand.pink))
        static let pinkLight = Color(uiColor: Palette.uiColor(AppColor.brand.pinkLight))
        static let blue = Color(uiColor: Palette.uiColor(AppColor.brand.blue))
        static let blueLight = Color(uiColor: Palette.uiColor(AppColor.brand.blueLight))
        static let yellow = Color(uiColor: Palette.uiColor(AppColor.brand.yellow))
        static let yellowLight = Color(uiColor: Palette.uiColor(AppColor.brand.yellowLight))
        static let mint = Color(uiColor: Palette.uiColor(AppColor.brand.mint))
        static let danger = Color("danger")
        static let dangerLine = Color(uiColor: Palette.uiColor(AppColor.brand.dangerLine))
        static let dangerFill = Color(uiColor: Palette.uiColor(AppColor.brand.dangerFill))
    }
}

extension Font {
    /// UIAppFonts에 선언된 글꼴은 iOS가 등록한다. 나머지만 프로세스당 한 번 등록한다.
    private static let registerBundledFonts: Void = {
        let automaticFonts = Set(Bundle.main.object(forInfoDictionaryKey: "UIAppFonts") as? [String] ?? [])
        for ext in ["otf", "ttf"] {
            for url in Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: nil) ?? [] {
                guard !automaticFonts.contains(url.lastPathComponent) else { continue }
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }()

    static func registerCustomFonts() {
        _ = registerBundledFonts
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.titleTextAttributes = [.font: UIFont(name: "Pretendard-SemiBold", size: 28) ?? UIFont.systemFont(ofSize: 28)]
        appearance.largeTitleTextAttributes = [.font: UIFont(name: "Pretendard-Bold", size: 34) ?? UIFont.systemFont(ofSize: 34)]
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance

        // Keep iOS tab navigation, accessibility and automatic hiding; use the Figma line icons
        // and frosted surface instead of the default filled SF Symbols.
        let tabs = UITabBarAppearance()
        tabs.configureWithDefaultBackground()
        tabs.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialLight)
        tabs.backgroundColor = UIColor(Color.mib.bg.surface).withAlphaComponent(0.9)
        tabs.shadowColor = UIColor(Color.mib.line.default)
        let tabFont = UIFont(name: "Pretendard-Medium", size: 13) ?? .systemFont(ofSize: 13, weight: .medium)
        for layout in [tabs.stackedLayoutAppearance, tabs.inlineLayoutAppearance, tabs.compactInlineLayoutAppearance] {
            for state in [layout.normal, layout.selected] {
                state.iconColor = UIColor(Color.mib.text.primary)
                state.titleTextAttributes = [.font: tabFont, .foregroundColor: UIColor(Color.mib.text.primary)]
            }
        }
        UITabBar.appearance().standardAppearance = tabs
        UITabBar.appearance().scrollEdgeAppearance = tabs
        UITabBar.appearance().tintColor = UIColor(Color.mib.text.primary)
        UITabBar.appearance().unselectedItemTintColor = UIColor(Color.mib.text.secondary)
    }
}

enum Pretendard: String {
    case regular = "Regular", medium = "Medium", semiBold = "SemiBold", bold = "Bold", black = "Black"
}

extension View {
    /// 공통 본문 글꼴(Pretendard).
    func pretendard(_ weight: Pretendard, _ size: CGFloat, tracking: CGFloat = 0) -> some View {
        font(.custom("Pretendard-\(weight.rawValue)", size: size, relativeTo: .body))
            .tracking(tracking)
            .fontDesign(nil)
    }

    /// 영어로만 구성된 화면 로고용 제목. 혼합 제목은 CozyTitleText를 사용한다.
    func notCliche(_ size: CGFloat, relativeTo style: Font.TextStyle) -> some View {
        font(.custom("GmarketSansTTFMedium", size: size, relativeTo: style))
            .fontDesign(nil)
    }

}

/// 회색 화면 바탕.
struct AppBackground: View {
    var body: some View {
        FlowDesign.canvas
            .ignoresSafeArea()
    }
}

/// 공통 Pretendard 본문을 쓴다.
struct AppFont: ViewModifier {
    let style: Font.TextStyle
    var weight: Pretendard?

    private var size: CGFloat {
        switch style {
        case .largeTitle: 34
        case .title: 28
        case .title2: 22
        case .title3: 20
        case .headline: 17
        case .body: 17
        case .callout: 16
        case .subheadline: 15
        case .footnote: 13
        case .caption: 12
        default: 11
        }
    }

    private var defaultWeight: Pretendard { style == .headline ? .bold : .regular }

    func body(content: Content) -> some View {
            content
                .font(.custom("Pretendard-\((weight ?? defaultWeight).rawValue)", size: size, relativeTo: style))
                .fontDesign(nil)
    }
}

extension Pretendard {
    var systemWeight: Font.Weight {
        switch self {
        case .regular: .regular
        case .medium: .medium
        case .semiBold: .semibold
        case .bold: .bold
        case .black: .black
        }
    }
}

extension View {
    func appFont(_ style: Font.TextStyle, _ weight: Pretendard? = nil) -> some View {
        modifier(AppFont(style: style, weight: weight))
    }

    /// 홈과 같은 글래스 탭바. 종이 배경에서는 갈색 라벨로 대비를 유지한다.
    func cozyTabBar() -> some View {
        modifier(CozyTabBarModifier())
    }
}

private struct CozyTabBarModifier: ViewModifier {
    func body(content: Content) -> some View {
        content.toolbar(.hidden, for: .tabBar)
    }
}
