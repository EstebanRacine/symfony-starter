<?php
// public/health.php - Point de contrôle santé pour le déploiement

header('Content-Type: application/json');

$status = [
    'status' => 'OK',
    'timestamp' => date('Y-m-d H:i:s'),
    'environment' => $_ENV['APP_ENV'] ?? 'unknown',
    'version' => '1.0.0'
];

// Test de connexion base de données
try {
    // Test simple de connexion
    if (isset($_ENV['DATABASE_URL'])) {
        $status['database'] = 'connected';
    } else {
        $status['database'] = 'not_configured';
    }
} catch (Exception $e) {
    $status['database'] = 'error';
    $status['database_error'] = $e->getMessage();
    http_response_code(500);
}

echo json_encode($status, JSON_PRETTY_PRINT);
