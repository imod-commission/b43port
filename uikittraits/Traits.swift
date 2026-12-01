// Back-deployed iOS 17 UIKit trait-definition types. Built with -module-name UIKit so the
// mangled names match what the app imports. No imports: only the Swift stdlib is used.

public protocol UITraitDefinition {
    associatedtype Value
    static var defaultValue: Value { get }
    static var identifier: String { get }
    static var name: String { get }
    static var affectsColorAppearance: Bool { get }
}

public struct UITraitHorizontalSizeClass: UITraitDefinition {
    public static var defaultValue: Int { 0 }
    public static var identifier: String { "UITraitHorizontalSizeClass" }
    public static var name: String { "HorizontalSizeClass" }
    public static var affectsColorAppearance: Bool { false }
}

public struct UITraitVerticalSizeClass: UITraitDefinition {
    public static var defaultValue: Int { 0 }
    public static var identifier: String { "UITraitVerticalSizeClass" }
    public static var name: String { "VerticalSizeClass" }
    public static var affectsColorAppearance: Bool { false }
}

public struct UITraitUserInterfaceStyle: UITraitDefinition {
    public static var defaultValue: Int { 0 }
    public static var identifier: String { "UITraitUserInterfaceStyle" }
    public static var name: String { "UserInterfaceStyle" }
    public static var affectsColorAppearance: Bool { true }
}

public struct UITraitDisplayScale: UITraitDefinition {
    public static var defaultValue: Double { 0 }
    public static var identifier: String { "UITraitDisplayScale" }
    public static var name: String { "DisplayScale" }
    public static var affectsColorAppearance: Bool { false }
}