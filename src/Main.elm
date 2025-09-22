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
    nav [ class "navbar is-primary", attribute "role" "navigation", attribute "aria-label" "main navigation" ]
        [ div
            [ class "navbar-brand"
            ]
            [ a [ class "navbar-item", href "/" ] [ text "eidjord.no" ]
            , a [ attribute "role" "button", class "navbar-burger", attribute "aria-label" "menu", attribute "aria-expanded" "false", attribute "data-target" "navbarBasicExample" ]
                [ span [ attribute "aria-hidden" "true" ] []
                , span [ attribute "aria-hidden" "true" ] []
                , span [ attribute "aria-hidden" "true" ] []
                , span [ attribute "aria-hidden" "true" ] []
                ]
            ]
        , div [ id "navbarBasicExample", class "navbar-menu" ]
            [ div [ class "navbar-start" ]
                [ a [ class "navbar-item", href "/" ] [ text " Hjem " ]
                , a [ class "navbar-item", href "/gård" ] [ text " Gård " ]
                , a [ class "navbar-item", href "/om" ] [ text " Om " ]
                ]
            , div [ class "navbar-end" ]
                []
            ]
        ]


viewForsidenContent : Html Msg
viewForsidenContent =
    div []
        [ section [ class "section" ]
            [ div [ class "hero-body" ]
                [ div [ class "container has-text-centered" ]
                    [ h1 [ class "title is-1" ] [ text "Eidjord i Høvåg" ]
                    , p [ class "subtitle is-4" ]
                        [ text "Et rolig sted ved sjøen med natur, jordbruk og kystkultur" ]
                    ]
                ]
            ]
        , section [ class "section" ]
            [ div [ class "container is-max-desktop" ]
                [ div [ class "columns is-variable is-6" ]
                    [ div [ class "column is-two-thirds" ]
                        [ div [ class "content is-medium" ]
                            [ p [] [ text "Eidjord er et lite sted i Høvåg, i Lillesand kommune i Agder. Området ligger vakkert til ved sjøen, omgitt av skog, åker og skjærgård." ]
                            , p [] [ text "Høvåg har lange tradisjoner knyttet til fiske og jordbruk, og Eidjord bærer preg av dette landskapet med gårdsdrift og nærhet til naturen." ]
                            , p [] [ text "Stedet er stille og rolig, men med kort vei til Lillesand sentrum og større tettsteder i regionen." ]
                            ]
                        ]
                    , div [ class "column" ]
                        [ div [ class "box" ]
                            [ p [ class "title is-6 has-text-grey" ] [ text "Fakta" ]
                            , ul [ class "is-size-6" ]
                                [ li [] [ text "Kommune: Lillesand" ]
                                , li [] [ text "Fylke: Agder" ]
                                , li [] [ text "Landskap: Skjærgård, skog og jordbruksland" ]
                                ]
                            ]
                        ]
                    ]
                ]
            ]
        , section [ class "section" ]
            [ div [ class "container is-max-desktop" ]
                [ div
                    [ class "card"
                    , style "cursor" "pointer"
                    ]
                    [ div [ class "card-content" ]
                        [ p [ class "title is-5" ]
                            [ text "Eidjord Gård" ]
                        , div [ class "content" ]
                            [ p [] [ text "På Eidjord Gård finnes det høner, kalkuner og sauer." ]
                            , p [] [ text "Dyrene går ute store deler av året, og gården drives i småskala med nærhet til naturen." ]
                            ]
                        ]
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
