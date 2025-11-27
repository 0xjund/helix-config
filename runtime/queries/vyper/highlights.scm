;; From tree-sitter-python licensed under MIT License
; Copyright (c) 2016 Max Brunsfeld

; Variables
(identifier) @variable

; Reset highlighting in f-string interpolations
(interpolation) @none

;; Identifier naming conventions
((identifier) @type
 (#match? @type "^[A-Z]"))

((identifier) @constant
 (#match? @constant "^[A-Z][A-Z_0-9]*$"))

((identifier) @constant.builtin
 (#match? @constant.builtin "^__[a-zA-Z0-9_]*__$"))

((identifier) @constant.builtin
 (#any-of? @constant.builtin
           "Ellipsis"
           "quit"
           "exit"
           "copyright"
           "credits"
           "license"))

((attribute
    attribute: (identifier) @field)
 (#match? @field "^([A-Z])@!.*$"))

; Function calls

(decorator) @function

((decorator (attribute (identifier) @function))
 (#match? @function "^([A-Z])@!.*$"))

((decorator (identifier) @function)
 (#match? @function "^([A-Z])@!.*$"))

(call
  function: (identifier) @function.call)

(call
  function: (attribute
              attribute: (identifier) @method.call))

((call
   function: (identifier) @constructor)
 (#match? @constructor "^[A-Z]"))

((call
  function: (attribute
              attribute: (identifier) @constructor))
 (#match? @constructor "^[A-Z]"))

;; Builtin functions

((call
  function: (identifier) @function.builtin)
 (#any-of? @function.builtin
          "_abi_decode" "_abi_encode" "abs" "as_wei_value" "bitwise_and" "bitwise_not" "bitwise_or" "bitwise_xor"
          "blockhash" "ceil" "concat" "convert" "create_copy_of" "create_from_blueprint" "create_minimal_proxy_to"
          "ecadd" "ecmul" "ecrecover" "empty" "extract32" "floor" "isqrt" "keccak256" "len" "max" "max_value"
          "method_id" "min" "min_value" "pow_mod256" "print" "raw_call" "raw_log" "selfdestruct" "send" "sha256" "shift"
          "slice" "sqrt" "uint256_addmod" "uint256_mulmod" "uint2str" "unsafe_add" "unsafe_div" "unsafe_mul"
          "unsafe_sub" "print" "indexed" "public" "constant" "immutable"))

;; Function definitions

(function_definition
  name: (identifier) @function)

((function_definition
  name: (identifier) @constructor)
 (#any-of? @constructor "__init__"))

(type (identifier) @type)
(type
  (subscript
    (identifier) @type))

((call
  function: (identifier) @_isinstance
  arguments: (argument_list
    (_)
    (identifier) @type))
 (#eq? @_isinstance "isinstance"))

;; Parameters

(parameters
  (identifier) @parameter)

(lambda_parameters
  (identifier) @parameter)

(lambda_parameters
  (tuple_pattern
    (identifier) @parameter))

(keyword_argument
  name: (identifier) @parameter)

(default_parameter
  name: (identifier) @parameter)

(typed_parameter
  (identifier) @parameter)

(typed_default_parameter
  (identifier) @parameter)

(parameters
  (list_splat_pattern
    (identifier) @parameter))

(parameters
  (dictionary_splat_pattern
    (identifier) @parameter))

;; Literals

(none) @constant.builtin
[(true) (false)] @boolean

((identifier) @variable.builtin
 (#eq? @variable.builtin "self"))

((identifier) @variable.builtin
 (#eq? @variable.builtin "cls"))

((identifier) @variable.builtin
 (#eq? @variable.builtin "msg"))

((identifier) @variable.builtin
 (#eq? @variable.builtin "block"))

(integer) @number
(float) @number.float

(comment) @comment

((module . (comment) @preproc)
  (#match? @preproc "^#!/"))

(string) @string

[
  (escape_sequence)
  "{{"
  "}}"
] @string.escape

(expression_statement (string) @comment.block.documentation)

; Tokens

[
  "-" "-=" "!=" "*" "**" "**=" "*=" "/" "//" "//=" "/=" "&" "&=" "%" "%="
  "^" "^=" "+" "+=" "<" "<<" "<<=" "<=" "<>" "=" "==" ">" ">=" ">>" ">>="
  "@" "@=" "|" "|=" "~" "->"
] @operator

[
  "and" "in" "is" "not" "or" "del"
] @keyword.operator

[
  "def" "lambda"
] @keyword.function

[
  "assert" "pass" "as" "log" "event" "struct" "interface"
] @keyword

["return"] @keyword.return

(import_from_statement "from" @keyword.control.import)
"import" @keyword.control.import

(aliased_import "as" @keyword.control.import)

["if" "elif" "else"] @keyword.control.conditional

["for" "while" "break" "continue"] @keyword.control.repeat

["raise"] @keyword.control.exception

(raise_statement "from" @keyword.control.exception)

["(" ")" "[" "]" "{" "}"] @punctuation.bracket

(interpolation
  "{" @punctuation.special
  "}" @punctuation.special)

["," "." ":" ";" (ellipsis)] @punctuation.delimiter

;; Event definitions

(event_definition
  body: (block
          (function_definition
            name: (identifier) @function.method)))

((event_definition
  body: (block
          (expression_statement
            (assignment
              left: (identifier) @variable.other.member))))
 (#match? @variable.other.member "^([A-Z])@!.*$"))

((event_definition
  body: (block
          (expression_statement
            (assignment
              left: (_
                     (identifier) @variable.other.member)))))
 (#match? @variable.other.member "^([A-Z])@!.*$"))

;; Interface definitions

(interface_definition
  body: (interface_sigs
          (interface_sig
            name: (identifier) @function.method)))

(interface_definition
  body: (interface_sigs
          (interface_sig
            mutability: (identifier) @keyword)))

(ERROR) @error

