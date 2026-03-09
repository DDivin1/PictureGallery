//
//  AddButtonCell.swift
//  PicturesGallery
//
//  Created by Dmitry Divin on 3.02.26.
//

import UIKit
import SnapKit

// MARK: - Constants
private enum Constants {
    static let plusImageSize: CGFloat = 44
    static let cornerRadius: CGFloat = 12
    static let borderWidth: CGFloat = 1
}

// MARK: - AddButtonCell
final class AddButtonCell: UICollectionViewCell {

    
    // MARK: - Properties
    static var identifier: String { "\(Self.self)" }
    
    // MARK: - UI Elements
    private let plusImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: GalleryConstants.String.plusImage)
        imageView.tintColor = GalleryConstants.Color.systemBlue
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        contentView.backgroundColor = GalleryConstants.Color.systemBackground
        contentView.layer.cornerRadius = Constants.cornerRadius
        contentView.layer.borderWidth = Constants.borderWidth
        contentView.layer.borderColor = GalleryConstants.Color.systemBlue.cgColor
        
        contentView.addSubview(plusImageView)
        plusImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(Constants.plusImageSize)
        }
    }
}
