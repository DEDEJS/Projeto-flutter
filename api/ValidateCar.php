<?php 
include_once "Config.php";
include_once "FunctionsDB/Insert.php";
include_once "Banco/Banco.php";

class ValidateFormCar {
    public function FormCarMark(string $Mark) {
        $ArrayMark = [
            "---",
            "Audi",
            "Bmw",
            "Chevrolet",
            "Fiat",
            "Ford",
            "Honda",
            "Hyundai",
            "Jeep",
            "Kia",
            "Mercedes-Bens",
            "Renault",
            "Volkswagen"
        ];

        if ($Mark === "" || $Mark === $ArrayMark[0]) {
            return "Escolha uma marca";
        } elseif (!in_array($Mark, $ArrayMark)) {
            return "Escolha uma marca válida";
        }

        return "";
    }

    public function FormCarYear(string $YEAR) {
        $ano = preg_replace('/[^0-9]/', '', $YEAR);

        if (strlen($ano) === 4 && (int)$ano >= 1900 && (int)$ano <= (int)date('Y') + 1) {
            return "";
        } else {
            return "Ano inválido";
        }
    }
}

$FormCar = new ValidateFormCar();
$erros = [];

$ErrorMark = $FormCar->FormCarMark($_POST['marca'] ?? '');
if (!empty($ErrorMark)) {
    $erros['marca'] = $ErrorMark;
}

$ErrorYear = $FormCar->FormCarYear($_POST['ano'] ?? '');
if (!empty($ErrorYear)) {
    $erros['ano'] = $ErrorYear;
}

if (empty($erros)) {
    $userId = (int)($_POST['user_id'] ?? 0);
    $marca = $_POST['marca'] ?? '';
    $ano = (int)($_POST['ano'] ?? 0);

    $InsertCar->RegisterCar($userId, $marca, $ano, $Connection);
    echo json_encode(['sucesso' => true]);
}

