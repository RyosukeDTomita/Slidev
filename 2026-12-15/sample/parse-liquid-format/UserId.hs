{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

{-@ LIQUID "--reflection" @-}

module UserId (parseUserId) where

{-@ inline isUpperC @-}
isUpperC :: Char -> Bool
isUpperC c = 'A' <= c && c <= 'Z'

{-@ inline isDigitC @-}
isDigitC :: Char -> Bool
isDigitC c = '0' <= c && c <= '9'

-- 英大文字2つ+数字4つにだけTrueを返す関数
{- ORMOLU_DISABLE -}
{-@ reflect isUserIdFmt @-}
isUserIdFmt :: String -> Bool
isUserIdFmt [a, b, c, d, e, f] =
  isUpperC a && isUpperC b && isDigitC c
    && isDigitC d && isDigitC e && isDigitC f
isUserIdFmt _ = False
{- ORMOLU_ENABLE -}

-- 上の関数がTrueを返す型
{-@ type UserIdStr = {v:String | isUserIdFmt v} @-}

-- パーサー
{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  | isUserIdFmt s = Right s
  | otherwise = Left $ "invalid user id: " ++ s
