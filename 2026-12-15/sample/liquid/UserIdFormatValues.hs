{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

--   補足: スライドには載せていない (書式の篩型 UserIdStr に値を入れる例)
--   実行: nix develop .#liquid -c ghc -fno-code liquid/UserIdFormatValues.hs
--   ok は通り、ng の行だけ Liquid Type Mismatch で検査に落ちる
--
--   ソルバーは文字の大小関係('A' <= c)を解釈できないので、文字の判定は等号を並べて書く。
--   また、文字列リテラル "AB1234" は中身をソルバーが見られないので、文字のリストで書く。
{-@ LIQUID "--reflection" @-}
{-@ LIQUID "--ple" @-}

module UserIdFormatValues (ok, ng) where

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

{-@ type UserIdStr = {v:String | isUserIdFmt v} @-}

{-@ ok :: UserIdStr @-}
ok :: String
ok = ['A', 'B', '1', '2', '3', '4']

{-@ ng :: UserIdStr @-}
ng :: String
ng = ['a', 'b', '1', '2', '3', '4']
