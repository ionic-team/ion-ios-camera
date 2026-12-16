import UIKit

/// Applies the Choose from Gallery picture options (`size` and `quality`) to a picked picture.
struct IONCAMRGalleryPictureProcessor {
    let options: IONCAMRGalleryOptions
    let urlGenerator: IONCAMRURLGeneratorDelegate

    /// Scales the picture down to fit within `options.size`, keeping its aspect ratio and never scaling it up, and stores it as a JPEG with
    /// `options.quality` in a temporary file.
    /// - Parameter image: The picked picture.
    /// - Returns: The resulting picture and the URL of the file that contains it. `nil` is returned if some issue occurred.
    func process(_ image: UIImage) -> (image: UIImage, url: URL)? {
        guard let picture = image.scaledDown(toFit: options.size),
              let data = picture.jpegData(compressionQuality: CGFloat(options.quality) / 100),
              let url = urlGenerator.url(for: data, withEncodingType: .jpeg)
        else { return nil }

        return (picture, url)
    }
}

extension UIImage {
    /// Scales the image down to fit within `maxSize`, keeping its aspect ratio. An image that already fits is not scaled up.
    /// - Parameter maxSize: Maximum width and height, in pixels. `nil` keeps the image's dimensions.
    /// - Returns: The resulting image, with its orientation set to `up`. `nil` is returned if some issue occurred.
    func scaledDown(toFit maxSize: IONCAMRSize?) -> UIImage? {
        let pixelWidth = size.width * scale
        let pixelHeight = size.height * scale

        if let maxSize, pixelWidth > CGFloat(maxSize.width) || pixelHeight > CGFloat(maxSize.height) {
            // Drawing the image into the new size already applies its orientation
            return resizeTo(CGSize(size: maxSize))
        }

        // Without a resize, the orientation is kept by the JPEG encoding even if it can't be fixed here
        return fixOrientation() ?? self
    }
}
