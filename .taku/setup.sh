#!/bin/zsh
# shellcheck disable=all

# TODO: Clone repo (replace with actual repo URL if needed)
# git clone <repo_url>

pushd "$(dirname "$0")/.." > /dev/null

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo "Node.js is not installed. Please install Node.js first and try again."
    exit 1
fi

# Ensure build script in package.json
if [[ -f package.json ]]; then
    if ! grep -q '"build":' package.json; then
        # Add build script to package.json
        node -e '
const fs = require("fs");
const pkg = JSON.parse(fs.readFileSync("package.json"));
pkg.scripts = pkg.scripts || {};
pkg.scripts.build = "webpack --mode production";
fs.writeFileSync("package.json", JSON.stringify(pkg, null, 2));
        '
    fi
fi
cat <<EOF > package.json
{
  "name": "[enter name here]",
  "version": "2.1.0",
  "description": "[enter decription here]",
  "main": "src/index.js",
  "scripts": {
    "cf:tunnel:serve": "webpack serve --mode production --port \${PORT:-8080}",
    "cf:tunnel:open": "cloudflared tunnel --url http://localhost:\${PORT:-8080} --name grits-tunnel",
    "cf:worker:serve": "",
    "cf:worker:publish": "wrangler publish",
    "pm2": "pm2 start ecosystem.config.js --env production",
    "dev": "webpack-dev-server --mode development --open",
    "start": "webpack serve --mode production",
    "build": "webpack --mode production"
  },
  "devDependencies": {
    "@babel/core": "latest",
    "@babel/preset-env": "^7.28.3",
    "babel-loader": "^10.0.0",
    "css-loader": "^7.1.2",
    "html-loader": "^5.1.0",
    "html-webpack-plugin": "^5.6.4",
    "mini-css-extract-plugin": "^2.9.4",
    "style-loader": "^4.0.0",
    "webpack": "^5.101.3",
    "webpack-cli": "^6.0.1",
    "webpack-dev-server": "^5.2.2",
    "workbox-webpack-plugin": "^7.3.0"
  },
  "dependencies": {
    "@tailwindcss/forms": "^0.5.10",
    "@tailwindcss/typography": "^0.5.16",
    "autoprefixer": "^10.4.21",
    "postcss": "^8.5.6",
    "tailwindcss": "^4.1.12",
  }
}
npm install --save react react-dom autoprefixer postcss tailwindcss flowbite @tailwindcss/forms @tailwindcss/typography
npm install --save-dev webpack webpack-cli @babel/core @babel/preset-env babel-loader css-loader html-loader html-webpack-plugin mini-css-extract-plugin style-loader webpack-dev-server workbox-webpack-plugin @babel/preset-react

# Ensure build script in package.json
if [[ -f package.json ]]; then
    if ! grep -q '"build":' package.json; then
        node -e '
const fs = require("fs");
const pkg = JSON.parse(fs.readFileSync("package.json"));
pkg.scripts = pkg.scripts || {};
pkg.scripts.build = "webpack --mode production";
fs.writeFileSync("package.json", JSON.stringify(pkg, null, 2));
        '
    fi
fi

# Create config files if missing
if [[ ! -f tailwind.config.js ]]; then
cat <<EOF > tailwind.config.js
module.exports = {
  content: [
    './static/**/*.html',
    './src/**/*.js',
    './init/src/**/*.js',
    'node_modules/flowbite/**/*.js'
  ],
  theme: {
    extend: {},
  },
  plugins: [
    require('flowbite/plugin'),
    require('@tailwindcss/forms'),
    require('@tailwindcss/typography'),
  ],
};
EOF
fi

if [[ ! -f postcss.config.js ]]; then
cat <<EOF > postcss.config.js
module.exports = {
  plugins: [
    require('tailwindcss'),
    require('autoprefixer'),
  ],
};
EOF
fi

# Build project
npm run build

yarn build

popd > /dev/null
