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
#if canImport(UIKit)
import UIKit

// Bodies for UIKit's iOS 17 resource initializers (entry points are in stubs.s).
// The initializer consumes its ColorResource/ImageResource argument, so take ownership with move().
@_cdecl("b43_uicolor_resource")
public func b43UIColorResource(_ p: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
    let r = p.assumingMemoryBound(to: ColorResource.self).move()
    let c = UIColor(named: r.name, in: r.bundle, compatibleWith: nil) ?? UIColor.clear
    return Unmanaged.passRetained(c).toOpaque()
}

@_cdecl("b43_uiimage_resource")
public func b43UIImageResource(_ p: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer {
    let r = p.assumingMemoryBound(to: ImageResource.self).move()
    let i = UIImage(named: r.name, in: r.bundle, compatibleWith: nil) ?? UIImage()
    return Unmanaged.passRetained(i).toOpaque()
}
#endif