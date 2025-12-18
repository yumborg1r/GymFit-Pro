<?php
require_once 'includes/Database.php';

$database = new Database();
$db = $database->getConnection();

if (!$db) {
    echo "❌ Database connection failed!<br>";
    exit();
}

echo "✅ Database connection successful!<br><br>";

$tables = ['users', 'subscription_plans', 'user_subscriptions', 'workout_plans', 'machines'];
$missing = [];

foreach ($tables as $table) {
    $result = $db->query("SHOW TABLES LIKE '$table'");
    if ($result->rowCount() > 0) {
        echo "✅ Table '$table' exists.<br>";
        
        // Check if data exists in users
        if ($table === 'users') {
            $count = $db->query("SELECT COUNT(*) FROM users")->fetchColumn();
            echo "--- Total users: $count<br>";
            
            $admin = $db->query("SELECT * FROM users WHERE username = 'admin'")->fetch(PDO::FETCH_ASSOC);
            if ($admin) {
                echo "--- Admin account found: Yes<br>";
            } else {
                echo "--- Admin account found: ❌ (Default data missing)<br>";
            }
        }
    } else {
        echo "❌ Table '$table' is MISSING!<br>";
        $missing[] = $table;
    }
}

echo "<br>";
if (empty($missing)) {
    echo "<b>🎉 Everything looks good! Your import was successful.</b>";
} else {
    echo "<b>⚠️ Some tables are missing. Please try importing database/schema.sql again.</b>";
}
?>
