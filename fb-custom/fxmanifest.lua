-- Generated automaticly by RB Generator.
fx_version('cerulean')
games({ 'gta5' })

ui_page('dist/index.html')
files({
    'dist/index.html',
    'dist/assets/*.js',
    'dist/assets/*.css',
    'dist/assets/*.svg',
    'dist/assets/*.png',
    'locales/*.json'
})

shared_script('Config.lua')

client_scripts({
    'client/Locales.lua',
    'client/functions.lua',
    'client/callbacks.lua',
    'client/cl.lua',
});