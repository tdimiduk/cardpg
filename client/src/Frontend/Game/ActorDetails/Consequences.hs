{-# LANGUAGE OverloadedRecordDot #-}

module Frontend.Game.ActorDetails.Consequences
  ( consequencesWidget
  ) where

import Control.Monad (void)
import Data.Default ()
import Data.Text (Text)
import Reflex.Dom.Core hiding (button)

import Api.Request qualified as Req
import Core.Card (ConsequenceCard (..), Identified (..))
import Core.Logic.Planning (consequenceActions)
import Core.NonEmptyText (getRawText)
import Core.Primitives (ActorId, CardInstanceId)
import Core.Rules.Action (ActionDef)
import Core.State (ActorState (..), TableState (..))
import Frontend.Game.ActorDetails.Assets (tableActionButtonsWidget)
import Frontend.Game.Class
import Frontend.Style.Common
import Frontend.Style.DSL qualified as S
import Frontend.Style.Layout
import Frontend.UI.Button

consequencesWidget
  :: (GameWidget t m, Adjustable t m)
  => ActorId
  -> Dynamic t ActorState
  -> m (Event t (CardInstanceId, Text, Int, ActionDef))
consequencesWidget actorId actorState = do
  colWith
    (S.gap S.S2 <> S.p S.S2 <> S.cls "obsidian-panel" <> S.rounded <> S.text S.Gray 1 <> S.mt S.S2)
    $ do
      rowWith (S.justifyBetween <> S.itemsCenter) $ do
        elS
          "h2"
          ( S.textSm
              <> S.fontBold
              <> S.uppercase
              <> S.cls "fantasy-font"
              <> textGoldBright
          )
          $ text "Consequences"

      -- List Consequences
      let consequencesDyn = fmap (\as -> as.tableState.consequences) actorState

      itemEventsDyn <- simpleList consequencesDyn $ \consequenceDyn -> do
        divS (S.flexCol <> S.gap S.S1 <> S.cls "cursed-lava-stone" <> S.p S.S1 <> S.rounded <> S.mb S.S1) $ do
          removeEvt <- rowWith (S.justifyBetween <> S.itemsCenter) $ do
            let nameDyn = fmap (\(Identified _ c) -> getRawText c.name) consequenceDyn

            divS (S.textXs <> S.px S.S1 <> textCrimsonLight <> S.fontBold) $
              dynText nameDyn

            btnClick <-
              button
                def
                  { variant = VariantGhost
                  , size = SizeSmall
                  , extraStyle = S.px S.S1 <> S.text S.Red 5 <> S.hover (S.text S.Red 4)
                  }
                $ text "×"

            return $
              fmap (\c -> Req.DestroyConsequence actorId c.id) (current consequenceDyn) <@ btnClick

          let actionInfoDyn = ffor consequenceDyn $ \(Identified cid c) ->
                (cid, getRawText c.name, consequenceActions c)
          actionEvt <- tableActionButtonsWidget actorState actionInfoDyn
          pure (removeEvt, actionEvt)

      let removeEvents = fmap (leftmost . map fst) itemEventsDyn
          actionEvents = fmap (leftmost . map snd) itemEventsDyn

      -- Add Consequence Button
      addClick <-
        button
          def
            { variant = VariantDestructive
            , fullWidth = True
            , size = SizeSmall
            , extraStyle = S.mt S.S2
            }
          $ text "+ Add Consequence"

      let addReq = Req.AddConsequence actorId Nothing Nothing <$ addClick

      void $ requestGame $ leftmost [addReq, switchDyn removeEvents]
      pure (switchDyn actionEvents)
