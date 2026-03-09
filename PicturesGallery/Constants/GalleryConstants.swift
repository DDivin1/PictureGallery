//
//  GalleryConstants.swift
//  PicturesGallery
//
//  Created by Dmitry Divin on 09.03.26.
//

import UIKit

enum GalleryConstants {
    
    // MARK: - Layout Constants
    enum Layout {
        static let cornerRadius: CGFloat = 12
        static let borderWidth: CGFloat = 1
        static let buttonSize: CGFloat = 44
        static let imageSize: CGFloat = 300
        static let textFieldHeight: CGFloat = 44
        static let collectionViewInset: CGFloat = 12
        static let collectionViewSpacing: CGFloat = 12
        static let itemsPerRow: CGFloat = 3
        static let labelWidth: CGFloat = 150
        static let lineHeight: CGFloat = 2
        static let buttonWidth: CGFloat = 100
        static let buttonHeight: CGFloat = 40
        static let passwordFieldWidth: CGFloat = 300
        static let passwordFieldHeight: CGFloat = 50
        static let containerSize: CGFloat = 44
        static let showPasswordButtonSize: CGFloat = 30
    }
    
    // MARK: - Font Constants
    enum Font {
        static let textFieldFont = UIFont.systemFont(ofSize: 16)
        static let descriptionFont = UIFont.systemFont(ofSize: 16)
        static let indexFont = UIFont.systemFont(ofSize: 16, weight: .medium)
    }
    
    // MARK: - Color Constants
    enum Color {
        static let systemBlue = UIColor.systemBlue
        static let systemRed = UIColor.systemRed
        static let systemGray = UIColor.systemGray
        static let systemGray5 = UIColor.systemGray5
        static let systemBackground = UIColor.systemBackground
        static let white = UIColor.white
        static let black = UIColor.black
        static let lightGray = UIColor.lightGray
    }
    
    // MARK: - Animation Constants
    enum Animation {
        static let transitionDuration: TimeInterval = 0.3
    }
    
    // MARK: - String Constants
    enum String {
        static let plusImage = "plus.app.fill"
        static let backImage = "chevron.backward"
        static let heartImage = "heart"
        static let heartFillImage = "heart.fill"
        static let photoPlaceholder = "photo.badge.plus"
        static let xmarkImage = "xmark"
        static let filterImage = "line.3.horizontal.decrease.circle"
        static let allPictures = "All pictures"
        static let likedPictures = "Liked:"
        static let allPicturesLabel = "All:"
        static let pictureDescriptionPlaceholder = "Picture description"
        static let noDescription = "No description"
        static let deleteTitle = "Delete"
        static let deleteMessage = "Are you sure you want to delete the picture?"
        static let deleteAction = "Delete"
        static let cancelAction = "Cancel"
        static let nextButton = "Next"
        static let prevButton = "Back"
        static let trashImage = "trash"
        static let eyeSlashImage = "eye.slash"
        static let eyeImage = "eye"
        static let passwordPlaceholder = " Enter your password"
        static let continueButton = "Continue"
        static let wrongPasswordTitle = "Wrong password"
        static let wrongPasswordMessage = "Please try again"
        static let okAction = "OK"
        static let onboardingTitle = "Save & continue"
        static let passwordPlaceholderFirst = "Come up with a password"
        static let passwordPlaceholderRepeat = "Repeat your password"
        static let passwordsMismatchTitle = "Passwords do not match"
        static let passwordsMismatchMessage = "Please try again"
        static let successTitle = "Success"
        static let successMessage = "You have successfully created a password"
        static let imageAddedNotification = "ImageAdded"
        static let passwordKey = "password"
        static let hasSeenOnboardingKey = "hasSeenOnboarding"
        static let savedPicturesKey = "savedPictures"
    }
}
