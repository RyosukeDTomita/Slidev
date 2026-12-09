{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

--   UserIdFormat.hs の反例: 長さしか確かめていないパーサ
--   実行: nix develop .#liquid -c ghc -fno-code liquid/UserIdFormatBad.hs
--   "xxxxxx" も通してしまうため Liquid Type Mismatch で検査に落ちる
{-@ LIQUID "--reflection" @-}

module UserIdFormatBad (parseUserId) where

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
  | length s == 6 = Right s
  | otherwise = Left $ "invalid user id: " ++ s

