<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

$host = 'localhost';
$db   = 'movies';
$user = 'root';
$pass = '';
$dsn = "mysql:host=$host;dbname=$db;charset=utf8mb4";
$pdo = new PDO($dsn, $user, $pass, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $name = $_POST['name'] ?? 'no-name';
    $description = $_POST['description'] ?? '';

    if (!isset($_FILES['video'])) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'فایل ویدیو ارسال نشده']);
        exit;
    }

    $file = $_FILES['video'];
    $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
    $allowed = ['mp4','mov','webm','mkv'];
    if (!in_array($ext, $allowed)) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'فرمت فایل مجاز نیست']);
        exit;
    }

    $newName = time() . '_' . bin2hex(random_bytes(6)) . '.' . $ext;
    $uploadDir = __DIR__ . '/uploads/';
    if (!is_dir($uploadDir)) mkdir($uploadDir, 0755, true);

    $targetPath = $uploadDir . $newName;
    if (!move_uploaded_file($file['tmp_name'], $targetPath)) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'ذخیره فایل با خطا مواجه شد']);
        exit;
    }

    $publicUrl = (isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] === 'on' ? "https" : "http")
                 . "://{$_SERVER['HTTP_HOST']}" . dirname($_SERVER['SCRIPT_NAME']) . "/uploads/" . $newName;

    $stmt = $pdo->prepare("INSERT INTO videos (name, description, file_path) VALUES (?, ?, ?)");
    $stmt->execute([$name, $description, $publicUrl]);
    $id = $pdo->lastInsertId();

    echo json_encode([
      'success' => true,
      'id' => $id,
      'file_path' => $publicUrl
    ]);
    exit;
}
echo json_encode(['success'=>false, 'message'=>'فقط متد POST پذیرفته می‌شود']);
