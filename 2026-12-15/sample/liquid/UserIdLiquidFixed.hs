{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

--   UserIdLiquid.hs の修正版
--   実行: nix develop .#liquid -c ghc -fno-code liquid/UserIdLiquidFixed.hs
--   正規表現の結果はソルバーにはわからないので、長さをソルバーがわかる形 (length) で確かめる
module UserIdLiquidFixed (parseUserId) where

import Text.Regex.TDFA ((=~))

{-@ type UserIdStr = {v:String | len v == 6} @-}

{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  | length s == 6 && s =~ "^[A-Z]{2}[0-9]{4}$" = Right s
  | otherwise = Left $ "invalid user id: " ++ s
