{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

--   スライド「篩型で文字数チェックを型に寄せる」(6文字でない入力を通すパーサーはコンパイルエラーに)
--   実行: nix develop .#liquid -c ghc -fno-code liquid/UserIdLengthBad.hs
--   length s >= 6 だと7文字以上も Right になるので、UserIdStr (len v == 6) に反して検査に落ちる
module UserIdLengthBad (parseUserId) where

{-@ type UserIdStr = {v:String | len v == 6} @-}

{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  | length s >= 6 = Right s -- 6文字以上を通してしまう
  | otherwise = Left $ "invalid: " ++ s
