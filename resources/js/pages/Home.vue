<script setup lang="ts">
import { Head } from '@inertiajs/vue3';
import crest from '../../images/holton-crest.webp';
</script>

<template>
    <Head title="holton.xyz" />
    <main
        class="flex min-h-screen flex-col items-center justify-center bg-[#FDFDFC] px-6 text-[#1b1b18] dark:bg-[#0a0a0a] dark:text-[#EDEDEC]"
    >
        <img
            :src="crest"
            alt="Holton family crest"
            width="451"
            height="720"
            class="h-56 w-auto drop-shadow-sm sm:h-72"
        />
        <h1 class="mt-6 text-2xl font-semibold tracking-wide sm:text-3xl">
            holton.xyz
        </h1>
    </main>
</template>
