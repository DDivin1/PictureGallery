//
//  PictureData.swift
//  PicturesGallery
//
//  Created by Dmitry Divin on 11.02.26.
//

import Foundation
import UIKit


final class PictureData: Codable {
    var fileName: String
    var description: String
    var isLiked: Bool
    
    init (fileName: String, description: String = "", isLiked: Bool = false) {
        self.fileName = fileName
        self.description = description
        self.isLiked = isLiked
    }
}
