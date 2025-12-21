module Main exposing (main)

import Browser
import Browser.Navigation as Nav
import Html exposing (..)
import Html.Attributes exposing (..)
import Url



-- MODEL


type Route
    = Forside
    | Gard
    | Om
    | NotFound


type alias Model =
    { key : Nav.Key
    , url : Url.Url
    , route : Route
    }


parseUrl : Url.Url -> Route
parseUrl url =
    case url.path of
        "/" ->
            Forside

        "/gard" ->
            Gard

        "/om" ->
            Om

        _ ->
            NotFound


init : () -> Url.Url -> Nav.Key -> ( Model, Cmd Msg )
init flags url key =
    ( Model key url (parseUrl url), Cmd.none )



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
            ( { model | url = url, route = parseUrl url }
            , Cmd.none
            )



-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.none



-- VIEW


view : Model -> Browser.Document Msg
view model =
    let
        ( title, content ) =
            case model.route of
                Forside ->
                    ( "eidjord.no", viewForsidenContent )

                Gard ->
                    ( "Eidjord gård | eidjord.no", viewGardContent )

                Om ->
                    ( "Om | eidjord.no", viewOmContent )

                NotFound ->
                    ( "Side ikke funnet | eidjord.no", viewNotFoundContent )
    in
    Browser.Document title [ viewNavbar, content ]


viewNavbar : Html Msg
viewNavbar =
    header []
        [ nav [ class "container-fluid" ]
            [ ul []
                [ li [ class "brand" ] [ a [ href "/" ] [ text "eidjord.no" ] ]
                ]
            , ul []
                [ li [ class "" ] [ a [ href "/" ] [ text "Hjem" ] ]
                , li [ class "" ] [ a [ href "/gard" ] [ text "Gård" ] ]
                , li [ class "" ] [ a [ href "/om" ] [ text "Om" ] ]
                ]
            ]
        ]


