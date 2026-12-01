<?php
include_once "Config.php";
include_once "Banco/Banco.php";

$acao = $_POST['acao'] ?? $_GET['acao'] ?? '';

if ($acao === 'adicionar') {
    $idUser = (int)($_POST['user_id'] ?? 0);
    $idFriend = (int)($_POST['friend_id'] ?? 0);

    if ($idUser <= 0 || $idFriend <= 0 || $idUser === $idFriend) {
        echo json_encode(['sucesso' => false, 'mensagem' => 'ID de amigo inválido']);
        exit;
    }

    try {
        // Verifica se o amigo existe na tabela Users
        $check = $Connection->prepare("SELECT Name FROM Users WHERE Id = :id LIMIT 1");
        $check->execute([':id' => $idFriend]);
        $amigo = $check->fetch(PDO::FETCH_ASSOC);

        if (!$amigo) {
            echo json_encode(['sucesso' => false, 'mensagem' => 'Usuário não encontrado']);
            exit;
        }

        // Insere amizade nos dois sentidos já como 'aceito' para aparecer no mapa na hora
        $sql = "INSERT IGNORE INTO Friends (IdUsers, IdFriend, status) VALUES (:u1, :f1, 'aceito'), (:u2, :f2, 'aceito')";
        $stmt = $Connection->prepare($sql);
        $stmt->execute([
            ':u1' => $idUser,
            ':f1' => $idFriend,
            ':u2' => $idFriend,
            ':f2' => $idUser
        ]);

        echo json_encode([
            'sucesso' => true,
            'mensagem' => 'Agora você e ' . $amigo['Name'] . ' são amigos!'
        ]);
    } catch (Exception $e) {
        echo json_encode(['sucesso' => false, 'mensagem' => 'Erro ao adicionar: ' . $e->getMessage()]);
    }

} elseif ($acao === 'listar') {
    $idUser = (int)($_GET['user_id'] ?? $_POST['user_id'] ?? 0);

    try {
        $sql = "SELECT u.Id, u.Name, u.Email, u.Latitude, u.Longitude
                FROM Friends f
                INNER JOIN Users u ON u.Id = f.IdFriend
                WHERE f.IdUsers = :idUser AND f.status = 'aceito'";
        $stmt = $Connection->prepare($sql);
        $stmt->execute([':idUser' => $idUser]);
        $amigos = $stmt->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode(['sucesso' => true, 'amigos' => $amigos]);
    } catch (Exception $e) {
        echo json_encode(['sucesso' => false, 'amigos' => []]);
    }
}
