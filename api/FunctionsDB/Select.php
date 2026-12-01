<?php 

class CheckIfExistUser {
    public function CheckEmail(STRING $Email, PDO $Connection) {
        $SqlEmail = "SELECT Email FROM users WHERE Email = :email LIMIT 1";
        $QueryEmail = $Connection->prepare($SqlEmail);
        $QueryEmail->bindParam(':email', $Email, PDO::PARAM_STR);
        $QueryEmail->execute();
        if ($QueryEmail->fetch(PDO::FETCH_ASSOC)) {
            return true;
        } else {
            return false;
        }
    } 
    public function CheckPass(string $Email, string $Pass, PDO $Connection) {
    $SqlPass = "SELECT PASS FROM users WHERE Email = :email LIMIT 1";
    $QueryPass = $Connection->prepare($SqlPass);
    $QueryPass->bindParam(':email', $Email, PDO::PARAM_STR);
    $QueryPass->execute();

    $usuario = $QueryPass->fetch(PDO::FETCH_ASSOC);

    if ($usuario && password_verify($Pass, $usuario['PASS'])) {
        return true;
    } else {
        return false;
    }
}
public function GetUserByEmail(string $Email, PDO $Connection) {
    $Sql = "SELECT Id, Name FROM users WHERE Email = :email LIMIT 1";
    $Query = $Connection->prepare($Sql);
    $Query->bindParam(':email', $Email, PDO::PARAM_STR);
    $Query->execute();
    return $Query->fetch(PDO::FETCH_ASSOC);
}

}
$CheckUser = new CheckIfExistUser();
