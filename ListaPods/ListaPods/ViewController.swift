//
//  ViewController.swift
//  ListaPods
//
//  Pregunta 1 - Lista con fotos usando Alamofire y AlamofireImage.
//

import UIKit
import Alamofire
import AlamofireImage

class ViewController: UIViewController {

    @IBOutlet weak var myTableView: UITableView!

    /// Mock propio: 5 ítems con nombre y URL https de imagen real.
    /// La clave de la foto es "image".
    private let mockLocal: [[String: Any]] = [
        ["nombre": "Laptop",    "image": "https://picsum.photos/seed/laptop/400/400"],
        ["nombre": "Celular",   "image": "https://picsum.photos/seed/celular/400/400"],
        ["nombre": "Audífonos", "image": "https://picsum.photos/seed/audifonos/400/400"],
        ["nombre": "Reloj",     "image": "https://picsum.photos/seed/reloj/400/400"],
        ["nombre": "Cámara",    "image": "https://picsum.photos/seed/camara/400/400"]
    ]

    private var listaData: [[String: Any]] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        myTableView.rowHeight = 150
        myTableView.dataSource = self
        myTableView.delegate = self

        listaData = mockLocal
        myTableView.reloadData()

        getJSONData()
    }

    /// Petición con AF.request. Si el servicio no responde, se conserva el mock.
    func getJSONData() {

        let url = "https://picsum.photos/v2/list?limit=5"

        AF.request(url).responseJSON { [weak self] response in
            guard let self = self else { return }

            switch response.result {
            case .success(let value):
                if let data = value as? [[String: Any]], !data.isEmpty {
                    self.listaData = self.mockLocal.enumerated().map { index, item in
                        let foto = index < data.count ? data[index] : [:]
                        let id = foto["id"] as? String ?? "10"
                        let imagen = "https://picsum.photos/id/\(id)/400/400"
                        return ["nombre": item["nombre"] as? String ?? "Foto", "image": imagen]
                    }
                } else {
                    self.listaData = self.mockLocal
                }
            case .failure(let error):
                print("Ocurrió un error \(error.localizedDescription)")
                self.listaData = self.mockLocal
            }

            self.myTableView.reloadData()
        }
    }
}

// MARK: - UITableViewDataSource / UITableViewDelegate

extension ViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        listaData.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! MyTableViewCell
        let item = listaData[indexPath.row]

        cell.myLabel.text = item["nombre"] as? String

        // Foto con af.setImage(withURL:)
        if let urlImage = item["image"] as? String, let url = URL(string: urlImage) {
            cell.myImage.af.setImage(withURL: url)
        }

        return cell
    }
}
