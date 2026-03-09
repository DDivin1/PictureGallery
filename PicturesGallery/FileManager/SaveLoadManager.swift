//
//  SaveLoadManager.swift
//  PicturesGallery
//
//  Created by Dmitry Divin on 12.02.26.
//

import Foundation
import UIKit

// MARK: - SaveLoadManager
final class SaveLoadManager {
    
    // MARK: - Properties
    static let shared = SaveLoadManager()
    private let defaults = UserDefaults.standard
    private let picturesKey = GalleryConstants.String.savedPicturesKey
    
    // MARK: - Onboarding
    var hasSeenOnboarding: Bool {
        get {
            return defaults.bool(forKey: GalleryConstants.String.hasSeenOnboardingKey)
        }
        set {
            defaults.set(newValue, forKey: GalleryConstants.String.hasSeenOnboardingKey)
            print("Onboarding set to: \(newValue)")
        }
    }
    
    private init() {}
    
    // MARK: - Save/Load pictures
    func savePictures(_ pictures: [PictureData]) {
        defaults.set(encodable: pictures, forKey: picturesKey)
        print("Сохранено \(pictures.count) картинок")
    }
    
    func loadPictures() -> [PictureData] {
        return defaults.get(decodableType: [PictureData].self, forKey: picturesKey) ?? []
    }
    
    // MARK: - Work with Pictures
    func saveImageToDisk(image: UIImage) -> String? {
        guard let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        
        let filename = UUID().uuidString + ".png"
        let fileURL = directory.appendingPathComponent(filename)
        
        guard let data = image.pngData() else { return nil }
        
        do {
            try data.write(to: fileURL)
            return filename
        } catch {
            print("Ошибка сохранения файла: \(error)")
            return nil
        }
    }
    
    func deleteImageFromDisk(filename: String) {
        guard let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return
        }
        let fileURL = directory.appendingPathComponent(filename)
        do {
            try FileManager.default.removeItem(at: fileURL)
        } catch {
            print("Ошибка удаления файла: \(error)")
        }
    }
    
    func loadImageFromDisk(filename: String) -> UIImage? {
        guard let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        let fileURL = directory.appendingPathComponent(filename)
        return UIImage(contentsOfFile: fileURL.path)
    }
}
