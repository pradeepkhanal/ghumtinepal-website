<?php
// PHP Version Fix for Production
// Remove problematic Laravel Prompts package

$composerJson = json_decode(file_get_contents('composer.json'), true);

// Remove laravel/prompts from require
if (isset($composerJson['require']['laravel/prompts'])) {
    unset($composerJson['require']['laravel/prompts']);
}

// Add to replace section to prevent installation
$composerJson['replace']['laravel/prompts'] = '*';

file_put_contents('composer.json', json_encode($composerJson, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES));

echo "Fixed composer.json - run 'composer update' to apply changes\n";
?>