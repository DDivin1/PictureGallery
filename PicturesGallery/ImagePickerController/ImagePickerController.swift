//
//  ImagePickerController.swift
//  PicturesGallery
//
//  Created by Dmitry Divin on 3.02.26.
//

import UIKit
import SnapKit

// MARK: - ImagePickerController
final class ImagePickerController: UIViewController {
    
    // MARK: - UI Elements
    private let backButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName: GalleryConstants.String.backImage), for: .normal)
        button.tintColor = GalleryConstants.Color.systemBlue
        return button
    }()
    
    private let likeButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName: GalleryConstants.String.heartImage), for: .normal)
        button.setImage(UIImage(systemName: GalleryConstants.String.heartFillImage), for: .selected)
        button.tintColor = GalleryConstants.Color.systemRed
        button.isHidden = true
        return button
    }()
    
    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.image = UIImage(systemName: GalleryConstants.String.photoPlaceholder)
        imageView.tintColor = GalleryConstants.Color.systemBlue
        imageView.layer.cornerRadius = GalleryConstants.Layout.cornerRadius
        imageView.layer.borderWidth = GalleryConstants.Layout.borderWidth
        imageView.layer.borderColor = GalleryConstants.Color.systemBlue.cgColor
        imageView.isUserInteractionEnabled = true
        imageView.clipsToBounds = true
        return imageView
    }()
    
    private let descriptionTextField: UITextField = {
        let textField = UITextField()
        textField.borderStyle = .roundedRect
        textField.placeholder = GalleryConstants.String.pictureDescriptionPlaceholder
        return textField
    }()
    
    private let quitButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName: GalleryConstants.String.xmarkImage), for: .normal)
        button.setTitleColor(GalleryConstants.Color.systemRed, for: .normal)
        return button
    }()
    
    // MARK: - Properties
    private var selectedImage: UIImage?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
    }
    
    // MARK: - UI Configuration
    private func configureUI() {
        view.backgroundColor = GalleryConstants.Color.systemBackground
        
        view.addSubview(backButton)
        backButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.size.equalTo(GalleryConstants.Layout.buttonSize)
        }
        let backAction = UIAction { _ in
            self.backButtonPressed()
        }
        backButton.addAction(backAction, for: .touchUpInside)
        
        view.addSubview(likeButton)
        likeButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.size.equalTo(GalleryConstants.Layout.buttonSize)
        }
        let likeAction = UIAction { _ in
            self.likeButton.isSelected.toggle()
        }
        likeButton.addAction(likeAction, for: .touchUpInside)
        
        view.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(GalleryConstants.Layout.imageSize)
        }
        imageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(imageTapped)))
        
        view.addSubview(descriptionTextField)
        descriptionTextField.snp.makeConstraints { make in
            make.top.equalTo(imageView.snp.bottom).offset(20)
            make.centerX.equalTo(imageView)
            make.width.equalTo(imageView)
            make.height.equalTo(GalleryConstants.Layout.textFieldHeight)
        }
        descriptionTextField.delegate = self
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(hideKeyboard))
        view.addGestureRecognizer(tapGesture)
        
        view.addSubview(quitButton)
        quitButton.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.size.equalTo(GalleryConstants.Layout.buttonSize)
        }
        let quitAction = UIAction { _ in
            self.quitButtonPressed()
        }
        quitButton.addAction(quitAction, for: .touchUpInside)
    }
    
    // MARK: - Actions
    @objc func imageTapped() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        present(picker, animated: true)
    }
    
    @objc func hideKeyboard() {
        view.endEditing(true)
    }
    
    private func quitButtonPressed() {
        dismiss(animated: true)
    }
    
    private func backButtonPressed() {
        saveAndDismiss()
    }
    
    private func saveAndDismiss() {
        guard let image = selectedImage else {
            dismiss(animated: true)
            return
        }
        
        if let filename = SaveLoadManager.shared.saveImageToDisk(image: image) {
            let picture = PictureData(
                fileName: filename,
                description: descriptionTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
                isLiked: likeButton.isSelected
            )
            
            var pictures = SaveLoadManager.shared.loadPictures()
            pictures.append(picture)
            SaveLoadManager.shared.savePictures(pictures)
            
            print("✅ Сохранено: \(picture.description), лайк: \(picture.isLiked)")
            NotificationCenter.default.post(name: NSNotification.Name(GalleryConstants.String.imageAddedNotification), object: nil)
        }
        
        dismiss(animated: true)
    }
}

// MARK: - UIImagePickerControllerDelegate & UINavigationControllerDelegate
extension ImagePickerController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        picker.dismiss(animated: true)
        
        if let image = info[.originalImage] as? UIImage {
            selectedImage = image
            imageView.image = image
            imageView.layer.borderWidth = 0
            likeButton.isHidden = false
            likeButton.isSelected = false
        }
    }
}

// MARK: - UITextFieldDelegate
extension ImagePickerController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
