A pasta api, dentro do httdocs, ela que vai conter os códigos PHP
Para rodar o PHP junto com o dart, há varias maneiras, a maneira que eu utilizei foi essa.
1 - Na pasta httdocs do xampp, eu criei uma pasta chamada api, criei o arquivo mensagem.php(só para conectar tudo)
2 - No terminal do dart eu rodei o comando: flutter pub add http
3 - 

---- SQL ---- 
create database PrivateGarage
CREATE TABLE Users(
    Id INT AUTO_INCREMENT PRIMARY KEY,
    Email VARCHAR(256) NOT NULL,
    PASS VARCHAR(255) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP, 
    UpdatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, 
    CONSTRAINT uq_email UNIQUE (Email) ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    -----
    CREATE TABLE Cars (
    IDCar INT AUTO_INCREMENT PRIMARY KEY,
    UserId INT NOT NULL,
    MAKE VARCHAR(80) NOT NULL,
    MODEL VARCHAR(80) NOT NULL,
    YEAR INT NOT NULL,
    Licence_Plate VARCHAR(10) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_Plate UNIQUE (Licence_Plate),
    CONSTRAINT FK_VEHICLES_USER 
        FOREIGN KEY (UserId) REFERENCES Users(Id)
        ON DELETE CASCADE 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
