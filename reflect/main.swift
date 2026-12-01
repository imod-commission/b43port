import SwiftUI

struct FRM { var name: UnsafePointer<CChar>? = nil; var freeFunc: UnsafeRawPointer? = nil; var isStrong: Bool = false; var isVar: Bool = false }
@_silgen_name("swift_reflectionMirror_recursiveCount") func rCount(_: Any.Type) -> Int
@_silgen_name("swift_reflectionMirror_recursiveChildMetadata") func rChild(_: Any.Type, index: Int, fieldMetadata: UnsafeMutablePointer<FRM>) -> Any.Type
@_silgen_name("swift_reflectionMirror_recursiveChildOffset") func rOffset(_: Any.Type, index: Int) -> Int

func describe(_ mangled: String) {
    guard let t = _typeByName(mangled) else { print("NOT FOUND \(mangled)"); return }
    print("== \(mangled) -> \(t)")
    func sz<T>(_: T.Type) -> (Int, Int, Int) { (MemoryLayout<T>.size, MemoryLayout<T>.stride, MemoryLayout<T>.alignment) }
    print("   size/stride/align:", _openExistential(t, do: sz))
    let n = rCount(t)
    for i in 0..<n {
        var f = FRM()
        let ft = rChild(t, index: i, fieldMetadata: &f)
        let name = f.name.map { String(cString: $0) } ?? "?"
        print("   field \(i) \(name) @\(rOffset(t, index: i)) : \(ft) var=\(f.isVar)")
    }
}

func enumCases(_ mangled: String) {
    guard let t = _typeByName(mangled) else { print("NOT FOUND \(mangled)"); return }
    print("== enum \(mangled) -> \(t)")
    func run<T>(_: T.Type) {
        let size = MemoryLayout<T>.size
        print("   size/stride/align:", size, MemoryLayout<T>.stride, MemoryLayout<T>.alignment)
        let raw = UnsafeMutableRawPointer.allocate(byteCount: max(size, 16), alignment: 16)
        let md = unsafeBitCast(T.self as Any.Type, to: UnsafeRawPointer.self)
        let vwt = md.load(fromByteOffset: -8, as: UnsafeRawPointer.self)
        typealias Inject = @convention(c) (UnsafeMutableRawPointer, UInt32, UnsafeRawPointer) -> Void
        let inject = unsafeBitCast(vwt.load(fromByteOffset: 0x68, as: UnsafeRawPointer.self), to: Inject.self)
        // Only payload-less probing is safe with zeroed memory; payload cases show their payload type.
        for tag in 0..<3 {
            raw.initializeMemory(as: UInt8.self, repeating: 0, count: max(size, 16))
            inject(raw, UInt32(tag), md)
            let v = raw.assumingMemoryBound(to: T.self).pointee
            let m = Mirror(reflecting: v)
            print("   tag \(tag): children=\(m.children.map { "\($0.label ?? "_"): \(type(of: $0.value))" })")
        }
    }
    _openExistential(t, do: run)
}

let forceLoad = State<Int>(initialValue: 0); print("SwiftUI loaded:", type(of: forceLoad))
describe("7SwiftUI9LazyStateVySiG")
describe("7SwiftUI9LazyStateVySbG")
describe("7SwiftUI4TextV")
enumCases("7SwiftUI9LazyStateV7StorageOySi_G")
describe("7SwiftUI5StateVySiG")