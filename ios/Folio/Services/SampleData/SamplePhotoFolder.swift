import Foundation

/// DEBUG only: real photos for the sample diary on the Simulator. JPEGs placed in the app's
/// `Documents/SamplePhotos` (see `scripts/sim-sample-photos.sh`) replace the drawn sample
/// pictures, in name order. Release builds never read it.
enum SamplePhotoFolder {
    static func jpegs() -> [Data] {
        #if DEBUG
        guard let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return [] }
        let folder = documents.appending(path: "SamplePhotos", directoryHint: .isDirectory)
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return files
            .filter { ["jpg", "jpeg"].contains($0.pathExtension.lowercased()) }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
            .compactMap { try? Data(contentsOf: $0) }
        #else
        return []
        #endif
    }
}
