import { defineConfig } from 'vite'
import rabbitTEA from '../moonbit-vite.mjs'
import tailwindcss from '@tailwindcss/vite'

export default defineConfig({
    plugins: [
        rabbitTEA(),
        tailwindcss()
    ]
})

