import Foundation

/// Configures the PSP ms0: storage root inside this app's private sandbox.
enum RZXSaveData {
    static func configure() throws -> URL {
        var bridgeError: NSError?
        guard let path = RZXConfigureSaveDirectory(&bridgeError) else {
            throw bridgeError ?? NSError(
                domain: "net.rzxxy.gow.save-data",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Could not configure save-data storage."]
            )
        }
        return URL(fileURLWithPath: path, isDirectory: true)
    }

    /// Performs a non-destructive write/read/delete check beneath the configured save root.
    /// Call from a development-only diagnostics action, not on every frame.
    static func verifyStorage() throws {
        let root = try configure()
        let testDirectory = root.appendingPathComponent(".rzx-storage-check", isDirectory: true)
        let testFile = testDirectory.appendingPathComponent("roundtrip.bin", isDirectory: false)
        let expected = Data([0x52, 0x5A, 0x58, 0x2D, 0x47, 0x4F, 0x57])

        let manager = FileManager.default
        defer { try? manager.removeItem(at: testDirectory) }

        try manager.createDirectory(at: testDirectory, withIntermediateDirectories: true)
        try expected.write(to: testFile, options: .atomic)
        let actual = try Data(contentsOf: testFile)
        guard actual == expected else {
            throw NSError(
                domain: "net.rzxxy.gow.save-data",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "Save-data storage read-back did not match the written bytes."]
            )
        }
        try manager.removeItem(at: testFile)
    }
}
