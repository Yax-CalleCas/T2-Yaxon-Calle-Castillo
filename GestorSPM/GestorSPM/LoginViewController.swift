import UIKit

class LoginViewController: UIViewController {

    @IBOutlet weak var usuarioTextField: UITextField!
    @IBOutlet weak var contrasenaTextField: UITextField!
    @IBOutlet weak var ingresarButton: UIButton!
    @IBOutlet weak var cerrarSesionButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()

        usuarioTextField.placeholder = "Usuario"
        contrasenaTextField.placeholder = "Contraseña"
        contrasenaTextField.isSecureTextEntry = true
        usuarioTextField.text = UserDefaults.standard.string(forKey: "kUsuario")
    }

    @IBAction func ingresar(_ sender: UIButton) {
        let usuario = usuarioTextField.text ?? ""
        let contrasena = contrasenaTextField.text ?? ""

        guard !usuario.isEmpty, !contrasena.isEmpty,
              usuario.count > 6, contrasena.count > 3 else {
            mostrarError()
            return
        }

        UserDefaults.standard.set(usuario, forKey: "kUsuario")
        irATareas()
    }

    @IBAction func cerrarSesion(_ sender: UIButton) {
        UserDefaults.standard.removeObject(forKey: "kUsuario")
        usuarioTextField.text = ""
        contrasenaTextField.text = ""
    }

    private func mostrarError() {
        let alerta = UIAlertController(title: "Error al iniciar sesión",
                                       message: "Verifique usuario y contraseña.",
                                       preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alerta, animated: true)
    }

    private func irATareas() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let tareas = storyboard.instantiateViewController(withIdentifier: "TareasViewController")
        navigationController?.pushViewController(tareas, animated: true)
    }
}
