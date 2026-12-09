{-# OPTIONS_GHC -Wunused-imports #-}

--   スライド「値同士の関係が型からは見えない」
--   単体では実行しない。scale-spec.hs から使う (runghc scale-spec.hs)
module Scale (Score, Scaled, parseScore, score, scale, unScaled) where

newtype Score = Score Int -- 0〜100 (parseScore で保証)
  deriving (Show)

newtype Scaled = Scaled Int -- 0〜1000 のつもり
  deriving (Show)

parseScore :: Int -> Either String Score
parseScore n
  | 0 <= n && n <= 100 = Right $ Score n
  | otherwise = Left $ "invalid score: " ++ show n

-- | テスト用: 範囲外なら落とす
score :: Int -> Score
score n = either error id $ parseScore n

scale :: Score -> Scaled
scale (Score n) = Scaled $ n * 100 -- 10と100を間違えたがコンパイルは通る

unScaled :: Scaled -> Int
unScaled (Scaled n) = n
