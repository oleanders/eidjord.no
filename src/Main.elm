module Main exposing (main)

import Browser
import Browser.Navigation as Nav
import Html exposing (..)
import Html.Attributes exposing (..)
import Url



-- MODEL


type alias Model =
    { key : Nav.Key
    , url : Url.Url
    }


init : () -> Url.Url -> Nav.Key -> ( Model, Cmd Msg )
init flags url key =
    ( Model key url, Cmd.none )



-- UPDATE


type Msg
    = LinkClicked Browser.UrlRequest
    | UrlChanged Url.Url


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        LinkClicked urlRequest ->
            case urlRequest of
                Browser.Internal url ->
                    ( model, Nav.pushUrl model.key (Url.toString url) )

                Browser.External href ->
                    ( model, Nav.load href )

        UrlChanged url ->
            ( { model | url = url }
            , Cmd.none
            )



-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.none



-- VIEW


view : Model -> Browser.Document Msg
view model =
    { title = "eidjord.no"
    , body =
        [ viewNavbar
        , viewForsidenContent
        ]
    }


viewNavbar : Html Msg
viewNavbar =
    nav [ class "container-fluid" ]
        [ ul []
            [ li [ class "brand" ] [ a [ href "/" ] [ text "eidjord.no" ] ]
            ]
        , ul []
            [ li [ class "" ] [ a [ href "/" ] [ text "Hjem" ] ]
            , li [ class "" ] [ a [ href "/gård" ] [ text "Gård" ] ]
            , li [ class "" ] [ a [ href "/om" ] [ text "Om" ] ]
            ]
        ]


viewForsidenContent : Html Msg
viewForsidenContent =
    div [ class "container" ]
        [ header [ class "container text-center" ]
            [ h1 [] [ text "Eidjord i Høvåg" ]
            , p [] [ text "Et rolig sted ved sjøen med natur, jordbruk og kystkultur" ]
            ]
        , section [ class "container" ]
            [ div [ class "grid" ]
                [ div []
                    [ article []
                        [ p [] [ text "Eidjord er et lite sted i Høvåg, i Lillesand kommune i Agder. Området ligger vakkert til ved sjøen, omgitt av skog, åker og skjærgård." ]
                        , p [] [ text "Høvåg har lange tradisjoner knyttet til fiske og jordbruk, og Eidjord bærer preg av dette landskapet med gårdsdrift og nærhet til naturen." ]
                        , p [] [ text "Stedet er stille og rolig, men med kort vei til Lillesand sentrum og større tettsteder i regionen." ]
                        ]
                    ]
                , div []
                    [ article []
                        [ h3 [] [ text "Fakta" ]
                        , ul []
                            [ li [] [ text "Kommune: Lillesand" ]
                            , li [] [ text "Fylke: Agder" ]
                            , li [] [ text "Landskap: Skjærgård, skog og jordbruksland" ]
                            ]
                        ]
                    ]
                ]
            ]
        , section [ class "container" ]
            [ a [ href "/gård", style "text-decoration" "none", style "color" "inherit" ]
                [ article [ class "card", style "cursor" "pointer" ]
                    [ header []
                        [ h3 [] [ text "Eidjord Gård" ] ]
                    , p [] [ text "På Eidjord Gård finnes det høner, kalkuner og sauer." ]
                    , p [] [ text "Dyrene går ute store deler av året, og gården drives i småskala med nærhet til naturen." ]
                    ]
                ]
            ]
        ]



-- MAIN


main : Program () Model Msg
main =
    Browser.application
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        , onUrlChange = UrlChanged
        , onUrlRequest = LinkClicked
        }
