# CRUD básico en PHP con arquitectura MVC

## Resumen de la versión de PHP

| Componente | Versión mínima         | Versión recomendada        |
|------------|-------------------------|-----------------------------|
| PHP        | 7.4 (para compatibilidad) | PHP 8.1, 8.3 o 8.4        |
| MySQL      | 5.7                      | MySQL 8.0 (la que ya usas) |

Con MySQL 8.0, la versión de PHP que debes usar es PHP 8.1 o superior (siendo la 8.3 o 8.4 la más recomendada por su rendimiento y soporte a largo plazo).

Si usas una versión anterior a la 7.4, es muy probable que tengas problemas de compatibilidad.

---

## Instalación de PHP - Windows

### Opción 1: Usando Laragon (Recomendado)

1. Descarga Laragon desde su sitio web oficial.
2. Instala el programa siguiendo el asistente.
3. Descarga PHP 8.3 (versión VS16 x64 Thread Safe) desde windows.php.net.
4. Extrae el contenido del ZIP en `C:\laragon\bin\php\php-8.3.x`.
5. Abre Laragon, haz clic derecho y selecciona **PHP > Version > php-8.3.x**.

---

## Conceptos: ¿Qué es MVC?

**MVC** significa **Modelo-Vista-Controlador**. Es una forma de organizar el código de un programa al separar las tareas en tres partes:

### Partes de MVC

- **Modelo**: Maneja los datos y la base de datos. Guarda, borra o cambia la información.
- **Vista**: Es la pantalla o página web que el usuario ve. Muestra los datos de forma gráfica.
- **Controlador**: Es el centro. Recibe lo que pide el usuario, le pregunta al modelo por los datos y se los pasa a la vista para que se muestren.

### Cómo funciona el MVC en un restaurante

**La Vista (el plato servido)**
- Es lo que el cliente ve y toca directamente.
- Muestra la información de forma bonita y clara.
- No sabe cómo se cocinó la comida, solo la presenta.

**El Controlador (el mozo)**
- Recibe lo que tú pides (la acción del usuario).
- Habla con la cocina para pedir los ingredientes o platos.
- Toma la respuesta de la cocina y te la trae a la mesa.

**El Modelo (el chef y la cocina)**
- Guarda los datos reales y la lógica del negocio (las recetas).
- Sabe cómo buscar los ingredientes en la alacena (la base de datos).
- Prepara, cambia o actualiza la información cuando el mozo se lo pide.

### El paso a paso de una petición

1. Tú (el usuario) miras el menú y le pides un plato al mozo (Controlador).
2. El mozo anota tu pedido y va a la cocina a hablar con el chef (Modelo).
3. El chef busca los ingredientes, cocina la comida y tiene el plato listo.
4. El chef le entrega el plato al mozo.
5. El mozo te trae el plato servido (Vista) a tu mesa para que lo disfrutes.

---

## Estructura de directorios (MVC básico)

```
mi_crud/
├── config/
│   └── config.php               # Constantes de configuración
├── core/
│   └── Database.php             # Clase Singleton para la conexión PDO
├── models/
│   └── ProductoModel.php        # Lógica de acceso a datos
├── controllers/
│   └── ProductoController.php   # Lógica de negocio y enrutamiento interno
├── views/
│   └── productos/
│       ├── index.php            # Listado de productos
│       ├── crear.php            # Formulario de creación
│       └── editar.php           # Formulario de edición
└── index.php                    # Punto de entrada (Front Controller)
```

> **Nota:** `core/Database.php` implementa el patrón Singleton, un diseño de código que asegura una sola conexión a la base de datos durante toda la ejecución.

---

## 1. Archivo de configuración (`config/config.php`)

```php
<?php

// config/config.php
// Archivo de configuración central. Aquí definimos las constantes que usa toda la aplicación.

// Definimos los parámetros de conexión a la base de datos MySQL 8.0

define('DB_HOST', 'localhost');   // Dirección del servidor (generalmente localhost)
define('DB_NAME', 'tienda');      // Nombre de la base de datos que creamos anteriormente
define('DB_USER', 'root');        // Usuario de MySQL (cambiar si es necesario)
define('DB_PASS', '');            // Contraseña del usuario (dejar vacío en XAMPP por defecto)

?>
```

---

## 2. Clase Database (`core/Database.php`)

