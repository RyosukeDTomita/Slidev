{-# OPTIONS_GHC -Wunused-imports #-}

--   スライド「じゃあ、テストを書こう」
--   実行: runghc scale-spec.hs  (上限のテストが 10000 で落ちる)
module Main (main) where

import Scale (scale, score, unScaled)
import Test.Hspec (Spec, describe, hspec, it, shouldBe)

spec :: Spec
spec = describe "scale" $ do
  it "下限" $ unScaled (scale $ score 0) `shouldBe` 0
  it "上限" $ unScaled (scale $ score 100) `shouldBe` 1000 -- 10000 で落ちる

main :: IO ()
main = hspec spec
