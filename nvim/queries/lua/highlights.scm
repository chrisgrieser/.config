; extends

; add hlgroup `@namespace.builtin.lua` to "vim" (nvim) and "hs" (hammerspoon)
((identifier) @namespace.builtin
  (#any-of? @namespace.builtin "vim" "hs")
  (#set! priority 130))

; M is used per convention for exports; U and u usually for utility modules
((identifier) @namespace.builtin
  (#any-of? @namespace.builtin "M" "U" "u")
  (#set! priority 130))

;-------------------------------------------------------------------------------
; `break` and `return` statements with custom highlight, higher priority than
; LSP semantic tokens, which use 125 https://neovim.io/doc/user/treesitter.html#treesitter-highlight-priority
((break_statement) @keyword.return
  (#set! priority 130))

("return" @keyword.return
  (#set! priority 130))

(function_call
  (identifier) @keyword.return
  (#any-of? @keyword.return "assert" "error")
  (#set! priority 130))

((goto_statement) @keyword.return ; for `goto continue` (pseudo continue-statement)
  (#set! priority 130))

((label_statement) @keyword.return ; for `::continue::` (pseudo continue-statement)
  (#set! priority 130))

;-------------------------------------------------------------------------------
; highlight string concatenation with `+` as error
; (error: "attempt to perform arithmetic on string")
(binary_expression
  "+" @comment.error
  (string))

(binary_expression
  (string)
  "+" @comment.error)
