/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ["./static/**/*.html", "./src/**/*.js", "./init/src/**/*.js", "node_modules/flowbite/**/*.js"],
  theme: {
    extend: {},
  },
  plugins: [require("flowbite/plugin")],
};
