<?php
class InsertUser {
    public function RegisterUser(string $Email, string $Pass, string $Nome, PDO $Connection) {
        try {
            $Connection->beginTransaction(); 
            $QueryInsertUser = $Connection->prepare('
                INSERT INTO users (Email, PASS, Name)
                VALUES (:Email, :Password, :Name)
            ');
            $QueryInsertUser->execute(array(
                ':Email' => $Email,
                ':Password' => $Pass,
                ':Name' => $Nome
            ));
            $novoId = $Connection->lastInsertId();
            $Connection->commit();
            return $novoId;
        } catch (Exception $e) {
            $Connection->rollBack();
            return false;
        }
    }
}
$InsertUser = new InsertUser();

class InsertCar {
    public function RegisterCar(int $UserId, string $Mark, int $Year, PDO $Connection) {
        try {
            $Connection->beginTransaction();
            $QueryInsertCar = $Connection->prepare('
                INSERT INTO cars (UserId, marca, YEAR)
                VALUES (:IdUser, :Mark, :Year)
            ');
            $QueryInsertCar->execute([
                ':IdUser' => $UserId,
                ':Mark' => $Mark,
                ':Year' => $Year
            ]);
            $Connection->commit();
            return true;
        } catch (Exception $e) {
            $Connection->rollBack();
            return $e->getMessage();
        }
    }
}
$InsertCar = new InsertCar();
