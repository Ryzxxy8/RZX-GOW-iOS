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
}
