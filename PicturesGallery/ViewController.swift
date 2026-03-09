//
//  ViewController.swift
//  PicturesGallery
//
//  Created by Dmitry Divin on 25.01.26.
//

import UIKit
import SnapKit
import KeychainSwift

// MARK: - Constants
private enum Constants {
    static let passwordFieldWidth: CGFloat = 300
    static let passwordFieldHeight: CGFloat = 50
    static let buttonHeight: CGFloat = 40
    static let buttonInset: CGFloat = 32
    static let containerSize: CGFloat = 44
    static let showPasswordButtonSize: CGFloat = 30
    static let containerInset: CGFloat = 8
}

// MARK: - ViewController
final class ViewController: UIViewController {

    
    // MARK: - UI Elements
    private let passwordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = GalleryConstants.String.passwordPlaceholder
        textField.isSecureTextEntry = true
        textField.borderStyle = .roundedRect
        textField.textAlignment = .left
        return textField
    }()
    
    private let continueButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(GalleryConstants.String.continueButton, for: .normal)
        button.setTitleColor(GalleryConstants.Color.white, for: .normal)
        button.layer.cornerRadius = 8
        button.backgroundColor = GalleryConstants.Color.systemBlue
        button.isEnabled = false
        return button
    }()
    
    private let showPasswordButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(systemName: GalleryConstants.String.eyeSlashImage), for: .normal)
        button.setImage(UIImage(systemName: GalleryConstants.String.eyeImage), for: .selected)
        button.tintColor = GalleryConstants.Color.black
        return button
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
    }
    
    // MARK: - UI Configuration
    private func configureUI() {
        view.backgroundColor = GalleryConstants.Color.white
        
        view.addSubview(passwordTextField)
        passwordTextField.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(Constants.passwordFieldWidth)
            make.height.equalTo(Constants.passwordFieldHeight)
        }
        passwordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        
        setupPasswordToggle()
        
        showPasswordButton.addTarget(self, action: #selector(togglePasswordVisability), for: .touchUpInside)
        
        view.addSubview(continueButton)
        continueButton.snp.makeConstraints { make in
            make.bottom.equalToSuperview().inset(Constants.buttonInset)
            make.left.right.equalToSuperview().inset(Constants.buttonInset)
            make.height.equalTo(Constants.buttonHeight)
        }
        let action = UIAction { _ in
            self.continueButtonPressed()
        }
        continueButton.addAction(action, for: .touchUpInside)
        
        setUpGesture()
    }
    
    // MARK: - Actions
    @objc func hideKeyboard() {
        view.endEditing(true)
    }
    
    @objc func setUpGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(hideKeyboard))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func continueButtonPressed() {
        let keychain = KeychainSwift()
        let password = keychain.get(GalleryConstants.String.passwordKey)
        if passwordTextField.text != password {
            showAlert()
        } else if passwordTextField.text == password {
            let controller = MainGalleryViewController()
            controller.modalPresentationStyle = .fullScreen
            controller.modalTransitionStyle = .coverVertical
            present(controller, animated: true)
        }
    }
    
    private func continueButtonAction() {
        if passwordTextField.text != nil {
            continueButton.backgroundColor = GalleryConstants.Color.systemBlue
            continueButton.isEnabled = true
        }
    }
    
    @objc func textFieldDidChange() {
        continueButtonAction()
    }
    
    private func showAlert() {
        let alertController = UIAlertController(
            title: GalleryConstants.String.wrongPasswordTitle,
            message: GalleryConstants.String.wrongPasswordMessage,
            preferredStyle: .alert
        )
        let alertAction = UIAlertAction(title: GalleryConstants.String.okAction, style: .default)
        alertController.addAction(alertAction)
        present(alertController, animated: true)
        passwordTextField.text = ""
    }
    
    private func setupPasswordToggle() {
        let containerView = UIView()
        
        containerView.snp.makeConstraints { make in
            make.width.equalTo(Constants.containerSize)
            make.height.equalTo(Constants.passwordFieldHeight)
        }
        
        containerView.addSubview(showPasswordButton)
        showPasswordButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(Constants.containerInset)
            make.centerY.equalToSuperview()
            make.size.equalTo(Constants.showPasswordButtonSize)
        }
        
        passwordTextField.rightView = containerView
        passwordTextField.rightViewMode = .always
    }
    
    @objc func togglePasswordVisability(_ sender: UIButton) {
        passwordTextField.isSecureTextEntry.toggle()
        sender.isSelected = !passwordTextField.isSecureTextEntry
    }
}