```php
<?php

// core/Database.php
// Clase encargada de manejar la conexión a la base de datos.
// Implementa el patrón de diseño "Singleton" para garantizar que solo exista UNA conexión activa durante toda la ejecución,
// evitando abrir múltiples conexiones innecesarias que consumen recursos.

require_once 'config/config.php';

class Database
{
    // Propiedad estática que almacenará la única instancia de esta clase
    private static $instance = null;

    // Propiedad que almacenará el objeto PDO (la conexión activa)
    private $connection;

    /**
     * Constructor privado: previene que se creen instancias desde fuera de la clase.
     * Aquí es donde realmente establecemos la conexión con MySQL.
     */
    private function __construct()
    {
        try {
            // Creamos una nueva instancia de PDO con las constantes definidas en config.php
            // El parámetro 'charset=utf8' asegura la correcta codificación de caracteres

            $this->connection = new PDO(
                "mysql:host=" . DB_HOST . ";dbname=" . DB_NAME . ";charset=utf8",
                DB_USER,
                DB_PASS
            );

            // Configuramos PDO para que lance excepciones cuando ocurra un error (muy útil para depurar)
            $this->connection->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

            // Establecemos el modo de fetch por defecto como asociativo (FETCH_ASSOC)
            // Así no tenemos que especificarlo en cada consulta
            $this->connection->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);

        } catch (PDOException $e) {
            // Si la conexión falla (ej: servidor caído, credenciales incorrectas), detenemos la ejecución
            // y mostramos un mensaje amigable (en producción, conviene loguear el error en lugar de mostrarlo)
            die("Error crítico al conectar con la base de datos: " . $e->getMessage());
        }
    }

    /**
     * Método estático para obtener la instancia única de la clase (Singleton).
     * Si no existe una instancia, la crea; si ya existe, la retorna.
     * @return Database La instancia única de la conexión.
     */
    public static function getInstance()
    {
        if (self::$instance === null) {
            // Creamos la instancia llamando al constructor privado
            self::$instance = new self();
        }
        return self::$instance;
    }

    /**
     * Obtiene el objeto PDO de la conexión activa.
     * Este es el método que usarán los Modelos para ejecutar consultas.
     * @return PDO El objeto de conexión PDO.
     */
    public function getConnection()
    {
        return $this->connection;
    }

    /**
     * Método opcional para cerrar la conexión manualmente.
     * Generalmente PHP la cierra al finalizar el script, pero puede ser útil en procesos largos.
     */
    public function closeConnection()
    {
        $this->connection = null;
    }
}

?>
```

---

## 3. Modelo (`models/ProductoModel.php`)

```php
<?php
// models/ProductoModel.php
// Este es el Modelo. Su responsabilidad es comunicarse directamente con la base de datos
// para realizar operaciones CRUD sobre la tabla 'productos'. No contiene lógica de presentación.

// Importamos la clase Database para obtener la conexión
require_once 'core/Database.php';

class ProductoModel
{
    // Propiedad privada que guardará la conexión PDO
    private $db;

    /**
     * Constructor del Modelo.
     * Al instanciar el modelo, obtenemos la conexión activa a través del Singleton Database.
     */
    public function __construct()
    {
        // Obtenemos la instancia única de Database y extraemos el objeto PDO
        $this->db = Database::getInstance()->getConnection();
    }

    /**
     * Obtiene todos los productos ordenados por ID descendente (los más nuevos primero).
     * @return array Un arreglo con todos los registros de la tabla.
     */
    public function getAll()
    {
        // Preparamos la consulta SQL
        $stmt = $this->db->prepare("SELECT * FROM productos ORDER BY id DESC");
        // Ejecutamos la consulta
        $stmt->execute();
        // Devolvemos todos los registros en un arreglo asociativo
        return $stmt->fetchAll();
    }

    /**
     * Busca un producto específico por su ID.
     * @param int $id El identificador único del producto.
     * @return array|null Los datos del producto en arreglo asociativo, o null si no existe.
     */
    public function getById($id)
    {
        // Usamos un marcador de posición (?) para prevenir inyecciones SQL
        $stmt = $this->db->prepare("SELECT * FROM productos WHERE id = ?");
        // Ejecutamos pasando el ID como parámetro
        $stmt->execute([$id]);
        // Retornamos el primer registro encontrado (o false/null si no hay)
        return $stmt->fetch();
    }

    /**
     * Inserta un nuevo producto en la base de datos.
     * @param string $nombre Nombre del producto.
     * @param float $precio Precio del producto.
     * @param int $stock Cantidad disponible en inventario.
     * @return bool True si la inserción fue exitosa, False en caso contrario.
     */
    public function create($nombre, $precio, $stock)
    {
        $stmt = $this->db->prepare("INSERT INTO productos (nombre, precio, stock) VALUES (?, ?, ?)");
        // Ejecutamos la sentencia con los valores proporcionados
        return $stmt->execute([$nombre, $precio, $stock]);
    }

    /**
     * Actualiza los datos de un producto existente.
     * @param int $id ID del producto a modificar.
     * @param string $nombre Nuevo nombre.
     * @param float $precio Nuevo precio.
     * @param int $stock Nuevo stock.
     * @return bool True si la actualización fue exitosa.
     */
    public function update($id, $nombre, $precio, $stock)
    {
        // El ID va al final de los parámetros para asociarlo al WHERE
        $stmt = $this->db->prepare("UPDATE productos SET nombre = ?, precio = ?, stock = ? WHERE id = ?");
        return $stmt->execute([$nombre, $precio, $stock, $id]);
    }

    /**
     * Elimina un producto de la tabla por su ID.
     * @param int $id ID del producto a eliminar.
     * @return bool True si la eliminación fue exitosa.
     */
    public function delete($id)
    {
        $stmt = $this->db->prepare("DELETE FROM productos WHERE id = ?");
        return $stmt->execute([$id]);
    }
}
?>
```

