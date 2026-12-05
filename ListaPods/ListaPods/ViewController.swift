
//
//  ViewController.swift
//  ListaPods


import UIKit
import Alamofire
import AlamofireImage

class ViewController: UIViewController {

    @IBOutlet weak var myTableView: UITableView!

    /// Mock propio: 5 ítems con nombre y URL https de imagen real.
    /// La clave de la foto es "image".
    private let mockLocal: [[String: Any]] = [
        ["nombre": "Laptop",    "image": "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcT7hyI2Q6RYaAc_1Lrx3volSSKEQn1x0REolTMuecBxfg&s=10"],
        ["nombre": "Celular",   "image": "https://carsaperupoc.vtexassets.com/arquivos/ids/192438-800-800?v=639177469491100000&width=800&height=800&aspect=true"],
        ["nombre": "Audífonos", "image": "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTcOV-LKjYu28XtCsHOPPCGykrk0yrOvLTckLqx93aRwlsqaZ4BS4GolEA&s=10"],
        ["nombre": "Reloj",     "image": "https://media.falabella.com/falabellaPE/80146810_01/w=1200,h=1200,fit=pad"],
        ["nombre": "Cámara",    "image": "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTiYKV9pWOToZqF7yY17JlTg0gerjzAdj3I1WDB1uIRJ5Tr4aiGDuHPUE0&s=10"]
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

    /// Petición con AF.request. El mock es la fuente de datos de la lista;
    /// si la petición falla se mantiene igual y la lista sigue funcionando.
    func getJSONData() {

        let url = "https://picsum.photos/v2/list?limit=5"

        AF.request(url).responseJSON { [weak self] response in
            guard let self = self else { return }

            switch response.result {
            case .success:
                self.listaData = self.mockLocal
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
