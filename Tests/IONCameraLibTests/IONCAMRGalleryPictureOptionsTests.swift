@testable import IONCameraLib
import UIKit
import XCTest

/// Covers the `targetWidth`, `targetHeight` and `quality` options of Choose from Gallery.
final class IONCAMRGalleryPictureOptionsTests: XCTestCase {
    // MARK: - Decoding

    func test_decode_withTargetWidthAndTargetHeight_setsSize() throws {
        // Arrange
        let json = #"{"targetWidth": 1920, "targetHeight": 1080}"#

        // Act
        let options = try decodeOptions(json)

        // Assert
        XCTAssertEqual(options.size?.width, 1920)
        XCTAssertEqual(options.size?.height, 1080)
        XCTAssertTrue(options.appliesPictureOptions)
    }

    func test_decode_withOnlyTargetWidth_ignoresSize() throws {
        // Arrange
        let json = #"{"targetWidth": 1920}"#

        // Act
        let options = try decodeOptions(json)

        // Assert
        XCTAssertNil(options.size)
    }

    func test_decode_withNonPositiveTargetHeight_ignoresSize() throws {
        // Arrange
        let json = #"{"targetWidth": 1920, "targetHeight": 0}"#

        // Act
        let options = try decodeOptions(json)

        // Assert
        XCTAssertNil(options.size)
    }

    func test_decode_withoutQuality_defaultsTo100AndKeepsOriginalPictures() throws {
        // Arrange
        let json = "{}"

        // Act
        let options = try decodeOptions(json)

        // Assert
        XCTAssertEqual(options.quality, 100)
        XCTAssertNil(options.size)
        XCTAssertFalse(options.appliesPictureOptions)
    }

    func test_decode_withQualityUnder100_appliesPictureOptions() throws {
        // Arrange
        let json = #"{"quality": 80}"#

        // Act
        let options = try decodeOptions(json)

        // Assert
        XCTAssertEqual(options.quality, 80)
        XCTAssertTrue(options.appliesPictureOptions)
    }

    func test_decode_withQualityOutOfRange_clampsIt() throws {
        // Arrange
        let overJSON = #"{"quality": 150}"#
        let underJSON = #"{"quality": -10}"#

        // Act
        let overOptions = try decodeOptions(overJSON)
        let underOptions = try decodeOptions(underJSON)

        // Assert
        XCTAssertEqual(overOptions.quality, 100)
        XCTAssertEqual(underOptions.quality, 0)
    }

    // MARK: - Editor

    func test_opensEditor_onlyForASinglePictureWithEditAllowed() {
        // Arrange
        let singlePicture = makeOptions(mediaType: .picture, allowEdit: true, allowMultipleSelection: false)
        let multiplePictures = makeOptions(mediaType: .picture, allowEdit: true, allowMultipleSelection: true)
        let pictureOrVideo = makeOptions(mediaType: .both, allowEdit: true, allowMultipleSelection: false)
        let noEdit = makeOptions(mediaType: .picture, allowEdit: false, allowMultipleSelection: false)

        // Act & Assert
        XCTAssertTrue(singlePicture.opensEditor)
        XCTAssertFalse(multiplePictures.opensEditor)
        XCTAssertFalse(pictureOrVideo.opensEditor)
        XCTAssertFalse(noEdit.opensEditor)
    }

    // MARK: - Processor Selection

    func test_processesPickedPictures_onlyWhenPictureOptionsApplyAndTheEditorDoesntOpen() throws {
        // Arrange
        let size = try IONCAMRSize(width: 1920, height: 1920)
        let sizeOnly = makeOptions(size: size)
        let qualityOnly = makeOptions(quality: 80)
        let defaults = makeOptions()
        let editedPicture = makeOptions(allowEdit: true, allowMultipleSelection: false, size: size)
        let multipleEditablePictures = makeOptions(allowEdit: true, allowMultipleSelection: true, size: size)

        // Act & Assert
        XCTAssertTrue(sizeOnly.processesPickedPictures)
        XCTAssertTrue(qualityOnly.processesPickedPictures)
        XCTAssertFalse(defaults.processesPickedPictures)
        XCTAssertFalse(editedPicture.processesPickedPictures) // processed once edited instead, so it isn't processed twice
        XCTAssertTrue(multipleEditablePictures.processesPickedPictures) // the editor doesn't open for multiple pictures
    }

