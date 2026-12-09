{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

--   スライド「篩型(Refinement Type)で文字数チェックを型に寄せる」
--   実行: nix develop .#liquid -c ghc -fno-code liquid/UserIdLength.hs
--   文字数は篩型で保証し、文字の性質(英大文字・数字)は一旦正規表現で担保する
--   =~ の結果はソルバーにはわからないので、length s == 6 を書き忘れると検査に落ちる
module UserIdLength (parseUserId) where

import Text.Regex.TDFA ((=~))

{-@ type UserIdStr = {v:String | len v == 6} @-}

{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  -- 文字の性質は一旦正規表現で担保する
  | length s == 6 && s =~ "^[A-Z]{2}[0-9]{4}$" = Right s
  | otherwise = Left $ "invalid: " ++ s
