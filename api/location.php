<?php
include_once "Config.php";
include_once "Banco/Banco.php";

$userId = (int)($_POST['user_id'] ?? 0);
$lat = $_POST['latitude'] ?? null;
$lng = $_POST['longitude'] ?? null;

if ($userId <= 0) {
    echo json_encode(['sucesso' => false, 'mensagem' => 'Usuário inválido']);
    exit;
}

try {
    // 1. Se o celular enviou GPS válido, atualiza a posição atual dele no banco
    if ($lat !== null && $lng !== null && $lat !== '' && $lng !== '') {
        $upd = $Connection->prepare("UPDATE Users SET Latitude = :lat, Longitude = :lng WHERE Id = :id");
        $upd->execute([
            ':lat' => (float)$lat,
            ':lng' => (float)$lng,
            ':id' => $userId
        ]);
    }

    // 2. Busca todos os amigos aceitos que já possuem GPS registrado
    $sql = "SELECT u.Id, u.Name, u.Latitude, u.Longitude
            FROM Friends f
            INNER JOIN Users u ON u.Id = f.IdFriend
            WHERE f.IdUsers = :idUser 
              AND f.status = 'aceito' 
              AND u.Latitude IS NOT NULL 
              AND u.Longitude IS NOT NULL";
    $stmt = $Connection->prepare($sql);
    $stmt->execute([':idUser' => $userId]);
    $amigos = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        'sucesso' => true,
        'amigos' => $amigos
    ]);
} catch (Exception $e) {
    echo json_encode(['sucesso' => false, 'mensagem' => $e->getMessage()]);
}
