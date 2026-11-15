import Foundation

enum InstallPathPolicy {
    static func isUserWritable(parentWritable: Bool, bundleWritable: Bool) -> Bool {
        parentWritable && bundleWritable
    }
}
