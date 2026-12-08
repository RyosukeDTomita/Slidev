{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

--   スライド「篩型をソルバーで検証する: Liquid Haskell」
--   実行: nix develop .#liquid -c ghc -fno-code liquid/UserIdLiquid.hs
--   (^ と $ を書き忘れているため Liquid Type Mismatch で検査に落ちる)
module UserIdLiquid (parseUserId) where

import Text.Regex.TDFA ((=~))

{-@ type UserIdStr = {v:String | len v == 6} @-}

{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  | s =~ "[A-Z]{2}[0-9]{4}" = Right s
  -- \^ と $ を書き忘れた
  | otherwise = Left $ "invalid user id: " ++ s
