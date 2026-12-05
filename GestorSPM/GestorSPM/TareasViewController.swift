import UIKit
import CoreData
import TaskPersistence

class TareasViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!

    private var tareas: [NSManagedObject] = []

    // MARK: - Paleta

    private let colorPrimario = UIColor(red: 0.23, green: 0.36, blue: 0.86, alpha: 1)
    private let colorTexto = UIColor(red: 0.12, green: 0.16, blue: 0.33, alpha: 1)
    private let colorSecundario = UIColor(red: 0.48, green: 0.53, blue: 0.68, alpha: 1)
    private let colorError = UIColor(red: 0.78, green: 0.20, blue: 0.24, alpha: 1)
    private let gradiente = CAGradientLayer()

    private lazy var estadoVacio: UILabel = {
        let label = UILabel()
        label.text = "Aún no tienes tareas.\nToca + para agregar la primera."
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = colorSecundario
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    // MARK: - Contexto

    private var contexto: NSManagedObjectContext {
        (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }

    // MARK: - Ciclo de vida

    override func viewDidLoad() {
        super.viewDidLoad()

        overrideUserInterfaceStyle = .light
        configurarEstilo()
        tableView.dataSource = self
        tableView.delegate = self
        recargar()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        recargar()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradiente.frame = view.bounds
    }

    // MARK: - Estilo

    private func configurarEstilo() {
        view.tintColor = colorPrimario
        title = "Tareas"

        gradiente.colors = [
            UIColor(red: 0.94, green: 0.96, blue: 1.00, alpha: 1).cgColor,
            UIColor(red: 0.83, green: 0.88, blue: 0.99, alpha: 1).cgColor
        ]
        gradiente.startPoint = CGPoint(x: 0, y: 0)
        gradiente.endPoint = CGPoint(x: 1, y: 1)
        gradiente.frame = view.bounds
        view.layer.insertSublayer(gradiente, at: 0)

        let apariencia = UINavigationBarAppearance()
        apariencia.configureWithOpaqueBackground()
        apariencia.backgroundColor = colorPrimario
        apariencia.titleTextAttributes = [.foregroundColor: UIColor.white]
        apariencia.largeTitleTextAttributes = [.foregroundColor: UIColor.white]

        let barra = navigationController?.navigationBar
        barra?.standardAppearance = apariencia
        barra?.scrollEdgeAppearance = apariencia
        barra?.compactAppearance = apariencia
        barra?.tintColor = .white
        barra?.prefersLargeTitles = true

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.rowHeight = 64
        tableView.contentInset = UIEdgeInsets(top: 12, left: 0, bottom: 24, right: 0)
        tableView.showsVerticalScrollIndicator = false

        view.addSubview(estadoVacio)
        NSLayoutConstraint.activate([
            estadoVacio.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            estadoVacio.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            estadoVacio.leadingAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            estadoVacio.trailingAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24)
        ])
    }

    // MARK: - Datos

    func recargar() {
        tareas = (try? TaskCRUD.read(context: contexto)) ?? []
        estadoVacio.isHidden = !tareas.isEmpty
        tableView.reloadData()
        actualizarContador()
    }

    private func actualizarContador() {
        title = tareas.isEmpty ? "Tareas" : "Tareas (\(tareas.count))"
    }

    // MARK: - Acciones

    @IBAction func agregar(_ sender: UIBarButtonItem) {
        let alerta = UIAlertController(title: "Nueva Tarea",
                                       message: nil,
                                       preferredStyle: .alert)
        alerta.addTextField { $0.placeholder = "Nombre de la tarea" }
        alerta.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alerta.addAction(UIAlertAction(title: "Guardar", style: .default) { [weak self] _ in
            guard let self = self,
                  let nombre = alerta.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !nombre.isEmpty else { return }
            try? TaskCRUD.create(name: nombre, context: self.contexto)
            self.recargar()
        })
        present(alerta, animated: true)
    }

    @IBAction func cerrarSesion(_ sender: UIBarButtonItem) {
        UserDefaults.standard.removeObject(forKey: "kUsuario")
        navigationController?.popToRootViewController(animated: true)
    }

    private func editar(_ tarea: NSManagedObject) {
        let alerta = UIAlertController(title: "Editar Tarea",
                                       message: nil,
                                       preferredStyle: .alert)
        alerta.addTextField { $0.text = tarea.value(forKey: "name") as? String }
        alerta.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alerta.addAction(UIAlertAction(title: "Guardar", style: .default) { [weak self] _ in
            guard let self = self,
                  let nombre = alerta.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !nombre.isEmpty else { return }
            try? TaskCRUD.update(object: tarea, name: nombre, context: self.contexto)
            self.recargar()
        })
        present(alerta, animated: true)
    }

    private func configurarCelda(_ cell: UITableViewCell) {
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        cell.clipsToBounds = false
        cell.contentView.clipsToBounds = false

        if cell.contentView.viewWithTag(100) == nil {
            let tarjeta = UIView()
            tarjeta.tag = 100
            tarjeta.backgroundColor = .white
            tarjeta.layer.cornerRadius = 12
            tarjeta.layer.shadowColor = UIColor(red: 0.23, green: 0.36, blue: 0.86, alpha: 1).cgColor
            tarjeta.layer.shadowOpacity = 0.10
            tarjeta.layer.shadowOffset = CGSize(width: 0, height: 3)
            tarjeta.layer.shadowRadius = 6
            tarjeta.translatesAutoresizingMaskIntoConstraints = false

            let etiqueta = UILabel()
            etiqueta.tag = 101
            etiqueta.font = .systemFont(ofSize: 17, weight: .medium)
            etiqueta.textColor = colorTexto
            etiqueta.numberOfLines = 2
            etiqueta.translatesAutoresizingMaskIntoConstraints = false

            let circulo = UIView()
            circulo.tag = 102
            circulo.backgroundColor = colorPrimario.withAlphaComponent(0.12)
            circulo.layer.cornerRadius = 18
            circulo.translatesAutoresizingMaskIntoConstraints = false

            let icono = UIImageView(image: UIImage(systemName: "checkmark"))
            icono.tintColor = colorPrimario
            icono.contentMode = .scaleAspectFit
            icono.translatesAutoresizingMaskIntoConstraints = false

            circulo.addSubview(icono)
            tarjeta.addSubview(circulo)
            tarjeta.addSubview(etiqueta)
            cell.contentView.addSubview(tarjeta)

            NSLayoutConstraint.activate([
                tarjeta.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 4),
                tarjeta.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -4),
                tarjeta.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 16),
                tarjeta.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),

                circulo.leadingAnchor.constraint(equalTo: tarjeta.leadingAnchor, constant: 14),
                circulo.centerYAnchor.constraint(equalTo: tarjeta.centerYAnchor),
                circulo.widthAnchor.constraint(equalToConstant: 36),
                circulo.heightAnchor.constraint(equalToConstant: 36),

                icono.centerXAnchor.constraint(equalTo: circulo.centerXAnchor),
                icono.centerYAnchor.constraint(equalTo: circulo.centerYAnchor),
                icono.widthAnchor.constraint(equalToConstant: 16),
                icono.heightAnchor.constraint(equalToConstant: 16),

                etiqueta.leadingAnchor.constraint(equalTo: circulo.trailingAnchor, constant: 14),
                etiqueta.trailingAnchor.constraint(equalTo: tarjeta.trailingAnchor, constant: -14),
                etiqueta.centerYAnchor.constraint(equalTo: tarjeta.centerYAnchor)
            ])
        }
    }
}

// MARK: - UITableViewDataSource / UITableViewDelegate

extension TareasViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        tareas.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        configurarCelda(cell)

        let etiqueta = cell.contentView.viewWithTag(101) as? UILabel
        etiqueta?.text = tareas[indexPath.row].value(forKey: "name") as? String

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        editar(tareas[indexPath.row])
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let eliminar = UIContextualAction(style: .destructive, title: "Eliminar") { [weak self] _, _, completion in
            guard let self = self else { return }
            try? TaskCRUD.delete(object: self.tareas[indexPath.row], context: self.contexto)
            self.recargar()
            completion(true)
        }
        eliminar.backgroundColor = colorError
        eliminar.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [eliminar])
    }
}
