{-# OPTIONS_GHC -Wunused-imports #-}
{-# OPTIONS_GHC -fplugin=LiquidHaskell #-}

--   スライド「制約: ソルバーにわかる書き方をする必要がある」(ng / ok の例)
--   実行: nix develop .#liquid -c ghc -fno-code liquid/UserIdFormatLiteral.hs
--   isUserIdFmt は liquid/UserIdFormat.hs と同じ定義 ('A' <= c && c <= 'Z')。
--   値を直接 UserIdStr にすると ng の行だけ落ちる。
--   文字列リテラル "AB1234" は中身がソルバーから見えない (長さだけわかる)。
--   文字のリスト ['A', 'B', ...] で書いても、ソルバーは文字の並び順('A' < 'B')を知らないので落ちる。
--   文字数だけの篩型なら文字列リテラルでも通る。
--   ok はパーサー経由で取得するので通る (証明しているのは「Right なら UserIdStr」まで)。
{-@ LIQUID "--reflection" @-}
{-@ LIQUID "--ple" @-}

module UserIdFormatLiteral (lenOnly, ng, ok) where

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

{-@ type UserIdLenStr = {v:String | len v == 6} @-}

{-@ type UserIdStr = {v:String | isUserIdFmt v} @-}

{-@ parseUserId :: String -> Either String UserIdStr @-}
parseUserId :: String -> Either String String
parseUserId s
  | isUserIdFmt s = Right s
  | otherwise = Left $ "invalid: " ++ s

-- 文字数だけの篩型なら文字列リテラルで書ける (通る)
{-@ lenOnly :: UserIdLenStr @-}
lenOnly :: String
lenOnly = "AB1234"

-- 値を直接書くと証明できない (落ちる)
{-@ ng :: UserIdStr @-}
ng :: String
ng = "AB1234"

-- パーサー経由なら通る
{-@ ok :: Either String UserIdStr @-}
ok :: Either String String
ok = parseUserId "AB1234"
