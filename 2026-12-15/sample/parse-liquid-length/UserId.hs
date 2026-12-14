{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

module UserId (parseUserId) where

import Text.Regex.TDFA ((=~))

-- ユーザIDが6文字であることを示す型
{-@ type UserIdStr = {v:String | len v == 6} @-}

-- パーサー
{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  | length s == 6 && s =~ "^[A-Z]{2}[0-9]{4}$" = Right s -- 文字の性質は正規表現で弾く
  | otherwise = Left $ "invalid user id: " ++ s
