; extends

; requires Treesitter `comments` parser (`:TSInstall comments`)
;
;-TODO_COMMENTS-----------------------------------------------------------------
; PENDING GUARD REQUIRED TEMP VALIDATE
; ("text" @comment.todo
;   (#any-of? @comment.todo "PENDING" "GUARD" "REQUIRED" "TEMP" "VALIDATE"))
;
; ; CONFIG SOURCE EXAMPLE IMPORTANT
; ("text" @comment.note
;   (#any-of? @comment.note "CONFIG" "SOURCE" "EXAMPLE" "IMPORTANT"))
;
; ; SIC CAVEAT DEPRECATION DEBUG
; ("text" @comment.warning
;   (#any-of? @comment.warning "SIC" "CAVEAT" "DEPRECATION" "DEBUG"))
;
; ;-BOLD UPPERCASE COMMENTS-------------------------------------------------------
; ; requires defining a hlgroup `@comments.bold` in the user config
; ("text" @comment.bold
;   (#lua-match? @comment.bold "^%u[%u%d_]+$")) ; at least 2 uppercase chars
