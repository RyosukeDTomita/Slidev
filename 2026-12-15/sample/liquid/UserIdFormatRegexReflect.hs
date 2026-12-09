{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

--   スライド「制約: ソルバーにわかる書き方をする必要がある」
--   実行: nix develop .#liquid -c ghc -fno-code liquid/UserIdFormatRegexReflect.hs
--   isUserIdFmt を正規表現で定義すると、ソルバーは =~ の中身を知らないため
--   正しい値 ['A','B','1','2','3','4'] でも Liquid Type Mismatch で検査に落ちる
{-@ LIQUID "--reflection" @-}
{-@ LIQUID "--ple" @-}

module UserIdFormatRegexReflect (isUserIdFmt, ok) where

import Text.Regex.TDFA ((=~))

{-@ reflect isUserIdFmt @-}
isUserIdFmt :: String -> Bool
isUserIdFmt s = s =~ "^[A-Z]{2}[0-9]{4}$"

{-@ type UserIdStr = {v:String | isUserIdFmt v} @-}

{-@ ok :: UserIdStr @-}
ok :: String
ok = ['A', 'B', '1', '2', '3', '4']
