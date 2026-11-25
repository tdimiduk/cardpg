module Frontend.LocalStorage
  ( localStorageGet
  , localStorageSet
  , localStorageRemove
  ) where

import Control.Monad (mfilter)
import Data.Functor (void)
import Data.Text (Text)
import Data.Text qualified as T

import Language.Javascript.JSaddle (JSM, fromJSVal, jsg, (#))

-- | Reads a non-empty value from browser @localStorage@, returning 'Nothing'
-- if the key is absent or empty.
localStorageGet :: Text -> JSM (Maybe Text)
localStorageGet key = do
  val <- jsg ("localStorage" :: Text) # ("getItem" :: Text) $ [key]
  mfilter (not . T.null) <$> fromJSVal val

-- | Writes a key-value pair to browser @localStorage@.
localStorageSet :: Text -> Text -> JSM ()
localStorageSet key val =
  void $ jsg ("localStorage" :: Text) # ("setItem" :: Text) $ [key, val]

-- | Removes a key from browser @localStorage@.
localStorageRemove :: Text -> JSM ()
localStorageRemove key =
  void $ jsg ("localStorage" :: Text) # ("removeItem" :: Text) $ [key]
