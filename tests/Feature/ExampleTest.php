<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Inertia\Testing\AssertableInertia as Assert;
use Tests\TestCase;

class ExampleTest extends TestCase
{
    use RefreshDatabase;

    public function test_home_shows_the_crest_page(): void
    {
        $this->get(route('home'))
            ->assertOk()
            ->assertInertia(fn (Assert $page) => $page->component('Home'));
    }

    public function test_former_blog_urls_are_gone(): void
    {
        $this->get('/posts')->assertNotFound();
        $this->get('/posts/2026.php')->assertNotFound();
        $this->getJson('/api/v1/posts')->assertNotFound();
    }
}
