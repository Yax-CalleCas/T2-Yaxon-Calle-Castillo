//
//  MyTableViewCell.swift
//  ListaPods
//
//  Celda con miniatura a la izquierda y nombre a la derecha.
//  Separación horizontal 24 (constraint en el storyboard).
//

import UIKit

class MyTableViewCell: UITableViewCell {

    @IBOutlet weak var myImage: UIImageView!
    @IBOutlet weak var myLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()

        myImage.contentMode = .scaleAspectFill
        myImage.clipsToBounds = true
        myImage.layer.cornerRadius = 8

        myLabel.numberOfLines = 2
        myLabel.font = .systemFont(ofSize: 18, weight: .semibold)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        myImage.image = nil
        myLabel.text = nil
    }
}
