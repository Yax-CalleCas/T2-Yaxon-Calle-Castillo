import UIKit
import CoreData
import TaskPersistence

class TareasViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!

    private var tareas: [NSManagedObject] = []

    private var contexto: NSManagedObjectContext {
        (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        recargar()
    }

    func recargar() {
        tareas = (try? TaskCRUD.read(context: contexto)) ?? []
        tableView.reloadData()
    }

    @IBAction func agregar(_ sender: UIBarButtonItem) {
        let alerta = UIAlertController(title: "Nueva Tarea",
                                       message: nil,
                                       preferredStyle: .alert)
        alerta.addTextField { $0.placeholder = "Nombre de la tarea" }
        alerta.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        alerta.addAction(UIAlertAction(title: "Guardar", style: .default) { [weak self] _ in
            guard let self = self,
                  let nombre = alerta.textFields?.first?.text,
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
                  let nombre = alerta.textFields?.first?.text,
                  !nombre.isEmpty else { return }
            try? TaskCRUD.update(object: tarea, name: nombre, context: self.contexto)
            self.recargar()
        })
        present(alerta, animated: true)
    }
}

extension TareasViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        tareas.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = tareas[indexPath.row].value(forKey: "name") as? String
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
        return UISwipeActionsConfiguration(actions: [eliminar])
    }
}