---

## 4. Controlador (`controllers/ProductoController.php`)

```php
<?php
// controllers/ProductoController.php
// El Controlador actúa como un intermediario entre el Modelo (datos) y la Vista (interfaz).
// Recibe las peticiones del usuario (desde index.php), procesa la lógica,
// obtiene datos del modelo si es necesario, y carga la vista correspondiente.

// Incluimos el modelo para poder usarlo
require_once 'models/ProductoModel.php';

class ProductoController
{
    // Almacena una instancia del modelo para reutilizarla en todos los métodos
    private $model;

    /**
     * Constructor: Inicializa el modelo para que esté disponible en toda la clase.
     */
    public function __construct()
    {
        $this->model = new ProductoModel();
    }

    /**
     * Acción por defecto: Muestra la lista completa de productos.
     * Obtiene los datos mediante el modelo y los envía a la vista 'index'.
     */
    public function index()
    {
        // Recuperamos todos los productos
        $productos = $this->model->getAll();
        // Cargamos la vista (dentro de ella tendremos acceso a la variable $productos)
        include 'views/productos/index.php';
    }

    /**
     * Acción para mostrar el formulario de creación de un nuevo producto.
     * Solo carga la vista del formulario vacío.
     */
    public function crear()
    {
        include 'views/productos/crear.php';
    }

    /**
     * Acción para procesar el envío del formulario de creación.
     * Toma los datos enviados por POST, los valida (básicamente) y los guarda en la BD.
     */
    public function store()
    {
        // Verificamos que la solicitud sea de tipo POST para evitar accesos directos por URL
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            // Recogemos los datos del formulario. Usamos el operador de fusión null (??) para asignar un valor por defecto.
            $nombre = $_POST['nombre'] ?? '';
            $precio = $_POST['precio'] ?? 0;
            $stock = $_POST['stock'] ?? 0;

            // Llamamos al modelo para insertar el nuevo registro
            if ($this->model->create($nombre, $precio, $stock)) {
                // Si todo fue bien, redirigimos al listado principal usando una cabecera HTTP
                header('Location: index.php?action=index');
                exit; // Detenemos la ejecución del script
            } else {
                // Si ocurre un error, mostramos un mensaje (en un proyecto real se suele redirigir con un mensaje de error)
                echo "Error al guardar el producto. Revise los datos.";
            }
        } else {
            // Si alguien intenta acceder a store sin POST, lo redirigimos al inicio
            header('Location: index.php?action=index');
            exit;
        }
    }

    /**
     * Acción para mostrar el formulario de edición con los datos cargados.
     * Recibe el ID del producto por GET y carga sus datos en el formulario.
     */
    public function editar()
    {
        // Obtenemos el ID de la URL (ej: index.php?action=editar&id=5)
        $id = $_GET['id'] ?? 0;

        if ($id > 0) {
            // Buscamos el producto por su ID
            $producto = $this->model->getById($id);

            if ($producto) {
                // Si existe, cargamos la vista de edición y le pasamos el producto
                include 'views/productos/editar.php';
            } else {
                // Si no existe, redirigimos al listado
                header('Location: index.php?action=index');
                exit;
            }
        } else {
            // Si no se proporcionó un ID válido, redirigimos
            header('Location: index.php?action=index');
            exit;
        }
    }

    /**
     * Acción para procesar el envío del formulario de edición.
     * Actualiza los datos del producto en la base de datos.
     */
    public function update()
    {
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            // Recogemos los datos, incluyendo el ID que viene en un campo oculto (hidden)
            $id = $_POST['id'] ?? 0;
            $nombre = $_POST['nombre'] ?? '';
            $precio = $_POST['precio'] ?? 0;
            $stock = $_POST['stock'] ?? 0;

            if ($id > 0) {
                // Ejecutamos la actualización en el modelo
                if ($this->model->update($id, $nombre, $precio, $stock)) {
                    // Redirigimos al listado si fue exitoso
                    header('Location: index.php?action=index');
                    exit;
                } else {
                    echo "Error al actualizar el producto.";
                }
            } else {
                echo "ID de producto inválido.";
            }
        } else {
            header('Location: index.php?action=index');
            exit;
        }
    }

    /**
     * Acción para eliminar un producto.
     * Recibe el ID por GET y llama al modelo para borrar el registro.
     */
    public function delete()
    {
        $id = $_GET['id'] ?? 0;

        if ($id > 0) {
            if ($this->model->delete($id)) {
                // Redirigimos al listado después de eliminar
                header('Location: index.php?action=index');
                exit;
            } else {
                echo "Error al eliminar el producto.";
            }
        } else {
            header('Location: index.php?action=index');
            exit;
        }
    }
}
?>
```

