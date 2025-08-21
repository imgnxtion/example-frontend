#!/bin/zsh
# shellcheck disable=all

pushd "$(dirname "$0")/.." > /dev/null

set -e

# Clone repo (replace with actual repo URL if needed)
# git clone <repo-url> <repo-dir>
# cd <repo-dir>

yarn install

# Install Tailwind, Flowbite, plugins
yarn add tailwindcss postcss autoprefixer flowbite @tailwindcss/forms @tailwindcss/typography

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
yarn build

popd > /dev/null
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
yarn build

popd > /dev/null
