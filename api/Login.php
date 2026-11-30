<?php
include_once "Config.php";

class ValidaLogin {
    public $Email;
    public $Pass;

    public function ValidateEmail(string $Email) {
        if (strlen($Email) <= 0) {
            return "Preencha o campo E-mail";
        } elseif (strlen($Email) >= 256) {
            return "Campo E-mail inválido";
        } elseif (!filter_var($Email, FILTER_VALIDATE_EMAIL)) {
            return "Campo E-mail inválido";
        }
        return "";
    }

    public function ValidatePass(string $Pass) {
        if (strlen($Pass) <= 0) {
            return "Preencha o campo Senha";
        } elseif (strlen($Pass) < 6) {
            return "A senha deve ter pelo menos 6 caracteres";
        }
        return "";
    }
}

$ValidaLogin = new ValidaLogin();
$erros = [];

$erroEmail = $ValidaLogin->ValidateEmail($_POST['email'] ?? '');
if (!empty($erroEmail)) {
    $erros['email'] = $erroEmail;
}

$erroSenha = $ValidaLogin->ValidatePass($_POST['password'] ?? '');
if (!empty($erroSenha)) {
    $erros['senha'] = $erroSenha;
}

if (empty($erros)) {
    echo json_encode(['sucesso' => true]);
} else {
    echo json_encode([
        'sucesso' => false,
        'erros' => $erros
    ]);
}
