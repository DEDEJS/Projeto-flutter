<?php
include_once "Config.php";

class ValidaCadastro {
    public function ValidateName(string $Nome) {
       if(strlen($Nome) <= 2 || strlen($Nome) >= 50 || !preg_match("/^[\p{L} ]+$/u", $name)) {
         return "Nome Inválido";
        }  
        return "";
    }

    public function ValidateEmail(string $Email) {
        if (strlen($Email) <= 0) {
            return "Preencha o campo E-mail";
        } else if (strlen($Email) >= 256) {
            return "Campo E-mail inválido";
        } else if (!filter_var($Email, FILTER_VALIDATE_EMAIL)) {
            return "Campo E-mail inválido";
        }
        return "";
    }

    public function ValidatePass(string $Pass) {
        if (strlen($Pass) <= 0) {
            return "Preencha o campo Senha";
        } else if (strlen($Pass) < 6) {
            return "A senha deve ter pelo menos 6 caracteres";
        }
        return "";
    }
}

$ValidaCadastro = new ValidaCadastro();
$erros = [];

$erroNome = $ValidaCadastro->ValidateName($_POST['name'] ?? '');
if (!empty($erroNome)) {
    $erros['nome'] = $erroNome;
}

$erroEmail = $ValidaCadastro->ValidateEmail($_POST['email'] ?? '');
if (!empty($erroEmail)) {
    $erros['email'] = $erroEmail;
}

$erroSenha = $ValidaCadastro->ValidatePass($_POST['password'] ?? '');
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