    func test_galleryBehaviour_createsAPictureProcessorOnlyWhenThePickedPicturesAreProcessed() throws {
        // Arrange
        let sut = IONCAMRGalleryBehaviour(metadataGetter: IONCAMRMetadataGetterMock(), urlGenerator: IONCAMRURLGeneratorMock())
        let size = try IONCAMRSize(width: 1920, height: 1920)

        // Act & Assert
        XCTAssertEqual(sut.pictureProcessor(for: makeOptions(size: size))?.options.size?.width, 1920)
        XCTAssertEqual(sut.pictureProcessor(for: makeOptions(quality: 80))?.options.quality, 80)
        XCTAssertNotNil(sut.pictureProcessor(for: makeOptions(allowEdit: true, allowMultipleSelection: true, size: size)))
        XCTAssertNil(sut.pictureProcessor(for: makeOptions()))
        XCTAssertNil(sut.pictureProcessor(for: makeOptions(allowEdit: true, allowMultipleSelection: false, size: size)))
    }

    // MARK: - Picked Picture Result

    func test_pictureResult_withProcessor_returnsTheProcessedPictureWithItsThumbnailAndMetadata() async throws {
        // Arrange
        let processedURL = try XCTUnwrap(URL(string: "file:///tmp/processed_picture.jpg"))
        let urlGenerator = IONCAMRURLGeneratorMock()
        urlGenerator.urlToReturn = processedURL
        let processor = try IONCAMRGalleryPictureProcessor(options: makeOptions(size: IONCAMRSize(width: 100, height: 100)), urlGenerator: urlGenerator)
        let metadataGetter = IONCAMRMetadataGetterMock()
        var fetchedOriginalURL = false

        // Act
        let result = try await IONCAMRPhotoLibraryService.pictureResult(
            for: makeImage(width: 400, height: 200), processedBy: processor, metadataGetter: metadataGetter
        ) {
            fetchedOriginalURL = true
            return IONCAMRPictureMock.osLogo.url
        }

        // Assert
        XCTAssertEqual(result.uri, processedURL.absoluteString)
        XCTAssertFalse(fetchedOriginalURL)
        XCTAssertEqual(metadataGetter.receivedImageURL, processedURL)
        let processedImage = try XCTUnwrap(metadataGetter.receivedImage)
        XCTAssertEqual(processedImage.size, CGSize(width: 100, height: 50))
        XCTAssertEqual(result.thumbnail, processedImage.pictureThumbnailData())
        XCTAssertNotNil(result.metadata)
    }

    func test_pictureResult_withoutProcessor_returnsTheOriginalPicture() async throws {
        // Arrange
        let originalURL = IONCAMRPictureMock.osLogo.url
        let image = makeImage(width: 400, height: 200)
        let metadataGetter = IONCAMRMetadataGetterMock()

        // Act
        let result = try await IONCAMRPhotoLibraryService.pictureResult(for: image, processedBy: nil, metadataGetter: metadataGetter) {
            originalURL
        }

        // Assert
        XCTAssertEqual(result.uri, originalURL.absoluteString)
        XCTAssertEqual(metadataGetter.receivedImageURL, originalURL)
        XCTAssertTrue(metadataGetter.receivedImage === image)
        XCTAssertEqual(result.thumbnail, image.pictureThumbnailData())
    }

    func test_pictureResult_withoutMetadataGetter_returnsNoMetadata() async throws {
        // Arrange
        let image = makeImage(width: 400, height: 200)

        // Act
        let result = try await IONCAMRPhotoLibraryService.pictureResult(for: image, processedBy: nil, metadataGetter: nil) {
            IONCAMRPictureMock.osLogo.url
        }

        // Assert
        XCTAssertNil(result.metadata)
    }

    func test_pictureResult_whenTheProcessedPictureCantBeStored_throwsChoosePictureIssue() async {
        // Arrange
        let urlGenerator = IONCAMRURLGeneratorMock()
        urlGenerator.urlToReturn = nil
        let processor = IONCAMRGalleryPictureProcessor(options: makeOptions(quality: 80), urlGenerator: urlGenerator)
        var thrownError: Error?

        // Act
        do {
            _ = try await IONCAMRPhotoLibraryService.pictureResult(
                for: makeImage(width: 400, height: 200), processedBy: processor, metadataGetter: nil
            ) { IONCAMRPictureMock.osLogo.url }
        } catch {
            thrownError = error
        }

        // Assert
        XCTAssertEqual(thrownError as? IONCAMRError, .choosePictureIssue)
    }

    // MARK: - Resize

    func test_resizeTo_whenOnlyOneDimensionMatchesTheTarget_stillResizes() {
        // Arrange
        let image = makeImage(width: 100, height: 200)

        // Act
        let resized = image.resizeTo(CGSize(width: 100, height: 100))

        // Assert
        XCTAssertEqual(resized?.size, CGSize(width: 50, height: 100))
    }

