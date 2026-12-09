{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

--   スライド「他の性質を篩型に寄せる」「篩型で書いた性質はSMTソルバーで検証できる」
--   実行: nix develop .#liquid -c ghc -fno-code liquid/UserIdFormat.hs
--   文字数ではなく「先頭2文字が英大文字、残り4文字が数字」を篩型で表現する
{-@ LIQUID "--reflection" @-}

module UserIdFormat (isUserIdFmt, parseUserId) where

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
  | isUserIdFmt s = Right s
  | otherwise = Left $ "invalid: " ++ s
