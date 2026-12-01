import { defineConfig } from 'vite'
import rabbitTEA from '../moonbit-vite.mjs'
import tailwindcss from '@tailwindcss/vite'
import server from './server.js';

export default defineConfig(({ command }) => {
  if (command === "serve") server();
  return {
    plugins: [
        rabbitTEA(),
        tailwindcss()
    ],
    server: {
        proxy: {
            '/api': 'http://localhost:3000'
        }
    }
  };
})
