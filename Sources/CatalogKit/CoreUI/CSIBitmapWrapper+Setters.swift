import CCoreUI
import Foundation

extension CSIBitmapWrapper {

    func setBytesPerRow(_ bytesPerRow: Int) -> Bool {
        // CoreUI declares a getter and no setter
        setValue(bytesPerRow, forKey: "rowbytes")
        return Int(rowbytes) == bytesPerRow
    }

    func setColorSpaceID(_ colorSpaceID: Int) {
        setValue(colorSpaceID, forKey: "colorSpaceID")
    }

}
