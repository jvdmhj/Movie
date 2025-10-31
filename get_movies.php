<?php
header("Content-Type: application/json; charset=UTF-8");

// اطلاعات دیتابیس
$host = "localhost";
$user = "root";       // یوزر XAMPP
$password = "";       // پسورد XAMPP معمولاً خالیه
$dbname = "movies_db"; // حتما اسم دیتابیس خودت رو اینجا بذار

// اتصال به دیتابیس
$conn = new mysqli($host, $user, $password, $dbname);

// بررسی اتصال
if ($conn->connect_error) {
    die(json_encode(["error" => "Connection failed: " . $conn->connect_error]));
}

// کوئری
$sql = "SELECT * FROM movies";
$result = $conn->query($sql);

// چک کردن خطای SQL
if (!$result) {
    die(json_encode(["error" => $conn->error]));
}

// ساخت آرایه برای JSON
$movies = [];
if ($result->num_rows > 0) {
    while ($row = $result->fetch_assoc()) {
        $movies[] = $row;
    }
}

// خروجی JSON
echo json_encode($movies, JSON_UNESCAPED_UNICODE);

$conn->close();
?>
