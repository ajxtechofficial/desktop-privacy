export default [{
    files: ['applet/**/*.js', 'tests/*.js'],
    languageOptions: {
        ecmaVersion: 2022,
        sourceType: 'script',
        globals: {
            imports: 'readonly', require: 'readonly', global: 'readonly',
            ARGV: 'readonly', print: 'readonly', TextDecoder: 'readonly',
        },
    },
    rules: {
        'no-undef': 'error',
        'no-unused-vars': ['error', {argsIgnorePattern: '^_'}],
        'no-dupe-keys': 'error',
        'no-dupe-class-members': 'error',
        'no-fallthrough': 'error',
        'no-unreachable': 'error',
        'no-unsafe-optional-chaining': 'error',
    },
}];
