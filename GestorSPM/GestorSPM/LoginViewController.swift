import UIKit

class LoginViewController: UIViewController {

    @IBOutlet weak var usuarioTextField: UITextField!
    @IBOutlet weak var contrasenaTextField: UITextField!
    @IBOutlet weak var ingresarButton: UIButton!
    @IBOutlet weak var cerrarSesionButton: UIButton!

    // MARK: - Paleta

    private let colorPrimario = UIColor(red: 0.23, green: 0.36, blue: 0.86, alpha: 1)
    private let colorBorde = UIColor(red: 0.76, green: 0.81, blue: 0.96, alpha: 1)
    private let colorTexto = UIColor(red: 0.12, green: 0.16, blue: 0.33, alpha: 1)
    private let colorError = UIColor(red: 0.78, green: 0.20, blue: 0.24, alpha: 1)
    private let gradiente = CAGradientLayer()

    override func viewDidLoad() {
        super.viewDidLoad()

        overrideUserInterfaceStyle = .light
        configurarEstilo()
        contrasenaTextField.isSecureTextEntry = true
        usuarioTextField.text = UserDefaults.standard.string(forKey: "kUsuario")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        // Al volver desde Tareas después de cerrar sesión, limpia los campos.
        if UserDefaults.standard.string(forKey: "kUsuario") == nil {
            usuarioTextField.text = ""
            contrasenaTextField.text = ""
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradiente.frame = view.bounds
    }

    // MARK: - Estilo

    private func configurarEstilo() {
        view.tintColor = colorPrimario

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

        configurarCampo(usuarioTextField, placeholder: "Usuario")
        configurarCampo(contrasenaTextField, placeholder: "Contraseña")

        ingresarButton.backgroundColor = colorPrimario
        ingresarButton.setTitleColor(.white, for: .normal)
        ingresarButton.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        ingresarButton.layer.cornerRadius = 12
        ingresarButton.layer.shadowColor = colorPrimario.cgColor
        ingresarButton.layer.shadowOpacity = 0.30
        ingresarButton.layer.shadowOffset = CGSize(width: 0, height: 5)
        ingresarButton.layer.shadowRadius = 10

        cerrarSesionButton.backgroundColor = .white
        cerrarSesionButton.setTitleColor(colorError, for: .normal)
        cerrarSesionButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        cerrarSesionButton.layer.cornerRadius = 12
        cerrarSesionButton.layer.borderWidth = 1
        cerrarSesionButton.layer.borderColor = colorError.withAlphaComponent(0.5).cgColor
    }

    private func configurarCampo(_ campo: UITextField, placeholder: String) {
        campo.borderStyle = .none
        campo.backgroundColor = .white
        campo.textColor = colorTexto
        campo.tintColor = colorPrimario
        campo.layer.cornerRadius = 12
        campo.layer.borderWidth = 1
        campo.layer.borderColor = colorBorde.cgColor
        campo.layer.masksToBounds = true

        let espacio = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 44))
        campo.leftView = espacio
        campo.leftViewMode = .always

        campo.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: UIColor(red: 0.48, green: 0.53, blue: 0.68, alpha: 1)]
        )

        campo.addTarget(self, action: #selector(quitarBordeError(_:)), for: .editingChanged)
    }

    @objc private func quitarBordeError(_ campo: UITextField) {
        campo.layer.borderColor = colorBorde.cgColor
        campo.layer.borderWidth = 1
    }

    // MARK: - Acciones

    @IBAction func ingresar(_ sender: UIButton) {
        view.endEditing(true)

        let usuario = (usuarioTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let contrasena = (contrasenaTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        if usuario.isEmpty {
            mostrarError("Escribe tu usuario.", en: usuarioTextField)
            return
        }

        if usuario.count <= 6 {
            mostrarError("El usuario debe tener más de 6 caracteres. Escribiste \(usuario.count).",
                         en: usuarioTextField)
            return
        }

        if contrasena.isEmpty {
            mostrarError("Escribe tu contraseña.", en: contrasenaTextField)
            return
        }

        if contrasena.count <= 3 {
            mostrarError("La contraseña debe tener más de 3 caracteres. Escribiste \(contrasena.count).",
                         en: contrasenaTextField)
            return
        }

        UserDefaults.standard.set(usuario, forKey: "kUsuario")
        usuarioTextField.text = usuario
        irATareas()
    }

    @IBAction func cerrarSesion(_ sender: UIButton) {
        UserDefaults.standard.removeObject(forKey: "kUsuario")
        usuarioTextField.text = ""
        contrasenaTextField.text = ""
        view.endEditing(true)
    }

    // MARK: - Navegación

    private func mostrarError(_ mensaje: String, en campo: UITextField) {
        campo.layer.borderColor = colorError.cgColor
        campo.layer.borderWidth = 1.5

        let alerta = UIAlertController(title: "Error al iniciar sesión",
                                       message: mensaje,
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
