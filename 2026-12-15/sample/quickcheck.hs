{-# OPTIONS_GHC -Wunused-imports #-}

--   スライド「Property Based Testing: ランダムな値で大量にテスト」
--   実行: runghc quickcheck.hs  (反例は実行ごとに変わる)
module Main (main) where

import Test.QuickCheck (Gen, Property, elements, forAllShrink, listOf, property, quickCheck, shrink, (===))
import Text.Regex.TDFA ((=~))

newtype UserId = UserId String
  deriving (Show)

-- | ^ と $ を書き忘れたパーサー
parseUserId :: String -> Either String UserId
parseUserId s
  | s =~ "[A-Z]{2}[0-9]{4}" = Right $ UserId s
  | otherwise = Left $ "invalid user id: " ++ s

unUserId :: UserId -> String
unUserId (UserId s) = s

-- | 「parse に成功したなら、必ず6文字」という性質を書く
--   (forAllShrink で失敗時に反例を最小まで縮める)
prop_userIdLength :: Property
prop_userIdLength = forAllShrink genCandidate shrink $ \s ->
  case parseUserId s of
    Right uid -> length (unUserId uid) === 6
    Left _ -> property True

-- | 正しい断片とゴミを混ぜた文字列を生成する
genCandidate :: Gen String
genCandidate = concat <$> listOf (elements ["AB", "12", "34", "x", "'", " "])

main :: IO ()
main = quickCheck prop_userIdLength
