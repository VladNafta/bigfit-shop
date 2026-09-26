# Приховуємо попередження dart-sass про застарілий синтаксис усередині Bootstrap
Rails.application.config.dartsass.build_options |= [ "--quiet-deps", "--silence-deprecation=import,global-builtin,color-functions" ]
