@testable import IONCameraLib

extension IONCAMRFlowBehaviour {
    func choosePicture(allowEdit: Bool) {
        let options = IONCAMRGalleryOptions(
            mediaType: .picture, allowEdit: allowEdit, allowMultipleSelection: false, andThumbnailAsData: false, returnMetadata: false
        )
        chooseFromGallery(with: options)
    }

    func chooseMultimedia(
        type mediaType: IONCAMRMediaType,
        allowEdit: Bool = false,
        allowMultipleSelection: Bool,
        returnMetadata: Bool,
        andThumbnailAsData: Bool = false,
        size: IONCAMRSize? = nil,
        quality: Int = IONCAMRGalleryOptions.defaultQuality
    ) {
        let options = IONCAMRGalleryOptions(
            mediaType: mediaType,
            allowEdit: allowEdit,
            allowMultipleSelection: allowMultipleSelection,
            andThumbnailAsData: andThumbnailAsData,
            returnMetadata: returnMetadata,
            size: size,
            quality: quality
        )
        chooseFromGallery(with: options)
    }
}

extension IONCAMRMediaResult: Equatable {
    public static func == (lhs: IONCAMRMediaResult, rhs: IONCAMRMediaResult) -> Bool {
        lhs.type == rhs.type && lhs.uri == rhs.uri && lhs.thumbnail == rhs.thumbnail && lhs.metadata == rhs.metadata
    }
}

extension IONCAMRMetadata: Equatable {
    public static func == (lhs: IONCAMRMetadata, rhs: IONCAMRMetadata) -> Bool {
        lhs.size == rhs.size && lhs.resolution == rhs.resolution
            && lhs.format == rhs.format
            && lhs.duration == rhs.duration
    }
}
