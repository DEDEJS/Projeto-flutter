# PrivateGarage 🚗

Projeto desenvolvido com **Flutter (Dart)** no front-end e **PHP + MySQL** no back-end para gerenciamento de garagem privada e conexão entre amigos.

---
# Para Que Serve o PrivateGarage 🚗

• O Problema: Em viagens com dois ou mais carros, paradas imprevistas (abastecer, ir ao banheiro, trânsito) fazem o grupo se separar e depender de mensagens perigosas ao volante para se reencontrar.

• A Solução: Um mapa estilo Google Maps onde apenas amigos conectados veem a localização exata e o veículo uns dos outros em tempo real, garantindo que ninguém fique para trás.

## 🛠️ Como configurar e rodar o projeto

Existem várias maneiras de integrar o Flutter com PHP. Neste projeto, foi utilizado o ambiente local com **XAMPP**:

1. **Back-end (PHP):**
   * Dentro da pasta `htdocs` do XAMPP, crie uma pasta chamada `api` (ela armazenará todos os scripts PHP).
   * Crie o arquivo inicial `mensagem.php` dentro de `htdocs/api/` para testar a conexão entre o app e o servidor.

2. **Front-end (Flutter/Dart):**
   * No terminal do projeto Flutter, instale o pacote `http` (responsável pelas requisições web como `GET` e `POST`):
     ```bash
     flutter pub add http
     ```

3. **Banco de Dados (MySQL):**
   * Inicie o módulo **MySQL** no painel do XAMPP, acesse o **phpMyAdmin** e execute o script SQL abaixo.

4. **QRCODE, SCANNER, MAPA, GPS**
* flutter pub add qr_flutter mobile_scanner flutter_map latlong2 geolocator

5. **AndroidManifest**
* <uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.CAMERA"/>

6. **gps**
* flutter pub add url_launcher

---

## 🗄️ Estrutura do Banco de Dados (SQL)

```sql
CREATE DATABASE IF NOT EXISTS PrivateGarage 
DEFAULT CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE PrivateGarage;

-- Tabela de Usuários
CREATE TABLE users (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(256) NOT NULL,
    PASS VARCHAR(255) NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP, 
    UpdatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, 
    CONSTRAINT uq_email UNIQUE (Email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- Tabela de Veículos
CREATE TABLE Cars (
    IDCar INT AUTO_INCREMENT PRIMARY KEY,
    UserId INT NOT NULL,
    MAKE VARCHAR(80) NOT NULL,
    MODEL VARCHAR(80) NOT NULL,
    YEAR INT NOT NULL,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_Plate UNIQUE (Licence_Plate),
    CONSTRAINT FK_VEHICLES_USER 
        FOREIGN KEY (UserId) REFERENCES Users(Id)
        ON DELETE CASCADE 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabela de Amizades
CREATE TABLE Friends (
    ID INT AUTO_INCREMENT PRIMARY KEY,
    IdUsers INT NOT NULL,
    IdFriend INT NOT NULL,
    status ENUM('pendente', 'aceito') DEFAULT 'pendente',
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_Amizade UNIQUE (IdUsers, IdFriend),
    CONSTRAINT fk_User FOREIGN KEY (IdUsers) REFERENCES Users(Id) ON DELETE CASCADE,
    CONSTRAINT fk_Friend FOREIGN KEY (IdFriend) REFERENCES Users(Id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```
ALTER TABLE users 
ADD COLUMN Latitude DOUBLE NULL,
ADD COLUMN Longitude DOUBLE NULL;