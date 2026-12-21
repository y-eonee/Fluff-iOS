import SwiftUI

/// November flow revisions: 1727:21870 / 1727:24810 / 1727:22870.
/// Kept separate from the original four-screen tokens used by room editing.
enum FlowDesign {
    static let canvas = Color(uiColor: Palette.uiColor(AppColor.flow.canvas))
    // Figma 2019:9651 / 1727:22610 share the room gradient's diagonal axis.
    static let profileBackground = RepresentativeGradient(
        stops: [.init(color: Color(uiColor: Palette.uiColor(AppColor.flow.profileStart)), location: 0),
                .init(color: Color(uiColor: Palette.uiColor(AppColor.flow.profileEnd)), location: 1)],
        transform: RepresentativeGradients.roomBackground.transform, opacity: 1)
    static let completionBackground = RepresentativeGradient(
        stops: [.init(color: Color(uiColor: Palette.uiColor(AppColor.flow.completionStart)), location: 0),
                .init(color: Color(uiColor: Palette.uiColor(AppColor.flow.completionEnd)), location: 0.9697805643081665)],
        transform: RepresentativeGradients.roomBackground.transform, opacity: 1)
    static let headerHeight: CGFloat = 60
    static let header = Color(uiColor: Palette.uiColor(AppColor.flow.header))
    static let blue = Color(uiColor: Palette.uiColor(AppColor.flow.blue))
    static let lightBlue = Color(uiColor: Palette.uiColor(AppColor.flow.lightBlue))
    static let selectionBorder = Color(uiColor: Palette.uiColor(AppColor.flow.selectionBorder))
    static let selected = LinearGradient(colors: [Color(uiColor: Palette.uiColor(AppColor.flow.selectedStart)), Color(uiColor: Palette.uiColor(AppColor.flow.selectedEnd))], startPoint: .top, endPoint: .bottom)
    static let action = LinearGradient(stops: [.init(color: Color(uiColor: Palette.uiColor(AppColor.flow.actionStart)), location: 0.32171), .init(color: Color(uiColor: Palette.uiColor(AppColor.flow.actionEnd)), location: 0.97364)], startPoint: .top, endPoint: .bottom)
    static let video = LinearGradient(stops: [.init(color: Color(uiColor: Palette.uiColor(AppColor.flow.videoStart)), location: 0), .init(color: Color(uiColor: Palette.uiColor(AppColor.flow.videoMiddle)), location: 0.27129), .init(color: Color(uiColor: Palette.uiColor(AppColor.flow.videoEnd)), location: 0.71429)], startPoint: .topLeading, endPoint: .bottomTrailing)
}

private struct UpdatedFlowDesignKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var updatedFlowDesign: Bool {
        get { self[UpdatedFlowDesignKey.self] }
        set { self[UpdatedFlowDesignKey.self] = newValue }
    }
}

extension View {
    func flowPageTitle(_ title: String, isVisible: Bool = true) -> some View {
        modifier(FlowPageTitle(title: title, isVisible: isVisible))
    }
}

private struct FlowPageTitle: ViewModifier {
    let title: String
    let isVisible: Bool
    @State private var navigationBarHeight: CGFloat = 44

    func body(content: Content) -> some View {
        content
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(title).pretendard(.semiBold, 19, tracking: -0.76)
                        .offset(y: 2)
                        .foregroundStyle(Color.rep4.c10).accessibilityAddTraits(.isHeader)
                }
            }
            // Preserve native back/close actions while matching custom 60pt headers.
            .safeAreaInset(edge: .top, spacing: 0) {
                if isVisible {
                    FlowDesign.header
                        .frame(height: max(0, FlowDesign.headerHeight - navigationBarHeight))
                        .background(FlowDesign.header.ignoresSafeArea(edges: [.top, .horizontal]))
                        .accessibilityHidden(true)
                }
            }
            .background(NavigationBarMeasurement(height: $navigationBarHeight))
            .environment(\.updatedFlowDesign, true)
    }
}

private struct NavigationBarMeasurement: UIViewControllerRepresentable {
    @Binding var height: CGFloat

    func makeUIViewController(context: Context) -> MeasurementController {
        let controller = MeasurementController()
        controller.onMeasure = { height = $0 }
        return controller
    }

    func updateUIViewController(_ controller: MeasurementController, context: Context) {
        controller.onMeasure = { height = $0 }
        controller.measure()
    }

    final class MeasurementController: UIViewController {
        var onMeasure: ((CGFloat) -> Void)?
        private var measuredHeight: CGFloat = 0

        override func loadView() {
            view = UIView()
            view.isUserInteractionEnabled = false
        }

        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            measure()
        }

        func measure() {
            guard let bar = navigationController?.navigationBar, !bar.isHidden,
                  bar.bounds.height > 0, bar.bounds.height != measuredHeight else { return }
            measuredHeight = bar.bounds.height
            let value = measuredHeight
            DispatchQueue.main.async { [weak self] in self?.onMeasure?(value) }
        }
    }
}

struct FlowHeader: View {
    let title: String
    var backLabel = "뒤로"
    var onBack: (() -> Void)? = nil
    @Environment(\.hasNoTopInset) private var hasNoTopInset
    var body: some View {
        Text(title).pretendard(.semiBold, 19, tracking: -0.76)
            .foregroundStyle(Color.rep4.c10)
            .frame(maxWidth: .infinity).frame(height: 44)
            .overlay(alignment: .leading) {
                if let onBack {
                    Button(action: onBack) {
                        D1Icon(name: "back").offset(y: 5).frame(width: 44, height: 44)
                    }.buttonStyle(.plain).accessibilityLabel(backLabel).padding(.leading, 18)
                }
            }
            .padding(.top, 2).frame(height: FlowDesign.headerHeight, alignment: .top)
            .padding(.top, hasNoTopInset ? Spacing.l : 0)
            .background(FlowDesign.header.ignoresSafeArea(edges: [.top, .horizontal]))
    }
}
