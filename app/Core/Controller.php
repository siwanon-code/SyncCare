<?php
declare(strict_types=1);

namespace App\Core;

use PDO;

abstract class Controller
{
    protected PDO $pdo;

    public function __construct(?PDO $pdo = null)
    {
        $this->pdo = $pdo ?? Database::connection();
    }
}
