{-# LANGUAGE OverloadedStrings #-}

module PlanningTest where

import Data.Maybe (fromMaybe)
import Data.Set qualified as Set
import Data.UUID.Types qualified as UUID
import Test.Tasty
import Test.Tasty.HUnit

import Core.NonEmptyText (unsafeNonEmptyText)
import Core.Primitives (ActorId (..), CardInstanceId (..))
import Core.Rules.Action (ActionDef (..))
import Frontend.Game.Planning

tests :: TestTree
tests =
  testGroup
    "Frontend.Game.Planning"
    [ testCase "Select Action - Sets Action" $ do
        let cid = CardInstanceId UUID.nil
            st = Nothing
            st' = applyUpdate (SelectAction cid) st
        st' @?= Just (StagingState (StageCoreCard cid) Set.empty Nothing)
    , testCase "Select Action - Deselects if same" $ do
        let cid = CardInstanceId UUID.nil
            st = Just (StagingState (StageCoreCard cid) Set.empty Nothing)
            st' = applyUpdate (SelectAction cid) st
        st' @?= Nothing
    , testCase "Toggle Resource - Adds" $ do
        let cid = CardInstanceId UUID.nil
            resId =
              CardInstanceId . fromMaybe (error "bad uuid") $
                UUID.fromString "00000000-0000-0000-0000-000000000002"
            st = Just (StagingState (StageCoreCard cid) Set.empty Nothing)
            st' = applyUpdate (ToggleResource resId) st
        st' @?= Just (StagingState (StageCoreCard cid) (Set.singleton resId) Nothing)
    , testCase "Toggle Resource - Removes" $ do
        let cid = CardInstanceId UUID.nil
            resId =
              CardInstanceId . fromMaybe (error "bad uuid") $
                UUID.fromString "00000000-0000-0000-0000-000000000002"
            st = Just (StagingState (StageCoreCard cid) (Set.singleton resId) Nothing)
            st' = applyUpdate (ToggleResource resId) st
        st' @?= Just (StagingState (StageCoreCard cid) Set.empty Nothing)
    , testCase "Select Secret Target - Sets and toggles off" $ do
        let cid = CardInstanceId UUID.nil
            tgt = ActorId . fromMaybe (error "bad uuid") $ UUID.fromString "00000000-0000-0000-0000-000000000099"
            st = Just (StagingState (StageCoreCard cid) Set.empty Nothing)
            st1 = applyUpdate (SelectTarget (Just tgt)) st
        st1 @?= Just (StagingState (StageCoreCard cid) Set.empty (Just tgt))
        let st2 = applyUpdate (SelectTarget (Just tgt)) st1
        st2 @?= Just (StagingState (StageCoreCard cid) Set.empty Nothing)
    , testCase "Select Table Action - Sets table action source and accepts resources" $ do
        let tcId = CardInstanceId UUID.nil
            resId =
              CardInstanceId . fromMaybe (error "bad uuid") $
                UUID.fromString "00000000-0000-0000-0000-000000000003"
            actDef = ActionDef (unsafeNonEmptyText "Shield Bash") Nothing "Shove"
            st1 = applyUpdate (SelectTableAction tcId "Tower Shield" 0 actDef) Nothing
        st1 @?= Just (StagingState (StageTableAction tcId "Tower Shield" 0 actDef) Set.empty Nothing)
        let st2 = applyUpdate (ToggleResource resId) st1
        st2
          @?= Just (StagingState (StageTableAction tcId "Tower Shield" 0 actDef) (Set.singleton resId) Nothing)
    , testCase "Clear - Resets" $ do
        let cid = CardInstanceId UUID.nil
            resId =
              CardInstanceId . fromMaybe (error "bad uuid") $
                UUID.fromString "00000000-0000-0000-0000-000000000002"
            st = Just (StagingState (StageCoreCard cid) (Set.singleton resId) Nothing)
            st' = applyUpdate Clear st
        st' @?= Nothing
    ]