viewForsidenContent : Html Msg
viewForsidenContent =
    main_ []
        [ header [ class "container text-center" ]
            [ node "hgroup"
                []
                [ h1 [] [ text "Eidjord i Høvåg" ]
                , p [] [ text "Et rolig sted ved sjøen med natur, jordbruk og kystkultur" ]
                ]
            ]
        , section [ class "container" ]
            [ div [ class "grid" ]
                [ div []
                    [ article []
                        [ p [] [ text "Eidjord er et lite sted i Høvåg, i Lillesand kommune i Agder. Området ligger vakkert til ved sjøen, omgitt av skog, åker og skjærgård." ]
                        , p [] [ text "Høvåg har lange tradisjoner knyttet til fiske og jordbruk, og Eidjord bærer preg av dette landskapet med gårdsdrift og nærhet til naturen." ]
                        , p [] [ text "Stedet er stille og rolig, men med kort vei til Kristiansand og Lillesand sentrum og større tettsteder i regionen." ]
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
            [ a [ href "/gard", style "text-decoration" "none" ]
                [ article [ class "card", style "cursor" "pointer" ]
                    [ header []
                        [ h3 [] [ text "Eidjord Gård" ] ]
                    , p [] [ text "På Eidjord Gård finnes det høner, kalkuner og sauer." ]
                    , p [] [ text "Dyrene går ute store deler av året, og gården drives i småskala med nærhet til naturen." ]
                    ]
                ]
            ]
        ]


viewGardContent : Html Msg
viewGardContent =
    main_ []
        [ header [ class "container text-center" ]
            [ node "hgroup"
                []
                [ h1 [] [ text "Eidjord Gård" ]
                , p [] [ text "Småskala gårdsdrift med fokus på dyrevelferd og bærekraft" ]
                ]
            ]
        , section [ class "container" ]
            [ div [ class "grid" ]
                [ div []
                    [ article []
                        [ p [] [ text "Eidjord Gård har en lang historie med jordbruk og dyrehold. I dag drives gården med fokus på dyrevelferd og bærekraftige metoder." ]
                        , p [] [ text "Dyrene på gården får gå fritt ute store deler av året, og beiter i naturlige omgivelser." ]
                        , p [] [ text "Vi produserer egg, kjøtt og ull i liten skala, med kvalitet fremfor kvantitet som hovedfokus." ]
                        ]
                    ]
                , div []
                    [ article []
                        [ h3 [] [ text "Dyr på gården" ]
                        , ul []
                            [ li [] [ text "Høner: Frittgående høner som legger egg" ]
                            , li [] [ text "Kalkuner: Oppdrettet for kjøttproduksjon" ]
                            , li [] [ text "Sauer: Norsk hvit sau som gir både kjøtt og ull" ]
                            ]
                        ]
                    ]
                ]
            ]
        , viewAnimalGallery
        ]


viewAnimalGallery : Html Msg
viewAnimalGallery =
    section [ class "container animal-gallery" ]
        [ h2 [ class "text-center" ] [ text "Dyrene våre" ]
        , div [ class "animal-section" ]
            [ h3 [] [ text "Kalkuner" ]
            , div [ class "grid animal-grid-1" ]
                [ div [ class "animal-card" ]
                    [ img [ src "/images/animals/kalkun-1.svg", alt "Kalkun" ] []
                    ]
                ]
            , p [ class "animal-description" ] [ text "Våre kalkuner får gå fritt og nyter livet på gården." ]
            ]
        , div [ class "animal-section" ]
            [ h3 [] [ text "Høner" ]
            , div [ class "grid animal-grid-2" ]
                [ div [ class "animal-card" ]
                    [ img [ src "/images/animals/honer-1.svg", alt "Høne 1" ] []
                    ]
                , div [ class "animal-card" ]
                    [ img [ src "/images/animals/honer-2.svg", alt "Høne 2" ] []
                    ]
                ]
            , p [ class "animal-description" ] [ text "Frittgående høner som legger ferske egg hver dag." ]
            ]
        , div [ class "animal-section" ]
            [ h3 [] [ text "Sauer" ]
            , div [ class "grid animal-grid-3" ]
                [ div [ class "animal-card" ]
                    [ img [ src "/images/animals/sau-1.svg", alt "Sau 1" ] []
                    ]
                , div [ class "animal-card" ]
                    [ img [ src "/images/animals/sau-2.svg", alt "Sau 2" ] []
                    ]
                , div [ class "animal-card" ]
                    [ img [ src "/images/animals/sau-3.svg", alt "Sau 3" ] []
                    ]
                ]
            , p [ class "animal-description" ] [ text "Norsk hvit sau som gir oss både kjøtt og ull." ]
            ]
        ]


viewOmContent : Html Msg
viewOmContent =
    main_ []
        [ header [ class "container text-center" ]
            [ node "hgroup"
                []
                [ h1 [] [ text "Om eidjord.no" ]
                , p [] [ text "Informasjon om nettstedet og kontaktinformasjon" ]
                ]
            ]
        , section [ class "container" ]
            [ article []
                [ p [] [ text "Dette nettstedet er laget for å dele informasjon om Eidjord i Høvåg og gårdsdriften som foregår her." ]
                , p [] [ text "Vi ønsker å formidle kunnskap om småskala landbruk, dyrehold og livet på landet i Agder." ]
                , h3 [] [ text "Kontakt" ]
                , p [] [ text "For spørsmål eller henvendelser, ta kontakt på e-post: post@eidjord.no" ]
                ]
            ]
        ]


viewNotFoundContent : Html Msg
viewNotFoundContent =
    main_ []
        [ header [ class "container text-center" ]
            [ node "hgroup"
                []
                [ h1 [] [ text "404 - Side ikke funnet" ]
                , p [] [ text "Beklager, men siden du leter etter finnes ikke." ]
                ]
            ]
        , section [ class "container" ]
            [ article []
                [ p [] [ text "Du kan gå tilbake til " ]
                , a [ href "/" ] [ text "forsiden" ]
                , text " eller prøve en av lenkene i menyen ovenfor."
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
