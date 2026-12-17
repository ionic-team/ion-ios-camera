import Foundation

public class IONCAMRGalleryOptions: IONCAMREditMediaTypeOptionsDelegate, Decodable {
    public var mediaType: IONCAMRMediaType
    /// Indicates if an edit step should be added to Choose from Gallery.
    public var allowEdit: Bool
    /// Indicates if it's multiple result
    public let allowMultipleSelection: Bool
    /// Indicates if we're in Choose Pic Gallery (true) or Choose from Gallery (false)
    public let thumbnailAsData: Bool
    /// Indicates if the media's metadata should be returned
    public var returnMetadata: Bool
    /// Indicates the maximum number of media items that can be selected when allowMultipleSelection is true. Ignored if allowMultipleSelection is
    /// false. 0 means no limit.
    public let limit: Int
    /// Presentation style to use when showing the gallery interface. Default is `.fullscreen`.
    public let presentationStyle: IONCAMRPresentationStyle
    /// Maximum width and height of the returned pictures. Pictures are scaled down to fit within it, keeping their aspect ratio, and are never
    /// scaled up. `nil` keeps the original dimensions.
    public let size: IONCAMRSize?
    /// JPEG quality of the returned pictures, in percentage. `100` keeps the original picture unless `size` is set.
    public let quality: Int

    init(
        mediaType: IONCAMRMediaType,
        allowEdit: Bool,
        allowMultipleSelection: Bool,
        andThumbnailAsData: Bool,
        returnMetadata: Bool,
        limit: Int = 0,
        presentationStyle: IONCAMRPresentationStyle = .fullscreen,
        size: IONCAMRSize? = nil,
        quality: Int = IONCAMRGalleryOptions.defaultQuality
    ) {
        self.mediaType = mediaType
        self.allowEdit = allowEdit
        self.allowMultipleSelection = allowMultipleSelection
        self.thumbnailAsData = andThumbnailAsData
        self.returnMetadata = returnMetadata
        self.limit = limit
        self.presentationStyle = presentationStyle
        self.size = size
        self.quality = min(max(quality, 0), 100)
    }

    public required convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let mediaTypeRaw = try container.decodeIfPresent(Int.self, forKey: .mediaType) ?? 0
        let mediaType = try IONCAMRMediaType(from: mediaTypeRaw)

        var allowEdit = false
        if let editable = try container.decodeIfPresent(String.self, forKey: .editable) {
            let editableLower = editable.lowercased()
            allowEdit = (editableLower == "in-app" || editableLower == "external")
        }

        let allowMultipleSelection = try container.decodeIfPresent(Bool.self, forKey: .allowMultipleSelection) ?? false
        let thumbnailAsData = try container.decodeIfPresent(Bool.self, forKey: .thumbnailAsData) ?? true
        let returnMetadata = try container.decodeIfPresent(Bool.self, forKey: .includeMetadata) ?? false
        let limit = try container.decodeIfPresent(Int.self, forKey: .limit) ?? 0
        let presentationStyle = try container.decodeIfPresent(IONCAMRPresentationStyle.self, forKey: .presentationStyle) ?? .fullscreen

        // Both dimensions are required. A missing or non-positive one leaves the pictures at their original size.
        var size: IONCAMRSize?
        let width = try container.decodeIfPresent(Int.self, forKey: .targetWidth)
        let height = try container.decodeIfPresent(Int.self, forKey: .targetHeight)
        if let width, let height {
            size = try? IONCAMRSize(width: width, height: height)
        }
        let quality = try container.decodeIfPresent(Int.self, forKey: .quality) ?? Self.defaultQuality

        self.init(
            mediaType: mediaType,
            allowEdit: allowEdit,
            allowMultipleSelection: allowMultipleSelection,
            andThumbnailAsData: thumbnailAsData,
            returnMetadata: returnMetadata,
            limit: limit,
            presentationStyle: presentationStyle,
            size: size,
            quality: quality
        )
    }

    private enum CodingKeys: String, CodingKey {
        case mediaType, editable, allowMultipleSelection, thumbnailAsData, includeMetadata, limit, presentationStyle, targetWidth, targetHeight,
             quality
    }
}

extension IONCAMRGalleryOptions {
    static let defaultQuality = 100

    /// Indicates if the picked pictures need to be resized or re-encoded, instead of returning the original file.
    var appliesPictureOptions: Bool {
        size != nil || quality < 100
    }

    /// Indicates if the picked picture goes through the editor before being returned.
    var opensEditor: Bool {
        allowEdit && mediaType == .picture && !allowMultipleSelection
    }

    /// Indicates if the picture options apply as soon as the pictures are picked. A picture that goes through the editor only gets them after
    /// being edited, so it isn't processed twice.
    var processesPickedPictures: Bool {
        appliesPictureOptions && !opensEditor
    }

    /// The files created for the processed pictures of `results`, which are temporary. Empty when the original pictures are returned, which
    /// must never be deleted. Videos are returned untouched.
    func processedPictureURLs(in results: [IONCAMRMediaResult]) -> [URL] {
        guard processesPickedPictures else { return [] }
        return results.filter { $0.type == .picture }.compactMap { URL(string: $0.uri) }
    }
}
