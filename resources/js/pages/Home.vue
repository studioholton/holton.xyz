<script setup lang="ts">
import { Head } from '@inertiajs/vue3';
import { Activity, KeyRound, Wrench } from 'lucide-vue-next';
import crest from '../../images/holton-crest.webp';

// Icon-only links: the label is for screen readers and the hover tooltip.
const links = [
    { href: 'https://tools.holton.xyz', label: 'Tools', icon: Wrench },
    { href: 'https://observe.holton.xyz', label: 'Observe', icon: Activity },
    { href: 'https://secrets.holton.xyz', label: 'Secrets', icon: KeyRound },
];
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
        <nav aria-label="Holton services" class="mt-8">
            <ul class="flex items-center justify-center gap-6">
                <li v-for="link in links" :key="link.href">
                    <a
                        :href="link.href"
                        :aria-label="link.label"
                        :title="link.label"
                        class="flex size-12 items-center justify-center rounded-full border border-[#e3e3e0] text-[#706f6c] transition-colors hover:border-[#1b1b18] hover:text-[#1b1b18] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#1b1b18] dark:border-[#3E3E3A] dark:text-[#A1A09A] dark:hover:border-[#EDEDEC] dark:hover:text-[#EDEDEC] dark:focus-visible:outline-[#EDEDEC]"
                    >
                        <component
                            :is="link.icon"
                            class="size-5"
                            aria-hidden="true"
                        />
                    </a>
                </li>
            </ul>
        </nav>
    </main>
</template>
