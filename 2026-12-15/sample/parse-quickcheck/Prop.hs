{-# OPTIONS_GHC -Wunused-imports #-}

module Main (main) where

import Test.QuickCheck (Gen, Property, elements, forAllShrink, listOf, property, quickCheck, shrink, (===))
import UserId (parseUserId, unUserId)

isUpperC :: Char -> Bool
isUpperC c = 'A' <= c && c <= 'Z'

isDigitC :: Char -> Bool
isDigitC c = '0' <= c && c <= '9'

-- | 先頭2文字が英大文字、残り4文字が数字 (parse-liquid-format/UserId.hs と同じ定義)
isUserIdFmt :: String -> Bool
isUserIdFmt [a, b, c, d, e, f] =
  isUpperC a && isUpperC b && isDigitC c && isDigitC d && isDigitC e && isDigitC f
isUserIdFmt _ = False

-- | 「parse に成功したなら、必ず書式を満たす」という性質を書く
--   (forAllShrink で失敗時に反例を最小まで縮める)
prop_userIdFmt :: Property
prop_userIdFmt = forAllShrink genCandidate shrink $ \s ->
  case parseUserId s of
    Right uid -> isUserIdFmt (unUserId uid) === True
    Left _ -> property True

-- | 正しい断片とゴミを混ぜた文字列を生成する
genCandidate :: Gen String
genCandidate = concat <$> listOf (elements ["AB", "12", "34", "x", "'", " "])

main :: IO ()
main = quickCheck prop_userIdFmt
