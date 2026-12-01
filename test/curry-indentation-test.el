;;; curry-indentation-test.el --- Indentation tests for curry-mode -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Tim McGilchrist

;;; Commentary:

;; Buttercup tests for curry-mode indentation.
;;
;; Haskell is layout-sensitive: indentation is part of the syntax.
;; The tree-sitter parser needs correct indentation to produce the
;; right parse tree, which means round-trip tests (strip all indent,
;; re-indent from scratch) cannot work for layout-dependent constructs
;; like where, do, case, class bodies etc.
;;
;; Instead we use three strategies:
;; - Round-trip tests for top-level and simple constructs where the
;;   parse tree is unaffected by stripping indentation.
;; - Newline-indent tests for layout-dependent constructs, which
;;   verify cursor position after pressing Enter on correctly-parsed code.
;; - Re-indent tests for layout-dependent constructs, which indent
;;   correctly-indented code and verify that nothing moves.

;;; Code:

(require 'curry-test-helpers)

(describe "curry-mode indentation"
  (before-all
    (curry-test-skip-unless-grammar))

  (describe "top-level declarations"

    (when-indenting-it "keeps top-level bindings at column 0"
      "foo = 42"
      "bar = \"hello\"")

    (when-indenting-it "keeps type signatures at column 0"
      "foo :: Int -> Int")

    (when-indenting-it "keeps data declarations at column 0"
      "data Foo = Bar | Baz")

    (when-indenting-it "keeps class declarations at column 0"
      "class Eq a where")

    (when-indenting-it "keeps imports at column 0"
      "import Data.List"))

  (describe "do blocks"

    (when-indenting-it "indents do block statements"
      "main = do
  putStrLn \"hello\"
  putStrLn \"world\"")

    (when-indenting-it "indents do with let"
      "main = do
  let x = 42
  print x"))

  (describe "case expressions"

    (when-indenting-it "indents case alternatives"
      "foo x = case x of
  Nothing -> 0
  Just n -> n"))

  (describe "leading commas and closing brackets"

    (when-reindenting-it "aligns record fields with the opening brace"
      "data Record = Record
  { a :: Bool
  , b :: Int
  }"
      "data R = R { a :: Bool
           , b :: Int
           }")

    (when-indenting-with-point-it "aligns a lone comma in a record (#18)"
      "data Record = Record\n  { a :: Bool\n,|\n  }\n"
      "data Record = Record\n  { a :: Bool\n  ,|\n  }\n")

    (it "keeps a typed comma under the brace after RET in a record (#18)"
      (with-temp-buffer
        (insert "data Record = Record\n  { a :: Bool\n  }\n")
        (curry-mode)
        (electric-indent-local-mode 1)
        (goto-char (point-min))
        (search-forward "Bool")
        (newline-and-indent)
        (let ((last-command-event ?,))
          (call-interactively #'self-insert-command))
        (expect (buffer-string)
                :to-equal "data Record = Record\n  { a :: Bool\n  ,\n  }\n")
        (expect (current-column) :to-equal 3)))

    (when-reindenting-it "aligns record update fields with the opening brace"
      "r = defaultR
  { a = True
  , b = 2
  }")

    (when-reindenting-it "aligns list and tuple elements with the opening bracket"
      "xs =
  [ 1
  , 2
  ]"
      "xs = [ 1
     , 2
     ]"
      "t = ( 1
    , 2
    )")

    (when-reindenting-it "aligns export and import lists with the opening paren"
      "module M
  ( foo
  , bar
  ) where"
      "import Data.List
  ( sort
  , nub
  )")

    (when-reindenting-it "aligns guard conditions with the bar"
      "f x
  | x > 0
  , x < 9 = 1"))

  ;; Layout-dependent constructs: test via newline-indent.
  ;; These verify the cursor position after pressing Enter on
  ;; correctly-parsed code, which is the primary interactive use case.

  (describe "newline indentation after keywords"

    (when-newline-indenting-it "indents after where"
      ("foo = bar where" 2))

    (when-newline-indenting-it "indents after do"
      ("main = do" 2))

    (when-newline-indenting-it "indents after of"
      ("foo x = case x of" 2))

    (when-newline-indenting-it "indents after let"
      ("foo = let" 2))

    (when-newline-indenting-it "indents after ="
      ("foo x =" 2))

    (when-newline-indenting-it "indents after ->"
      ("foo x = case x of { Just n ->" 2))

    (when-newline-indenting-it "indents after then"
      ("foo = if True then" 2))

    (when-newline-indenting-it "indents after else"
      ("foo = if True then 1 else" 2))

    (when-newline-indenting-it "indents after \\"
      ("foo = \\" 2)))

  (describe "newline indentation preserves context"

    (when-newline-indenting-it "preserves indentation after statement"
      ("  putStrLn \"hello\"" 2))

    (when-newline-indenting-it "preserves indentation in do block"
      ("main = do\n  putStrLn \"hello\"" 2))

    (when-newline-indenting-it "preserves indentation in where body"
      ("foo = bar\n  where\n    x = 1" 4))

    (when-newline-indenting-it "preserves indentation in class body"
      ("class Foo a where\n  bar :: a -> Int" 2))

    (when-newline-indenting-it "preserves indentation in instance body"
      ("instance Foo Int where\n  bar n = n" 2)))

  (describe "newline indentation for data types"

    (when-newline-indenting-it "indents after data ="
      ("data Color =" 2))

    (when-newline-indenting-it "preserves indentation after constructor"
      ("data Color\n  = Red" 2)))

  (describe "newline indentation for guards"

    (when-newline-indenting-it "indents after | with ="
      ("  | x > 0 =" 4)))

  (describe "module and imports"

    (when-newline-indenting-it "indents after module name"
      ("module Foo" 2))))

;;; curry-indentation-test.el ends here
