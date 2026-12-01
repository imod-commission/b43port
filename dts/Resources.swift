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
import ObjectiveC

// Bodies for UIKit's iOS 17 resource initializers (entry points are in stubs.s).
// UIKit itself imports DeveloperToolsSupport, so UIKit is reached through the ObjC runtime.
// The initializer consumes its resource argument, so take ownership with move().
private typealias NamedFn = @convention(c) (AnyClass, Selector, NSString, Bundle, AnyObject?) -> Unmanaged<AnyObject>?
private typealias PlainFn = @convention(c) (AnyClass, Selector) -> Unmanaged<AnyObject>?

private func b43Named(_ clsName: String, _ selName: String, _ fallbackSel: String, _ name: String, _ bundle: Bundle) -> UnsafeMutableRawPointer? {
    guard let cls = NSClassFromString(clsName) else { return nil }
    var obj: AnyObject? = nil
    let sel = NSSelectorFromString(selName)
    if let m = class_getClassMethod(cls, sel) {
        let f = unsafeBitCast(method_getImplementation(m), to: NamedFn.self)
        obj = f(cls, sel, name as NSString, bundle, nil)?.takeUnretainedValue()
    }
    if obj == nil {
        let fs = NSSelectorFromString(fallbackSel)
        if let m = class_getClassMethod(cls, fs) {
            let f = unsafeBitCast(method_getImplementation(m), to: PlainFn.self)
            obj = f(cls, fs)?.takeUnretainedValue()
        }
    }
    guard let o = obj else { return nil }
    return Unmanaged.passRetained(o).toOpaque()
}

@_cdecl("b43_uicolor_resource")
public func b43UIColorResource(_ p: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer? {
    let r = p.assumingMemoryBound(to: ColorResource.self).move()
    return b43Named("UIColor", "colorNamed:inBundle:compatibleWithTraitCollection:", "clearColor", r.name, r.bundle)
}

@_cdecl("b43_uiimage_resource")
public func b43UIImageResource(_ p: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer? {
    let r = p.assumingMemoryBound(to: ImageResource.self).move()
    return b43Named("UIImage", "imageNamed:inBundle:compatibleWithTraitCollection:", "new", r.name, r.bundle)
}