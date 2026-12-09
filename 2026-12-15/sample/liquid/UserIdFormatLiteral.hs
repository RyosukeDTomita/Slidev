{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

--   スライド「制約: ソルバーにわかる書き方をする必要がある」(ng / ok の例)
--   実行: nix develop .#liquid -c ghc -fno-code liquid/UserIdFormatLiteral.hs
--   文字数だけの篩型なら文字列リテラル "AB1234" を書けるが、
--   isUserIdFmt の篩型では文字列リテラルは中身をソルバーが見られないので ng の行だけ落ちる。
--   文字のリストで書いた ok は通る。
--
--   ソルバーは文字の大小関係('A' <= c)を解釈できないので、文字の判定は等号を並べて書く。
{-@ LIQUID "--reflection" @-}
{-@ LIQUID "--ple" @-}

module UserIdFormatLiteral (lenOnly, ng, ok) where

{-@ reflect isUpperC @-}
isUpperC :: Char -> Bool
isUpperC c =
  c == 'A'
    || c == 'B'
    || c == 'C'
    || c == 'D'
    || c == 'E'
    || c == 'F'
    || c == 'G'
    || c == 'H'
    || c == 'I'
    || c == 'J'
    || c == 'K'
    || c == 'L'
    || c == 'M'
    || c == 'N'
    || c == 'O'
    || c == 'P'
    || c == 'Q'
    || c == 'R'
    || c == 'S'
    || c == 'T'
    || c == 'U'
    || c == 'V'
    || c == 'W'
    || c == 'X'
    || c == 'Y'
    || c == 'Z'

{-@ reflect isDigitC @-}
isDigitC :: Char -> Bool
isDigitC c =
  c == '0'
    || c == '1'
    || c == '2'
    || c == '3'
    || c == '4'
    || c == '5'
    || c == '6'
    || c == '7'
    || c == '8'
    || c == '9'

{-@ reflect isUserIdFmt @-}
isUserIdFmt :: String -> Bool
isUserIdFmt [a, b, c, d, e, f] =
  isUpperC a && isUpperC b && isDigitC c && isDigitC d && isDigitC e && isDigitC f
isUserIdFmt _ = False

{-@ type UserIdLenStr = {v:String | len v == 6} @-}

{-@ type UserIdStr = {v:String | isUserIdFmt v} @-}

-- | 文字数だけの篩型なら文字列リテラルで書ける (通る)

{-@ lenOnly :: UserIdLenStr @-}
lenOnly :: String
lenOnly = "AB1234"

-- | 本来は通るはずだが、文字列リテラルだと落ちる

{-@ ng :: UserIdStr @-}
ng :: String
ng = "AB1234"

-- | 文字のリストで書くと通る

{-@ ok :: UserIdStr @-}
ok :: String
ok = ['A', 'B', '1', '2', '3', '4']
