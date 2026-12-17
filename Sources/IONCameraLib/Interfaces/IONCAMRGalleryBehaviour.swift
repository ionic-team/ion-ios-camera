import Photos
import SwiftUI
import UIKit

final class IONCAMRGalleryBehaviour: NSObject, IONCAMRGalleryDelegate {
    weak var delegate: IONCAMRGalleryResultsDelegate?

    var thumbnailAsData = false
    var returnMetadata = false

    var metadataGetter: IONCAMRMetadataGetterDelegate
    var urlGenerator: IONCAMRURLGeneratorDelegate

    init(metadataGetter: IONCAMRMetadataGetterDelegate, urlGenerator: IONCAMRURLGeneratorDelegate) {
        self.metadataGetter = metadataGetter
        self.urlGenerator = urlGenerator
    }

    func saveToGallery(_ image: UIImage) async -> Bool {
        await withCheckedContinuation { continuation in
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            } completionHandler: { success, _ in
                continuation.resume(returning: success)
            }
        }
    }

    func saveToGallery(_ fileURL: URL) async -> Bool {
        await withCheckedContinuation { continuation in
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: fileURL)
            } completionHandler: { success, _ in
                continuation.resume(returning: success)
            }
        }
    }

    func chooseFromGallery(with options: IONCAMRGalleryOptions, _ handler: @escaping (UIViewController) -> Void) {
        thumbnailAsData = options.thumbnailAsData
        returnMetadata = options.returnMetadata
        let pictureProcessor = pictureProcessor(for: options)
        DispatchQueue.main.async {
            let viewController = self.displayPhotoLibraryView(
                mediaTypes: options.mediaType.phAssetArray,
                allowMultipleSelection: options.allowMultipleSelection,
                limit: options.limit,
                thumbnailAsData: options.thumbnailAsData,
                presentationStyle: options.presentationStyle,
                pictureProcessor: pictureProcessor
            )

            handler(viewController)
        }
    }
}

extension IONCAMRGalleryBehaviour {
    /// The processor that applies the picture options to the picked pictures, or `nil` to return the original pictures.
    func pictureProcessor(for options: IONCAMRGalleryOptions) -> IONCAMRGalleryPictureProcessor? {
        options.processesPickedPictures ? IONCAMRGalleryPictureProcessor(options: options, urlGenerator: urlGenerator) : nil
    }

    func displayPhotoLibraryView(
        mediaTypes: [PHAssetMediaType],
        allowMultipleSelection: Bool,
        limit: Int = 0,
        thumbnailAsData: Bool,
        presentationStyle: IONCAMRPresentationStyle = .fullscreen,
        pictureProcessor: IONCAMRGalleryPictureProcessor? = nil
    )
        -> UIViewController {
        let photoLibraryService = IONCAMRPhotoLibraryService(
            delegate: self,
            metadataGetter: metadataGetter,
            mediaTypeArray: mediaTypes,
            thumbnailAsData: thumbnailAsData,
            returnMetadata: returnMetadata,
            pictureProcessor: pictureProcessor
        )
        let photoLibraryView = IONCAMRPhotoLibraryView(allowMultipleSelection: allowMultipleSelection, limit: limit)
            .environmentObject(photoLibraryService)
        let viewController = UIHostingController(rootView: photoLibraryView)
        viewController.navigationItem.title = "Photo Library"

        let navController = UINavigationController(rootViewController: viewController)
        navController.modalPresentationStyle = presentationStyle.uiModalPresentationStyle
        return navController
    }
}

extension IONCAMRGalleryBehaviour: IONCAMRPhotoLibraryViewDelegate {
    func didPickMultimedia(_ mediaResultArray: [IONCAMRMediaResult]?) {
        if let mediaResultArray {
            delegate?.didReturn(.success(mediaResultArray))
        } else {
            delegate?.didReturn(.failure(.chooseMultimediaIssue))
        }
    }

    func didPickPicture(_ item: IONCAMRResultItem?) async {
        if let item {
            await delegate?.didReturn(self, with: .success(item))
        } else {
            await delegate?.didReturn(self, with: .failure(.choosePictureIssue))
        }
    }

    func didCancel() {
        delegate?.didCancel(self)
    }
}
