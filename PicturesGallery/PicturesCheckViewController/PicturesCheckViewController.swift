//
//  PicturesCheckViewController.swift
//  PicturesGallery
//
//  Created by Dmitry Divin on 4.02.26.
//

import UIKit
import SnapKit

// MARK: - PicturesCheckViewControllerDelegate
protocol PicturesCheckViewControllerDelegate: AnyObject {
    func didDeleteImage()
    func didUpdateLikes()
}

// MARK: - PicturesCheckViewController
final class PicturesCheckViewController: UIViewController {
    
    // MARK: - Properties
    var pictures: [PictureData] = []
    var images: [UIImage] = []
    var currentIndex = 0
    
    weak var delegate: PicturesCheckViewControllerDelegate?
    
    // MARK: - Constants
    private enum Constants {
        static let animationDuration: TimeInterval = 0.3
    }
    
    // MARK: - UI Elements
    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = GalleryConstants.Layout.cornerRadius
        return imageView
    }()
    
    private let topImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = GalleryConstants.Layout.cornerRadius
        return imageView
    }()
    
    private let likeButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName: GalleryConstants.String.heartImage), for: .normal)
        button.setImage(UIImage(systemName: GalleryConstants.String.heartFillImage), for: .selected)
        button.tintColor = GalleryConstants.Color.systemRed
        return button
    }()
    
    private let backButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName: GalleryConstants.String.backImage), for: .normal)
        button.tintColor = GalleryConstants.Color.systemBlue
        return button
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.backgroundColor = GalleryConstants.Color.systemGray5
        label.layer.cornerRadius = 8
        label.clipsToBounds = true
        label.font = GalleryConstants.Font.descriptionFont
        label.numberOfLines = 2
        return label
    }()
    
    private let indexLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = GalleryConstants.Font.indexFont
        return label
    }()
    
    private let deleteButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName: GalleryConstants.String.trashImage), for: .normal)
        button.tintColor = GalleryConstants.Color.systemBlue
        return button
    }()
    
    private let nextButton: UIButton = {
        let nextButton = UIButton()
        nextButton.setTitle(GalleryConstants.String.nextButton, for: .normal)
        nextButton.backgroundColor = GalleryConstants.Color.systemBlue
        nextButton.layer.cornerRadius = 15
        return nextButton
    }()
    
    private let prevButton: UIButton = {
        let prevButton = UIButton()
        prevButton.setTitle(GalleryConstants.String.prevButton, for: .normal)
        prevButton.backgroundColor = GalleryConstants.Color.systemBlue
        prevButton.layer.cornerRadius = 15
        return prevButton
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        updateUI()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = GalleryConstants.Color.systemBackground
        
        view.addSubview(backButton)
        backButton.snp.makeConstraints { make in
            make.left.top.equalTo(view.safeAreaLayoutGuide).inset(20)
            make.size.equalTo(GalleryConstants.Layout.buttonSize)
        }
        let backAction = UIAction { _ in
            self.dismiss(animated: true)
        }
        backButton.addAction(backAction, for: .touchUpInside)
        
        view.addSubview(likeButton)
        likeButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.size.equalTo(GalleryConstants.Layout.buttonSize)
        }
        let likeAction = UIAction { _ in
            self.toggleLike()
        }
        likeButton.addAction(likeAction, for: .touchUpInside)
        
        view.addSubview(deleteButton)
        deleteButton.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.size.equalTo(GalleryConstants.Layout.buttonSize)
        }
        let deleteAction = UIAction { _ in
            self.deleteButtonPressed()
        }
        deleteButton.addAction(deleteAction, for: .touchUpInside)
        
        view.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(GalleryConstants.Layout.imageSize)
        }
        
        view.addSubview(topImageView)
        topImageView.snp.makeConstraints { make in
            make.size.equalTo(GalleryConstants.Layout.imageSize)
            make.left.equalTo(view.snp.right).offset(20)
            make.centerY.equalToSuperview()
        }
        
        view.addSubview(indexLabel)
        indexLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(imageView.snp.bottom).offset(20)
        }
        
        view.addSubview(descriptionLabel)
        descriptionLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(indexLabel.snp.bottom).offset(20)
            make.width.equalTo(imageView)
            make.height.equalTo(GalleryConstants.Layout.textFieldHeight)
        }
        
        view.addSubview(nextButton)
        nextButton.snp.makeConstraints { make in
            make.bottom.right.equalTo(view.safeAreaLayoutGuide).inset(20)
            make.width.equalTo(GalleryConstants.Layout.buttonWidth)
            make.height.equalTo(GalleryConstants.Layout.buttonHeight)
        }
        
        let nextAction = UIAction { _ in
            self.nextImage()
        }
        nextButton.addAction(nextAction, for: .touchUpInside)
        
        view.addSubview(prevButton)
        prevButton.snp.makeConstraints { make in
            make.bottom.left.equalTo(view.safeAreaLayoutGuide).inset(20)
            make.width.equalTo(GalleryConstants.Layout.buttonWidth)
            make.height.equalTo(GalleryConstants.Layout.buttonHeight)
        }
        let prevAction = UIAction { _ in
            self.prevImage()
        }
        prevButton.addAction(prevAction, for: .touchUpInside)
    }
    
    // MARK: - UI Updates
    private func updateUI() {
        guard !pictures.isEmpty, currentIndex < pictures.count else { return }
        
        let picture = pictures[currentIndex]
        imageView.image = images[currentIndex]
        topImageView.image = images[currentIndex]
        descriptionLabel.text = picture.description.isEmpty ? GalleryConstants.String.noDescription : picture.description
        descriptionLabel.textColor = picture.description.isEmpty ? GalleryConstants.Color.lightGray : GalleryConstants.Color.black
        indexLabel.text = "\(currentIndex + 1) / \(pictures.count)"
        likeButton.isSelected = picture.isLiked
    }
    
    private func toggleLike() {
        guard currentIndex < pictures.count else { return }
        
        pictures[currentIndex].isLiked.toggle()
        likeButton.isSelected = pictures[currentIndex].isLiked
        
        SaveLoadManager.shared.savePictures(pictures)
        delegate?.didUpdateLikes()
        
        print(pictures[currentIndex].isLiked ? "❤️" : "💔")
    }
    
    private func nextImage() {
        guard pictures.count > 1 else { return }
        
        let nextIndex = (currentIndex + 1) % pictures.count
        
        topImageView.image = images[nextIndex]
        
        topImageView.snp.remakeConstraints { make in
            make.size.equalTo(GalleryConstants.Layout.imageSize)
            make.left.equalTo(view.snp.right).offset(20)
            make.centerY.equalToSuperview()
        }
        view.layoutIfNeeded()
        
        UIView.animate(withDuration: Constants.animationDuration) {
            self.topImageView.snp.remakeConstraints { make in
                make.size.equalTo(GalleryConstants.Layout.imageSize)
                make.center.equalToSuperview()
            }
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.imageView.image = self.topImageView.image
            self.topImageView.snp.remakeConstraints { make in
                make.size.equalTo(GalleryConstants.Layout.imageSize)
                make.left.equalTo(self.view.snp.right).offset(20)
                make.centerY.equalToSuperview()
            }
            
            self.currentIndex = nextIndex
            self.updateUI()
        }
    }
    
    private func prevImage() {
        guard currentIndex > 0 else { return }
        
        let prevIndex = currentIndex - 1
        
        topImageView.image = images[currentIndex]
        
        topImageView.snp.remakeConstraints { make in
            make.size.equalTo(GalleryConstants.Layout.imageSize)
            make.center.equalToSuperview()
        }
        view.layoutIfNeeded()
        
        imageView.image = images[prevIndex]
        
        UIView.animate(withDuration: Constants.animationDuration) {
            self.topImageView.snp.remakeConstraints { make in
                make.size.equalTo(GalleryConstants.Layout.imageSize)
                make.left.equalTo(self.view.snp.right).offset(20)
                make.centerY.equalToSuperview()
            }
            self.view.layoutIfNeeded()
        } completion: { _ in
            self.topImageView.snp.remakeConstraints { make in
                make.size.equalTo(GalleryConstants.Layout.imageSize)
                make.left.equalTo(self.view.snp.right).offset(20)
                make.centerY.equalToSuperview()
            }
            
            self.currentIndex = prevIndex
            self.updateUI()
        }
    }
    
    private func deleteButtonPressed() {
        let alertController = UIAlertController(
            title: GalleryConstants.String.deleteTitle,
            message: GalleryConstants.String.deleteMessage,
            preferredStyle: .alert
        )
        let alertAction = UIAlertAction(title: GalleryConstants.String.deleteAction, style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            let pictureToDelete = self.pictures[self.currentIndex]
            SaveLoadManager.shared.deleteImageFromDisk(filename: pictureToDelete.fileName)
            self.pictures.remove(at: self.currentIndex)
            self.images.remove(at: self.currentIndex)
            
            SaveLoadManager.shared.savePictures(self.pictures)
            delegate?.didDeleteImage()

            if self.pictures.isEmpty {
                self.dismiss(animated: true)
            } else {
                if self.currentIndex >= self.pictures.count {
                    self.currentIndex = self.pictures.count - 1
                }
                self.updateUI()
            }
        }
        
        alertController.addAction(alertAction)
        let cancelAction = UIAlertAction(title: GalleryConstants.String.cancelAction, style: .cancel)
        alertController.addAction(cancelAction)
        present(alertController, animated: true)
    }
}
