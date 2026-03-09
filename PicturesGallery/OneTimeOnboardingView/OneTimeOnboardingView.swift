//
//  OneTimeOnboardingView.swift
//  PicturesGallery
//
//  Created by Dmitry Divin on 25.01.26.
//

import UIKit
import SnapKit
import KeychainSwift

// MARK: - Constants
private enum Constants {
    static let buttonHeight: CGFloat = 40
    static let buttonInset: CGFloat = 32
    static let textFieldHeight: CGFloat = 40
    static let textFieldSpacing: CGFloat = 12
}

// MARK: - OneTimeOnboardingView
final class OneTimeOnboardingView: UIViewController {

    
    // MARK: - UI Elements
    private let continueButton: UIButton = {
        let button = UIButton()
        button.setTitle(GalleryConstants.String.onboardingTitle, for: .normal)
        button.setTitleColor(GalleryConstants.Color.white, for: .normal)
        button.layer.cornerRadius = 8
        button.backgroundColor = GalleryConstants.Color.systemGray
        button.isEnabled = false
        return button
    }()
    
    private let enterTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = GalleryConstants.String.passwordPlaceholderFirst
        textField.borderStyle = .roundedRect
        textField.isSecureTextEntry = true
        textField.font = GalleryConstants.Font.textFieldFont
        textField.autocapitalizationType = .words
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    private let repeatTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = GalleryConstants.String.passwordPlaceholderRepeat
        textField.borderStyle = .roundedRect
        textField.isSecureTextEntry = true
        textField.font = GalleryConstants.Font.textFieldFont
        textField.autocapitalizationType = .words
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
    }
    
    // MARK: - UI Configuration
    private func configureUI() {
        view.backgroundColor = GalleryConstants.Color.white
        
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
        
        view.addSubview(enterTextField)
        enterTextField.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalToSuperview().offset(-Constants.buttonInset)
            make.height.equalTo(Constants.textFieldHeight)
        }
        enterTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        
        view.addSubview(repeatTextField)
        repeatTextField.snp.makeConstraints { make in
            make.top.equalTo(enterTextField.snp.bottom).offset(Constants.textFieldSpacing)
            make.centerX.equalTo(enterTextField.snp.centerX)
            make.width.equalTo(enterTextField.snp.width)
            make.height.equalTo(enterTextField.snp.height)
        }
        repeatTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        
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
    
    @objc func continueButtonPressed() {
        let firstEnter = enterTextField.text
        let secondEnter = repeatTextField.text
        if firstEnter == secondEnter {
            SaveLoadManager.shared.hasSeenOnboarding = true
            savePassword(enterTextField.text!)
            showSuccessAlert()
        } else {
            showFailAlert()
        }
    }
    
    private func savePassword(_ password: String) {
        let keychain = KeychainSwift()
        keychain.set(password, forKey: GalleryConstants.String.passwordKey)
    }
    
    private func showFailAlert() {
        let alertController = UIAlertController(
            title: GalleryConstants.String.passwordsMismatchTitle,
            message: GalleryConstants.String.passwordsMismatchMessage,
            preferredStyle: .alert
        )
        let alertAction = UIAlertAction(title: GalleryConstants.String.okAction, style: .default)
        alertController.addAction(alertAction)
        present(alertController, animated: true)
    }
    
    private func showSuccessAlert() {
        let alertController = UIAlertController(
            title: GalleryConstants.String.successTitle,
            message: GalleryConstants.String.successMessage,
            preferredStyle: .alert
        )
        let alertAction = UIAlertAction(title: GalleryConstants.String.okAction, style: .default) { _ in
            let controller = ViewController()
            
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                window.rootViewController = controller
                UIView.transition(with: window,
                                  duration: GalleryConstants.Animation.transitionDuration,
                                  options: .transitionCrossDissolve,
                                  animations: nil,
                                  completion: nil)
            }
        }
        alertController.addAction(alertAction)
        present(alertController, animated: true)
    }
    
    private func continueButtonAction() {
        if enterTextField.text != "" && repeatTextField.text != "" {
            continueButton.isEnabled = true
            continueButton.backgroundColor = GalleryConstants.Color.systemBlue
        }
    }
    
    @objc func textFieldDidChange() {
        continueButtonAction()
    }
}
