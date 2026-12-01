module Report.Web.Markup
    ( markup
    , markupSpan
    , renderTag
    ) where

{- Renders `RepMarkup` as HTML. Only bold, italic, strike-through and verbatim are rendered as such for now,
   the other formats are rendered as their content and the other tags as their plain text. -}

import Prelude

import Data.Array as Array

import Halogen.HTML as HH
import Halogen.HTML.Properties as HP

import Data.Text.Format as D

import Report.Markup (RepMarkup, parse', plainText)
import Report.Web.Helpers (H, qcolor)


markup :: forall w i. RepMarkup -> H w i
markup = HH.span_ <<< renderTag <<< parse'


markupSpan :: forall w i. String -> RepMarkup -> H w i
markupSpan color = HH.span [ qcolor color ] <<< renderTag <<< parse'


renderTag :: forall w i. D.Tag -> Array (H w i)
renderTag = case _ of
    D.Empty -> []
    D.Plain str -> [ HH.text str ]
    D.Newline -> [ HH.br_ ]
    D.Format format inner -> renderFormat format inner
    D.Pair a b -> renderTag a <> renderTag b
    D.Join sep tags -> Array.concat $ Array.intersperse (renderTag sep) $ renderTag <$> tags
    D.Wrap start end inner -> renderTag start <> renderTag inner <> renderTag end
    tag -> [ HH.text $ plainText tag ]


renderFormat :: forall w i. D.Format -> D.Tag -> Array (H w i)
renderFormat format inner =
    case format of
        D.Bold -> [ HH.b_ content ]
        D.Emphasis -> [ HH.i_ content ]
        D.Strikethrough -> [ HH.span [ HP.style "text-decoration: line-through;" ] content ]
        D.Verbatim -> [ HH.code [ HP.style "white-space: pre-wrap;" ] content ]
        _ -> content
    where
        content = renderTag inner
