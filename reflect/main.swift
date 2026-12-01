import SwiftUI
@_spi(Reflection) import Swift

func describe(_ mangled: String) {
    guard let t = _typeByName(mangled) else { print("NOT FOUND \(mangled)"); return }
    print("== \(mangled) -> \(t)")
    func sz<T>(_: T.Type) -> (Int, Int, Int) { (MemoryLayout<T>.size, MemoryLayout<T>.stride, MemoryLayout<T>.alignment) }
    print("   size/stride/align:", _openExistential(t, do: sz))
    _ = _forEachField(of: t, options: [.classType]) { name, offset, ftype, kind in
        print("   field \(String(cString: name)) @\(offset): \(ftype)"); return true
    }
    _ = _forEachField(of: t, options: []) { name, offset, ftype, kind in
        print("   field(v) \(String(cString: name)) @\(offset): \(ftype)"); return true
    }
}

// Enum cases: build each tag with the value witness table and let Mirror name it.
func enumCases(_ mangled: String) {
    guard let t = _typeByName(mangled) else { print("NOT FOUND \(mangled)"); return }
    func run<T>(_: T.Type) {
        let p = UnsafeMutablePointer<T>.allocate(capacity: 1)
        let raw = UnsafeMutableRawPointer(p)
        raw.initializeMemory(as: UInt8.self, repeating: 0, count: MemoryLayout<T>.size)
        let md = unsafeBitCast(T.self as Any.Type, to: UnsafeRawPointer.self)
        let vwt = md.load(fromByteOffset: -8, as: UnsafeRawPointer.self)
        // enum value witnesses: getEnumTag @0x58, destructiveProjectEnumData @0x60, destructiveInjectEnumTag @0x68
        typealias Inject = @convention(c) (UnsafeMutableRawPointer, UInt32, UnsafeRawPointer) -> Void
        let inject = unsafeBitCast(vwt.load(fromByteOffset: 0x68, as: UnsafeRawPointer.self), to: Inject.self)
        for tag in 0..<4 {
            raw.initializeMemory(as: UInt8.self, repeating: 0, count: MemoryLayout<T>.size)
            inject(raw, UInt32(tag), md)
            let m = Mirror(reflecting: p.pointee)
            print("   tag \(tag): \(String(describing: p.pointee).prefix(80)) children=\(m.children.map { "\($0.label ?? "_"): \(type(of: $0.value))" })")
        }
    }
    print("== enum \(mangled) size \(_openExistential(t, do: { (x: Any.Type) in 0 }))")
    _openExistential(t, do: run)
}

describe("7SwiftUI9LazyStateVySiG")
describe("7SwiftUI9LazyStateV7StorageOySi_G")
enumCases("7SwiftUI9LazyStateV7StorageOySi_G")
describe("7SwiftUI5StateVySiG")