---

## 5. Vistas

### 5.1. Listado (`views/productos/index.php`)

```php
<!-- views/productos/index.php -->
<!-- Vista principal que muestra todos los productos en una tabla HTML -->

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestión de Productos</title>
    <!-- Estilos básicos para mejorar la apariencia de la tabla y botones -->
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        table { border-collapse: collapse; width: 100%; max-width: 800px; }
        th, td { border: 1px solid #ddd; padding: 10px; text-align: left; }
        th { background-color: #f2f2f2; }
        .btn {
            display: inline-block;
            padding: 6px 12px;
            text-decoration: none;
            background-color: #007bff;
            color: white;
            border-radius: 4px;
            font-size: 14px;
            margin-right: 5px;
        }
        .btn-danger { background-color: #dc3545; }
        .btn-success { background-color: #28a745; }
        .mb-3 { display: inline-block; margin-bottom: 15px; }
    </style>
</head>
<body>
    <h1>📦 Lista de Productos</h1>

    <!-- Enlace para ir al formulario de creación -->
    <a href="index.php?action=crear" class="btn btn-success mb-3">➕ Crear Nuevo Producto</a>

    <!-- Verificamos si el arreglo de productos está vacío -->
    <?php if (empty($productos)): ?>
        <p><em>No hay productos registrados en la base de datos.</em></p>
    <?php else: ?>
        <table>
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Nombre</th>
                    <th>Precio (€)</th>
                    <th>Stock</th>
                    <th>Acciones</th>
                </tr>
            </thead>
            <tbody>
                <!-- Recorremos cada producto usando la sintaxis alternativa de PHP -->
                <?php foreach ($productos as $producto): ?>
                <tr>
                    <!-- htmlspecialchars previene ataques XSS si los datos contienen caracteres especiales -->
                    <td><?= htmlspecialchars($producto['id']) ?></td>
                    <td><?= htmlspecialchars($producto['nombre']) ?></td>
                    <td><?= htmlspecialchars(number_format($producto['precio'], 2)) ?></td>
                    <td><?= htmlspecialchars($producto['stock']) ?></td>
                    <td>
                        <!-- Botón editar: pasa el ID por GET -->
                        <a href="index.php?action=editar&id=<?= $producto['id'] ?>" class="btn">✏️ Editar</a>
                        <!-- Botón eliminar: usa confirm() de JS para evitar borrados accidentales -->
                        <a href="index.php?action=delete&id=<?= $producto['id'] ?>" class="btn btn-danger" onclick="return confirm('¿Estás seguro de eliminar este producto?')">🗑️ Eliminar</a>
                    </td>
                </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    <?php endif; ?>
</body>
</html>
```

### 5.2. Crear (`views/productos/crear.php`)

