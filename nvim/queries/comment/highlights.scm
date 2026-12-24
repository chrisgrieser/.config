; extends

; requires Treesitter `comments` parser (`:TSInstall comments`)
; SOURCE https://github.com/nvim-treesitter/nvim-treesitter/blob/main/runtime/queries/comment/highlights.scm
;
;-TODO_COMMENTS-----------------------------------------------------------------
; PENDING GUARD REQUIRED TEMP VALIDATE
((name) @comment.todo
  (#any-of? @comment.todo "PENDING" "GUARD" "REQUIRED" "TEMP" "VALIDATE"))

; CONFIG SOURCE EXAMPLE IMPORTANT
((name) @comment.note
  (#any-of? @comment.note "CONFIG" "SOURCE" "EXAMPLE" "IMPORTANT"))

; SIC CAVEAT DEPRECATION DEBUG
((name) @comment.warning
  (#any-of? @comment.warning "SIC" "CAVEAT" "DEPRECATION" "DEBUG"))

;-BOLD UPPERCASE COMMENTS-------------------------------------------------------
; requires defining a hlgroup `@comments.bold` in the user config
((name) @comment.bold
  (#lua-match? @comment.bold "^%u[%u%d_]+$")) ; at least 2 uppercase chars
