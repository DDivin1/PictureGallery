//
//  MainGalleryViewController.swift
//  PicturesGallery
//
//  Created by Dmitry Divin on 2.02.26.
//

import UIKit
import SnapKit

// MARK: - MainGalleryViewController
final class MainGalleryViewController: UIViewController {
    
    // MARK: - Properties
    private var isFiltered = false
    private var filteredPictures: [PictureData] = []
    private var filteredImages: [UIImage] = []
    private var pictures: [PictureData] = []
    private var images: [UIImage] = []
    
    // MARK: - UI Elements
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.register(ImageCell.self, forCellWithReuseIdentifier: ImageCell.identifier)
        collectionView.register(AddButtonCell.self, forCellWithReuseIdentifier: AddButtonCell.identifier)
        collectionView.backgroundColor = GalleryConstants.Color.white
        collectionView.delegate = self
        collectionView.dataSource = self
        return collectionView
    }()
    
    private let line: UILabel = {
        let label = UILabel()
        label.backgroundColor = GalleryConstants.Color.systemBlue
        return label
    }()
    
    private let filterButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: GalleryConstants.String.filterImage), for: .normal)
        button.setTitleColor(GalleryConstants.Color.systemBlue, for: .normal)
        return button
    }()
    
    private let picturesFilterLabel: UILabel = {
        let label = UILabel()
        label.textColor = GalleryConstants.Color.systemBlue
        label.text = GalleryConstants.String.allPictures
        return label
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        loadPictures()
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleImageAdded),
            name: NSNotification.Name(GalleryConstants.String.imageAddedNotification),
            object: nil
        )
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadPictures()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - UI Configuration
    private func configureUI() {
        view.backgroundColor = GalleryConstants.Color.systemBackground
        
        view.addSubview(filterButton)
        filterButton.snp.makeConstraints { make in
            make.right.equalToSuperview().inset(20)
            make.top.equalToSuperview().offset(40)
            make.size.equalTo(GalleryConstants.Layout.buttonSize)
        }
        let filterAction = UIAction { _ in
            self.filteredButtonTapped()
        }
        filterButton.addAction(filterAction, for: .touchUpInside)
        
        view.addSubview(line)
        line.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(filterButton.snp.bottom)
            make.height.equalTo(GalleryConstants.Layout.lineHeight)
        }
        
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.top.equalTo(line.snp.bottom).offset(GalleryConstants.Layout.collectionViewInset)
            make.bottom.equalToSuperview()
            make.left.right.equalToSuperview().inset(GalleryConstants.Layout.collectionViewInset)
        }
        
        view.addSubview(picturesFilterLabel)
        picturesFilterLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().inset(12)
            make.height.equalTo(GalleryConstants.Layout.buttonSize)
            make.width.equalTo(GalleryConstants.Layout.labelWidth)
            make.top.equalToSuperview().offset(40)
        }
    }
    
    // MARK: - Data Management
    @objc private func handleImageAdded() {
        loadPictures()
    }
    
    private func loadPictures() {
        pictures = SaveLoadManager.shared.loadPictures()
        
        images = []
        for picture in pictures {
            if let image = SaveLoadManager.shared.loadImageFromDisk(filename: picture.fileName) {
                images.append(image)
            }
        }
        if isFiltered {
            applyFilter()
        } else {
            collectionView.reloadData()
        }
        
        collectionView.reloadData()
        print(" Загружено \(pictures.count) картинок")
    }
    
    private func applyFilter() {
        filteredPictures = []
        filteredImages = []
        
        for (index, picture) in pictures.enumerated() {
            if picture.isLiked {
                filteredPictures.append(picture)
                if index < images.count {
                    filteredImages.append(images[index])
                }
            }
        }
        collectionView.reloadData()
    }
    
    @objc private func filteredButtonTapped() {
        isFiltered.toggle()
        
        if isFiltered {
            picturesFilterLabel.text = GalleryConstants.String.likedPictures
        } else {
            picturesFilterLabel.text = GalleryConstants.String.allPicturesLabel
        }
        applyFilter()
    }
}

// MARK: - PicturesCheckViewControllerDelegate
extension MainGalleryViewController: PicturesCheckViewControllerDelegate {
    func didDeleteImage() {
        loadPictures()
    }
    
    func didUpdateLikes() {
        loadPictures()
    }
}

// MARK: - UICollectionViewDelegate & DataSource
extension MainGalleryViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if isFiltered {
            return filteredImages.count + 1
        } else {
            return pictures.count + 1
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.item == 0 {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: AddButtonCell.identifier, for: indexPath) as! AddButtonCell
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ImageCell.identifier, for: indexPath) as! ImageCell
            let index = indexPath.item - 1
            
            if isFiltered {
                if index < filteredImages.count {
                    cell.configure(with: filteredImages[index])
                }
            } else {
                if index < images.count {
                    cell.configure(with: images[index])
                }
            }
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.item == 0 {
            present(ImagePickerController(), animated: true)
        } else {
            let controller = PicturesCheckViewController()
            let index = indexPath.item - 1
            
            if isFiltered {
                controller.pictures = filteredPictures
                controller.images = filteredImages
                controller.currentIndex = index
            } else {
                controller.pictures = pictures
                controller.images = images
                controller.currentIndex = index
            }
            
            controller.delegate = self
            present(controller, animated: true)
        }
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension MainGalleryViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.frame.width - 32) / GalleryConstants.Layout.itemsPerRow
        return CGSize(width: width, height: width)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return GalleryConstants.Layout.collectionViewSpacing
    }
}