```php
<!-- views/productos/crear.php -->
<!-- Vista que contiene el formulario para agregar un nuevo producto -->
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Crear Producto</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        form { max-width: 400px; margin: 20px 0; }
        label { display: block; margin-bottom: 15px; font-weight: bold; }
        input[type="text"], input[type="number"] {
            width: 100%;
            padding: 8px;
            margin-top: 5px;
            box-sizing: border-box;
            border: 1px solid #ccc;
            border-radius: 4px;
        }
        button {
            padding: 10px 20px;
            background-color: #28a745;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 16px;
        }
        button:hover { background-color: #218838; }
        a { display: inline-block; margin-top: 15px; color: #007bff; }
    </style>
</head>
<body>
    <h1>➕ Crear Nuevo Producto</h1>

    <!-- El formulario envía los datos por POST a la acción 'store' del controlador -->
    <form action="index.php?action=store" method="POST">
        <label>
            Nombre del Producto:
            <input type="text" name="nombre" placeholder="Ej: Laptop Gamer" required>
        </label>
        <label>
            Precio (en euros):
            <input type="number" step="0.01" name="precio" placeholder="0.00" required>
        </label>
        <label>
            Stock Disponible:
            <input type="number" name="stock" placeholder="0" required>
        </label>
        <button type="submit">💾 Guardar Producto</button>
    </form>

    <!-- Enlace para regresar al listado sin guardar -->
    <a href="index.php?action=index">⬅️ Volver al listado</a>
</body>
</html>
```

### 5.3. Editar (`views/productos/editar.php`)

```php
<!-- views/productos/editar.php -->
<!-- Vista que muestra el formulario de edición con los datos del producto precargados -->
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Editar Producto</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        form { max-width: 400px; margin: 20px 0; }
        label { display: block; margin-bottom: 15px; font-weight: bold; }
        input[type="text"], input[type="number"] {
            width: 100%;
            padding: 8px;
            margin-top: 5px;
            box-sizing: border-box;
            border: 1px solid #ccc;
            border-radius: 4px;
        }
        button {
            padding: 10px 20px;
            background-color: #007bff;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 16px;
        }
        button:hover { background-color: #0069d9; }
        a { display: inline-block; margin-top: 15px; color: #007bff; }
    </style>
</head>
<body>
    <h1>✏️ Editar Producto (ID: <?= htmlspecialchars($producto['id']) ?>)</h1>

    <!-- El formulario envía por POST a la acción 'update' del controlador -->
    <form action="index.php?action=update" method="POST">
        <!-- Campo oculto para enviar el ID del producto que estamos editando -->
        <input type="hidden" name="id" value="<?= htmlspecialchars($producto['id']) ?>">

        <label>
            Nombre del Producto:
            <!-- El atributo 'value' se rellena con los datos actuales de la base de datos -->
            <input type="text" name="nombre" value="<?= htmlspecialchars($producto['nombre']) ?>" required>
        </label>
        <label>
            Precio (en euros):
            <input type="number" step="0.01" name="precio" value="<?= htmlspecialchars($producto['precio']) ?>" required>
        </label>
        <label>
            Stock Disponible:
            <input type="number" name="stock" value="<?= htmlspecialchars($producto['stock']) ?>" required>
        </label>
        <button type="submit">🔄 Actualizar Producto</button>
    </form>

    <!-- Enlace para cancelar y volver al listado -->
    <a href="index.php?action=index">⬅️ Volver al listado</a>
</body>
</html>
```

---

## 6. Punto de entrada (`index.php`) - Router

```php
<?php
// index.php
// Este es el Front Controller. Todas las peticiones del usuario pasan por aquí.
// Lee el parámetro 'action' de la URL y ejecuta el método correspondiente en el controlador.

// Incluimos el controlador principal
require_once 'controllers/ProductoController.php';

// Instanciamos el controlador
$controller = new ProductoController();

// Obtenemos la acción desde la URL. Si no se especifica, usamos 'index' por defecto.
// Ejemplo: index.php?action=crear  ->  $action = 'crear'
$action = $_GET['action'] ?? 'index';

// Enrutamos la petición al método adecuado usando un switch
switch ($action) {
    case 'index':
        // Listar todos los productos
        $controller->index();
        break;
    case 'crear':
        // Mostrar formulario de creación
        $controller->crear();
        break;
    case 'store':
        // Procesar el guardado de un nuevo producto (POST)
        $controller->store();
        break;
    case 'editar':
        // Mostrar formulario de edición con datos precargados
        $controller->editar();
        break;
    case 'update':
        // Procesar la actualización de un producto (POST)
        $controller->update();
        break;
    case 'delete':
        // Procesar la eliminación de un producto (GET)
        $controller->delete();
        break;
    default:
        // Si la acción no está definida, mostramos un error 404 amigable
        http_response_code(404);
        echo "Error 404: La acción solicitada no existe.";
        break;
}
?>
```
