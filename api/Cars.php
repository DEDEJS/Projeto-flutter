<?php
include_once "Config.php";
include_once "Banco/Banco.php";

$userId = (int)($_GET['user_id'] ?? 0);

if ($userId <= 0) {
    echo json_encode(['sucesso' => false, 'cars' => []]);
    exit;
}

try {
    $stmt = $Connection->prepare("SELECT marca, YEAR FROM cars WHERE UserId = :id");
    $stmt->execute([':id' => $userId]);
    $carros = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        'sucesso' => true,
        'cars' => $carros
    ]);
} catch (Exception $e) {
    echo json_encode(['sucesso' => false, 'cars' => []]);
}
