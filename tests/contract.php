<?php

declare(strict_types=1);

use Surface\Widgets\Widgets;

require ($argv[1] ?? dirname(__DIR__) . '/vendor/autoload.php');
require_once dirname(__DIR__) . '/src/Widgets.php';

function surface_native_call(string $plugin, string $op, string $payload): string
{
    if ($plugin !== 'widgets' || $op === 'poll') {
        throw new LogicException('Unexpected route');
    }
    json_decode($payload, true, flags: JSON_THROW_ON_ERROR);
    return '{"ok":true,"value":null}';
}

Widgets::update('Today', 'Three tasks left');
Widgets::pin();
try {
    Widgets::update('', 'test');
    throw new LogicException('Invalid input accepted');
} catch (InvalidArgumentException) {
}

echo "Widgets contract passed\n";
