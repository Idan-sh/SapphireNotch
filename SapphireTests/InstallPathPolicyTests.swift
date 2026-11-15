import Foundation
import Testing
@testable import Sapphire

struct InstallPathPolicyTests {
    @Test func bundleMustBeWritableAsWellAsParent() {
        #expect(InstallPathPolicy.isUserWritable(parentWritable: true, bundleWritable: true))
        #expect(!InstallPathPolicy.isUserWritable(parentWritable: true, bundleWritable: false))
        #expect(!InstallPathPolicy.isUserWritable(parentWritable: false, bundleWritable: true))
    }
}
