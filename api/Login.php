<?php
include_once "Config.php";
include_once "FunctionsDB/Select.php";
include_once "Banco/Banco.php";
class ValidaLogin {
    public $Email;
    public $Pass;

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
    $emailDigitado = $_POST['email'] ?? '';
    $senhaDigitada = $_POST['password'] ?? '';

    if ($CheckUser->CheckEmail($emailDigitado, $Connection) === true && 
        $CheckUser->CheckPass($emailDigitado, $senhaDigitada, $Connection) === true) {
        
        $dadosUsuario = $CheckUser->GetUserByEmail($emailDigitado, $Connection);

        echo json_encode([
            'sucesso' => true,
            'usuario' => [
                'id' => $dadosUsuario['Id'],
                'nome' => $dadosUsuario['Name']
            ]
        ]);
    } else {
        echo json_encode([
            'sucesso' => false,
            'erros' => [
                'email' => 'E-mail ou senha inválidos',
                'senha' => 'E-mail ou senha inválidos'
            ]
        ]);
    }
} else {
    echo json_encode([
        'sucesso' => false,
        'erros' => $erros
    ]);
}

