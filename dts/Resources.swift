import Foundation

// Back-deployed stand-ins for the iOS 17 DeveloperToolsSupport resource types.
public struct ColorResource: Hashable, Sendable {
    public let name: String
    public let bundle: Bundle
    public init(name: String, bundle: Bundle) {
        self.name = name
        self.bundle = bundle
    }
    public static func == (lhs: ColorResource, rhs: ColorResource) -> Bool {
        lhs.name == rhs.name && lhs.bundle == rhs.bundle
    }
    public func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(bundle)
    }
}

public struct ImageResource: Hashable, Sendable {
    public let name: String
    public let bundle: Bundle
    public init(name: String, bundle: Bundle) {
        self.name = name
        self.bundle = bundle
    }
    public static func == (lhs: ImageResource, rhs: ImageResource) -> Bool {
        lhs.name == rhs.name && lhs.bundle == rhs.bundle
    }
    public func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(bundle)
    }
}