    func test_scaledDown_whenImageIsBiggerThanMaxSize_fitsItKeepingAspectRatio() throws {
        // Arrange
        let image = makeImage(width: 4000, height: 3000)
        let maxSize = try IONCAMRSize(width: 1920, height: 1920)

        // Act
        let scaled = image.scaledDown(toFit: maxSize)

        // Assert
        XCTAssertEqual(scaled?.size, CGSize(width: 1920, height: 1440))
    }

    func test_scaledDown_whenImageAlreadyFitsMaxSize_doesNotScaleItUp() throws {
        // Arrange
        let image = makeImage(width: 800, height: 600)
        let maxSize = try IONCAMRSize(width: 1920, height: 1920)

        // Act
        let scaled = image.scaledDown(toFit: maxSize)

        // Assert
        XCTAssertEqual(scaled?.size, CGSize(width: 800, height: 600))
    }

    // MARK: - Processor

    func test_process_withSizeAndQuality_storesAResizedJPEGInTheGeneratedURL() throws {
        // Arrange
        let urlGenerator = IONCAMRURLGeneratorMock()
        urlGenerator.urlToReturn = URL(string: "file:///tmp/picture.jpg")
        let options = try makeOptions(size: IONCAMRSize(width: 1920, height: 1920), quality: 80)
        let sut = IONCAMRGalleryPictureProcessor(options: options, urlGenerator: urlGenerator)

        // Act
        let result = sut.process(makeImage(width: 3000, height: 4000))

        // Assert
        XCTAssertEqual(result?.url, urlGenerator.urlToReturn)
        XCTAssertEqual(result?.image.size, CGSize(width: 1440, height: 1920))
        XCTAssertEqual(urlGenerator.receivedEncodingType, .jpeg)
        let storedData = try XCTUnwrap(urlGenerator.receivedImageData)
        XCTAssertEqual(storedData.first, 0xFF) // JPEG signature
        XCTAssertEqual(UIImage(data: storedData)?.size, CGSize(width: 1440, height: 1920))
    }

    func test_process_withLowerQuality_storesASmallerFile() {
        // Arrange
        let image = IONCAMRPictureMock.osLogoRotated.image
        let highQualityGenerator = IONCAMRURLGeneratorMock()
        let lowQualityGenerator = IONCAMRURLGeneratorMock()
        let highQuality = IONCAMRGalleryPictureProcessor(options: makeOptions(quality: 99), urlGenerator: highQualityGenerator)
        let lowQuality = IONCAMRGalleryPictureProcessor(options: makeOptions(quality: 10), urlGenerator: lowQualityGenerator)

        // Act
        _ = highQuality.process(image)
        _ = lowQuality.process(image)

        // Assert
        let highQualityCount = highQualityGenerator.receivedImageData?.count ?? 0
        let lowQualityCount = lowQualityGenerator.receivedImageData?.count ?? 0
        XCTAssertGreaterThan(lowQualityCount, 0)
        XCTAssertLessThan(lowQualityCount, highQualityCount)
        let pixelSize = CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
        XCTAssertEqual(UIImage(data: lowQualityGenerator.receivedImageData ?? Data())?.size, pixelSize)
    }

    func test_process_whenTheFileCantBeStored_returnsNil() throws {
        // Arrange
        let urlGenerator = IONCAMRURLGeneratorMock()
        urlGenerator.urlToReturn = nil
        let options = try makeOptions(size: IONCAMRSize(width: 100, height: 100))
        let sut = IONCAMRGalleryPictureProcessor(options: options, urlGenerator: urlGenerator)

        // Act
        let result = sut.process(makeImage(width: 300, height: 300))

        // Assert
        XCTAssertNil(result)
    }
}

extension IONCAMRGalleryPictureOptionsTests {
    private func decodeOptions(_ json: String) throws -> IONCAMRGalleryOptions {
        try JSONDecoder().decode(IONCAMRGalleryOptions.self, from: Data(json.utf8))
    }

    private func makeOptions(
        mediaType: IONCAMRMediaType = .picture,
        allowEdit: Bool = false,
        allowMultipleSelection: Bool = true,
        size: IONCAMRSize? = nil,
        quality: Int = IONCAMRGalleryOptions.defaultQuality
    ) -> IONCAMRGalleryOptions {
        IONCAMRGalleryOptions(
            mediaType: mediaType,
            allowEdit: allowEdit,
            allowMultipleSelection: allowMultipleSelection,
            andThumbnailAsData: true,
            returnMetadata: false,
            size: size,
            quality: quality
        )
    }

    private func makeImage(width: CGFloat, height: CGFloat) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            UIColor.systemBlue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }
}
