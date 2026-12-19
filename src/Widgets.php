<?php

declare(strict_types=1);

namespace Surface\Widgets;

use InvalidArgumentException;
use Surface\Native;
use Surface\NativeRequest;

final class Widgets
{
    public static function update(string $title, string $body): NativeRequest
    {
        if (trim($title) === '' || strlen($title) > 120 || strlen($body) > 1024) {
            throw new InvalidArgumentException('Invalid widget text.');
        }
        return Native::request('widgets', 'update', compact('title', 'body'));
    }

    public static function pin(): NativeRequest
    {
        return Native::request('widgets', 'pin');
    }
}
