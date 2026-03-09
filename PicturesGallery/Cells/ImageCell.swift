//
//  ImageCell.swift
//  PicturesGallery
//
//  Created by Dmitry Divin on 2.02.26.
//

import UIKit
import SnapKit

final class ImageCell: UICollectionViewCell {
    
    static var identifier: String { "\(Self.self)" }
    
    
    private let UserImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        return imageView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(UserImageView)
        UserImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    func configure(with image: UIImage) {
        UserImageView.image = image
    }
}
