{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

--   補足: スライドには載せていない (正規表現は正しいパーサ)
--   実行: nix develop .#liquid -c ghc -fno-code liquid/UserIdFormatBad.hs
--   =~ の中身をソルバーは知らないため、正規表現が正しくても Liquid Type Mismatch で検査に落ちる
{-@ LIQUID "--reflection" @-}

module UserIdFormatBad (parseUserId) where

import Text.Regex.TDFA ((=~))

{-@ inline isUpperC @-}
isUpperC :: Char -> Bool
isUpperC c = 'A' <= c && c <= 'Z'

{-@ inline isDigitC @-}
isDigitC :: Char -> Bool
isDigitC c = '0' <= c && c <= '9'

{-@ reflect isUserIdFmt @-}
isUserIdFmt :: String -> Bool
isUserIdFmt [a, b, c, d, e, f] =
  isUpperC a && isUpperC b && isDigitC c && isDigitC d && isDigitC e && isDigitC f
isUserIdFmt _ = False

{-@ type UserIdStr = {v:String | isUserIdFmt v} @-}

{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  | s =~ "^[A-Z]{2}[0-9]{4}$" = Right s
  | otherwise = Left $ "invalid: " ++ s
